-- Tienda de Diamantes Free Fire: ejecutar una sola vez en Supabase > SQL Editor
create table public.admins (user_id uuid primary key references auth.users(id) on delete cascade);

create table public.paquetes (
  id int generated always as identity primary key,
  diamantes int not null check (diamantes > 0),
  precio int not null default 0 check (precio >= 0),
  activo boolean not null default true
);
insert into public.paquetes (diamantes, precio) values (110,3000),(341,8500),(572,14500),(1166,29000),(2395,95000),(5600,130000),(10000,240000),(15000,350000);

create table public.pedidos (
  id bigint generated always as identity primary key,
  codigo text not null unique default upper(substr(md5(gen_random_uuid()::text),1,8)),
  jugador text not null,
  diamantes int not null,
  precio int not null,
  comprobante text unique,
  estado text not null default 'pendiente' check (estado in ('pendiente','aprobado','rechazado')),
  creado timestamptz not null default now()
);

create function public.es_admin() returns boolean
language sql stable security definer set search_path = '' as
$$ select exists (select 1 from public.admins where user_id = auth.uid()) $$;

-- Los clientes solo pueden crear pedidos con esta función; el precio sale del catálogo
create function public.crear_pedido(p_paquete int, p_jugador text, p_comprobante text, p_precio int)
returns text language plpgsql security definer set search_path = '' as
$$
declare paq public.paquetes; cod text;
begin
  if p_jugador !~ '^[0-9]{6,15}$' then raise exception 'ID no válido'; end if;
  select * into paq from public.paquetes where id = p_paquete and activo and precio > 0;
  if not found or paq.precio <> p_precio then raise exception 'El paquete cambió'; end if;
  if p_comprobante is not null and not exists
     (select 1 from storage.objects where bucket_id = 'comprobantes' and name = p_comprobante)
  then raise exception 'Comprobante no encontrado'; end if;
  insert into public.pedidos (jugador, diamantes, precio, comprobante)
  values (p_jugador, paq.diamantes, paq.precio, p_comprobante) returning codigo into cod;
  return cod;
end $$;

alter table public.admins enable row level security;
alter table public.paquetes enable row level security;
alter table public.pedidos enable row level security;

create policy "ver catalogo" on public.paquetes for select using (activo or public.es_admin());
create policy "admin edita catalogo" on public.paquetes for update to authenticated using (public.es_admin()) with check (public.es_admin());
create policy "admin ve pedidos" on public.pedidos for select to authenticated using (public.es_admin());
create policy "admin cambia estado" on public.pedidos for update to authenticated using (public.es_admin()) with check (public.es_admin());

grant select on public.paquetes to anon, authenticated;
grant update on public.paquetes to authenticated;
grant select on public.pedidos to authenticated;
revoke update on public.pedidos from anon, authenticated;
grant update (estado) on public.pedidos to authenticated;
grant execute on function public.es_admin() to anon, authenticated;
grant execute on function public.crear_pedido(int,text,text,int) to anon, authenticated;

-- Carpeta PRIVADA para comprobantes (máximo 5 MB)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('comprobantes','comprobantes',false,5242880,array['image/jpeg','image/png','image/webp','application/pdf']);
create policy "subir comprobante" on storage.objects for insert to anon, authenticated with check (bucket_id = 'comprobantes');
create policy "admin ve comprobantes" on storage.objects for select to authenticated using (bucket_id = 'comprobantes' and public.es_admin());
