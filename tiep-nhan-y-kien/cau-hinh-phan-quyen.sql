-- HĐND xã Hà Linh: chạy trong Supabase SQL Editor bởi chủ dự án.
-- Chỉ phân quyền bốn tài khoản đã tạo trong Authentication > Users.
create table if not exists public.staff_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','thuong_truc','ban_hdnd','van_phong')),
  unit text not null,
  active boolean not null default true,
  updated_at timestamptz not null default now()
);
alter table public.staff_roles enable row level security;
revoke all on public.staff_roles from anon;
grant select on public.staff_roles to authenticated;
revoke insert, update, delete on public.staff_roles from authenticated;
drop policy if exists "staff_can_read_own_role" on public.staff_roles;
create policy "staff_can_read_own_role" on public.staff_roles
  for select to authenticated using (user_id = (select auth.uid()));
insert into public.staff_roles (user_id,role,unit,active) values
('d5472b31-2706-4fad-a7b9-bcb019f5b2fd','admin','Quản trị hệ thống',true),
('b552660b-0d5d-4c03-9f84-722638da4a31','thuong_truc','Thường trực HĐND xã',true),
('e2cd48fc-0d59-4df2-910f-929f6a47a902','ban_hdnd','Các Ban HĐND xã',true),
('3a1dcce8-1370-4678-bdd5-bbc60360bc90','van_phong','Văn phòng HĐND và UBND xã',true)
on conflict (user_id) do update set role=excluded.role,unit=excluded.unit,active=excluded.active,updated_at=now();
-- Kiểm tra ánh xạ email và UID; không cấp quyền dựa vào email từ trình duyệt.
select u.email,r.role,r.unit,r.active from public.staff_roles r
join auth.users u on u.id=r.user_id order by r.role;
