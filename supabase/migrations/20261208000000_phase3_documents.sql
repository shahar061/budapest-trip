-- Phase 3: live document sync. The documents table, bucket and storage policies come from the init migration.
alter publication supabase_realtime add table documents;
