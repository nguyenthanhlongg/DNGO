begin;

create table public.dngo_commerce (
  id text primary key,
  revision uuid not null,
  metadata jsonb not null check (jsonb_typeof(metadata) = 'object'),
  updated_at timestamptz not null default now()
);

create table public.dngo_orders (
  commerce_id text not null references public.dngo_commerce(id) on delete cascade,
  order_id text not null,
  position bigint not null,
  detail jsonb not null,
  primary key (commerce_id, order_id)
);

create table public.dngo_cart_items (
  commerce_id text not null references public.dngo_commerce(id) on delete cascade,
  item_id text not null,
  position bigint not null,
  detail jsonb not null,
  primary key (commerce_id, item_id)
);

create table public.dngo_ingredients (
  commerce_id text not null references public.dngo_commerce(id) on delete cascade,
  ingredient_id text not null,
  position bigint not null,
  detail jsonb not null,
  primary key (commerce_id, ingredient_id)
);

create table public.dngo_inventory (
  commerce_id text not null references public.dngo_commerce(id) on delete cascade,
  stall_id text not null,
  ingredient_id text not null,
  position bigint not null,
  detail jsonb not null,
  primary key (commerce_id, stall_id, ingredient_id)
);

alter table public.dngo_commerce enable row level security;
alter table public.dngo_orders enable row level security;
alter table public.dngo_cart_items enable row level security;
alter table public.dngo_ingredients enable row level security;
alter table public.dngo_inventory enable row level security;

revoke all on public.dngo_commerce, public.dngo_orders, public.dngo_cart_items,
  public.dngo_ingredients, public.dngo_inventory from public, anon, authenticated;
grant select, insert, update, delete on public.dngo_commerce, public.dngo_orders,
  public.dngo_cart_items, public.dngo_ingredients, public.dngo_inventory to service_role;

create function public.dngo_load_commerce(p_id text)
returns jsonb
language sql stable
set search_path = ''
as $$
  select jsonb_build_object('revision', c.revision, 'state', c.metadata || jsonb_build_object(
    'orders', coalesce((select jsonb_agg(o.detail order by o.position)
      from public.dngo_orders o where o.commerce_id = c.id), '[]'::jsonb),
    'cart', coalesce((select jsonb_agg(i.detail order by i.position)
      from public.dngo_cart_items i where i.commerce_id = c.id), '[]'::jsonb),
    'ingredients', coalesce((select jsonb_agg(i.detail order by i.position)
      from public.dngo_ingredients i where i.commerce_id = c.id), '[]'::jsonb),
    'stallIngredients', coalesce((select jsonb_object_agg(s.stall_id, s.offers)
      from (select i.stall_id, jsonb_agg(i.detail order by i.position) as offers
        from public.dngo_inventory i where i.commerce_id = c.id group by i.stall_id) s), '{}'::jsonb)
  )) from public.dngo_commerce c where c.id = p_id
$$;

create function public.dngo_save_commerce(p_id text, p_expected uuid, p_revision uuid, p_state jsonb)
returns boolean
language plpgsql
set search_path = ''
as $$
declare
  current_revision uuid;
begin
  if p_state->>'version' is distinct from '1'
    or jsonb_typeof(p_state->'orders') is distinct from 'array'
    or jsonb_typeof(p_state->'cart') is distinct from 'array'
    or jsonb_typeof(p_state->'ingredients') is distinct from 'array'
    or jsonb_typeof(p_state->'stallIngredients') is distinct from 'object' then
    raise exception 'Invalid DNGO commerce state';
  end if;

  select revision into current_revision
    from public.dngo_commerce where id = p_id for update;
  if found then
    if current_revision = p_revision then
      return true;
    end if;
    if current_revision is distinct from p_expected then
      return false;
    end if;
    update public.dngo_commerce
      set revision = p_revision, updated_at = now(),
        metadata = p_state - array['orders', 'cart', 'ingredients', 'stallIngredients']
      where id = p_id;
  else
    if p_expected is not null then
      return false;
    end if;
    insert into public.dngo_commerce (id, revision, metadata)
      values (p_id, p_revision, p_state - array['orders', 'cart', 'ingredients', 'stallIngredients'])
      on conflict do nothing;
    if not found then
      return false;
    end if;
  end if;

  delete from public.dngo_orders o where o.commerce_id = p_id and not exists (
    select 1 from jsonb_array_elements(p_state->'orders') r(detail)
    where coalesce(r.detail->>'ma_don_hang', r.detail->>'id', r.detail->>'order_id') = o.order_id
  );
  insert into public.dngo_orders as o
    select p_id, coalesce(r.detail->>'ma_don_hang', r.detail->>'id', r.detail->>'order_id'), r.position, r.detail
    from jsonb_array_elements(p_state->'orders') with ordinality as r(detail, position)
    on conflict (commerce_id, order_id) do update set position = excluded.position, detail = excluded.detail
    where (o.position, o.detail) is distinct from (excluded.position, excluded.detail);

  delete from public.dngo_cart_items where commerce_id = p_id;
  insert into public.dngo_cart_items
    select p_id, r.detail->>'cart_item_id', r.position, r.detail
    from jsonb_array_elements(p_state->'cart') with ordinality as r(detail, position);

  delete from public.dngo_ingredients i where i.commerce_id = p_id and not exists (
    select 1 from jsonb_array_elements(p_state->'ingredients') r(detail)
    where r.detail->>'ma_nguyen_lieu' = i.ingredient_id
  );
  insert into public.dngo_ingredients as i
    select p_id, r.detail->>'ma_nguyen_lieu', r.position, r.detail
    from jsonb_array_elements(p_state->'ingredients') with ordinality as r(detail, position)
    on conflict (commerce_id, ingredient_id) do update set position = excluded.position, detail = excluded.detail
    where (i.position, i.detail) is distinct from (excluded.position, excluded.detail);

  delete from public.dngo_inventory i where i.commerce_id = p_id and not exists (
    select 1 from jsonb_array_elements(coalesce(p_state->'stallIngredients'->i.stall_id, '[]'::jsonb)) r(detail)
    where r.detail->>'ma_nguyen_lieu' = i.ingredient_id
  );
  insert into public.dngo_inventory as i
    select p_id, s.key, r.detail->>'ma_nguyen_lieu', r.position, r.detail
    from jsonb_each(p_state->'stallIngredients') s
    cross join lateral jsonb_array_elements(s.value) with ordinality as r(detail, position)
    on conflict (commerce_id, stall_id, ingredient_id) do update set position = excluded.position, detail = excluded.detail
    where (i.position, i.detail) is distinct from (excluded.position, excluded.detail);

  return true;
end
$$;

revoke all on function public.dngo_load_commerce(text),
  public.dngo_save_commerce(text, uuid, uuid, jsonb) from public, anon, authenticated;
grant execute on function public.dngo_load_commerce(text),
  public.dngo_save_commerce(text, uuid, uuid, jsonb) to service_role;

commit;
