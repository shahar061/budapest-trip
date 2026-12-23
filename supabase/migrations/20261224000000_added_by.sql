-- Who added each place, stop, note and document. The columns have existed since the first
-- migration, but nothing filled them in. The database does it now, so every client is covered,
-- old app versions included, and nobody can sign an item with someone else's name.
--
-- stays and checklist_items already record it through a column default.

create function stamp_created_by() returns trigger
language plpgsql set search_path = '' as $$
begin
  if tg_op = 'UPDATE' then
    -- Editing or moving an item doesn't change who added it.
    if current_user in ('anon', 'authenticated') then new.created_by := old.created_by; end if;
  else
    -- Without a signed-in user (the service role) the given value stands.
    new.created_by := coalesce(auth.uid(), new.created_by);
  end if;
  return new;
end $$;

create function stamp_uploaded_by() returns trigger
language plpgsql set search_path = '' as $$
begin
  if tg_op = 'UPDATE' then
    if current_user in ('anon', 'authenticated') then new.uploaded_by := old.uploaded_by; end if;
  else
    new.uploaded_by := coalesce(auth.uid(), new.uploaded_by);
  end if;
  return new;
end $$;

-- 'suggestion' places come from the app's own starter list: nobody on the trip added them.
create trigger places_stamp_insert before insert on places
  for each row when (new.source <> 'suggestion') execute function stamp_created_by();
create trigger places_stamp_update before update on places
  for each row execute function stamp_created_by();
create trigger itinerary_items_stamp before insert or update on itinerary_items
  for each row execute function stamp_created_by();
create trigger documents_stamp before insert or update on documents
  for each row execute function stamp_uploaded_by();

-- Now that these are filled in, they must not block deleting an account.
alter table places drop constraint places_created_by_fkey,
  add constraint places_created_by_fkey foreign key (created_by) references auth.users (id) on delete set null;
alter table itinerary_items drop constraint itinerary_items_created_by_fkey,
  add constraint itinerary_items_created_by_fkey foreign key (created_by) references auth.users (id) on delete set null;
alter table documents drop constraint documents_uploaded_by_fkey,
  add constraint documents_uploaded_by_fkey foreign key (uploaded_by) references auth.users (id) on delete set null;

-- Existing rows, where something else tells who it was: a place found in an import counts as added
-- by whoever shared the link, and storage knows who uploaded each file. The rest stay unknown.
update places p set created_by = v.created_by
  from video_imports v
  where v.id = p.source_video_id and p.created_by is null and v.created_by is not null;

update documents d set uploaded_by = u.id
  from storage.objects o join auth.users u on u.id::text = o.owner_id
  where o.bucket_id = 'documents' and o.name = d.storage_path and d.uploaded_by is null;
