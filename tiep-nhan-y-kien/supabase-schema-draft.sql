-- HĐND xã Hà Linh - schema bảo mật (triển khai trong Supabase SQL Editor)
-- Chưa mở tiếp nhận công khai: cần Edge Function có CAPTCHA, giới hạn tần suất và kiểm duyệt.
create extension if not exists pgcrypto;
create table if not exists public.staff_roles (
 user_id uuid primary key references auth.users(id) on delete cascade,
 role text not null check(role in ('admin','thuong_truc','ban_hdnd','co_quan_xu_ly','van_phong')),
 unit text,
 active boolean not null default true,
 created_at timestamptz not null default now()
);
create table if not exists public.petitions (
 id uuid primary key default gen_random_uuid(),
 code text not null unique,
 village text not null,
 field text not null,
 content text not null,
 contact_name text,
 contact_phone text,
 status text not null default 'chua_phan_loai' check(status in ('chua_phan_loai','da_chuyen','dang_xu_ly','da_tra_loi','da_giai_quyet','qua_han','khong_thuoc_tham_quyen','tiep_tuc_giam_sat')),
 assigned_unit text,
 assigned_user uuid references auth.users(id),
 reply text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table if not exists public.petition_audit (
 id bigint generated always as identity primary key,
 petition_id uuid not null references public.petitions(id),
 actor uuid references auth.users(id),
 action text not null,
 old_record jsonb,
 new_record jsonb,
 created_at timestamptz not null default now()
);
create or replace function public.staff_role() returns text language sql stable security definer set search_path = '' as $$
 select role from public.staff_roles where user_id=auth.uid() and active=true limit 1
$$;
revoke all on function public.staff_role() from public;
grant execute on function public.staff_role() to authenticated;
alter table public.staff_roles enable row level security;
alter table public.petitions enable row level security;
alter table public.petition_audit enable row level security;
revoke all on public.staff_roles,public.petitions,public.petition_audit from anon;
grant select on public.staff_roles to authenticated;
grant select,insert,update on public.petitions to authenticated;
grant select on public.petition_audit to authenticated;
create policy "read own staff role" on public.staff_roles for select to authenticated using(user_id=auth.uid());
create policy "read petitions by responsibility" on public.petitions for select to authenticated using (
 public.staff_role() in ('admin','thuong_truc','van_phong','ban_hdnd')
 or (public.staff_role()='co_quan_xu_ly' and assigned_user=auth.uid())
);
create policy "create petitions by intake staff" on public.petitions for insert to authenticated with check (
 public.staff_role() in ('admin','thuong_truc','van_phong')
);
create policy "update petitions by responsibility" on public.petitions for update to authenticated using (
 public.staff_role() in ('admin','thuong_truc','van_phong')
 or (public.staff_role()='co_quan_xu_ly' and assigned_user=auth.uid())
) with check (
 public.staff_role() in ('admin','thuong_truc','van_phong')
 or (public.staff_role()='co_quan_xu_ly' and assigned_user=auth.uid())
);
create policy "audit visible to oversight" on public.petition_audit for select to authenticated using (
 public.staff_role() in ('admin','thuong_truc','ban_hdnd','van_phong')
 or exists(select 1 from public.petitions p where p.id=petition_id and p.assigned_user=auth.uid())
);
create or replace function public.audit_petition_changes() returns trigger language plpgsql security definer set search_path='' as $$
begin
 if tg_op='UPDATE' then
   insert into public.petition_audit(petition_id,actor,action,old_record,new_record)
   values(new.id,auth.uid(),'UPDATE',to_jsonb(old),to_jsonb(new));
   new.updated_at=now();
 elsif tg_op='INSERT' then
   insert into public.petition_audit(petition_id,actor,action,new_record)
   values(new.id,auth.uid(),'INSERT',to_jsonb(new));
 end if;
 return new;
end $$;
drop trigger if exists trg_audit_petitions on public.petitions;
create trigger trg_audit_petitions before insert or update on public.petitions
for each row execute function public.audit_petition_changes();
-- LƯU Ý: quyền UPDATE hiện ở cấp hàng; cần bổ sung RPC/trigger kiểm soát cột
-- để cán bộ xử lý không sửa nội dung gốc, người giao hoặc thông tin liên hệ.
-- Chưa dùng schema này để vận hành hồ sơ thật cho đến khi hoàn thiện các kiểm soát trên.
