-- Phase 5: expenses.
-- `expenses` is already in the supabase_realtime publication (init migration) and already stores
-- the rate used (`rate_to_home`). This adds the split mode and the optional link to a schedule item.

-- true: paid for both of us, split 50/50. false: a personal expense of the payer.
alter table expenses add column is_shared boolean not null default true;

alter table expenses
  add column itinerary_item_id uuid references itinerary_items (id) on delete set null;
