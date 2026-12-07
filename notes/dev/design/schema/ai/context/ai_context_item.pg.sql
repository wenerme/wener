-- Triaged work/action item scoped to one (context, source, thread)
create table if not exists ai_context_item
(
  --region include(id, prefix=aicxi, tid)
  id  text primary key default gen_type_id('aicxi'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  context_id text not null,
  source_id  text,
  topic_id   text,

  --region source
  source_type        text        not null check (source_type in ('ChannelChat', 'Entity', 'AgentSession', 'Manual')),
  source_ref_id      text        not null,
  channel_chat_id    text        generated always as (case when source_type = 'ChannelChat' then source_ref_id end) stored references channel_chat (id) on delete cascade,
  thread_key         text        not null default '', -- empty = whole chat/issue; non-empty = specific thread root
  through_sequence   bigint      not null default 0 check (through_sequence >= 0),
  through_message_id text        references channel_message (id) on delete set null,
  last_message_at    timestamptz,
  --endregion source

  --region triage
  --region include(fields, title, summary)
  title   text not null default '',
  summary text,
  --endregion
  needs_attention boolean not null default false,
  category        text    not null default 'Unknown' check (category in ('Decision', 'Authorization', 'Information', 'Notification', 'Task', 'Unknown')),
  priority        text    not null default 'Medium' check (priority in ('Low', 'Medium', 'High', 'Urgent')),
  waiting_on      text    not null default 'None' check (waiting_on in ('Self', 'Other', 'Agent', 'None')),
  reason          text,
  question        text,
  options         text[]  not null default '{}',
  highlights      text[]  not null default '{}',
  triage_result   jsonb   not null default '{}'::jsonb check (check_json_object(triage_result)),
  triage_ai       jsonb   not null default '{}'::jsonb check (check_json_object(triage_ai)), -- model, version, at, factIds, deliveryIds
  --endregion triage

  --region workflow
  --region include(status, Open, Waiting, Snoozed, Done, Ignored, meta)
  status               text not null default 'Open' check (status in ('Open', 'Waiting', 'Snoozed', 'Done', 'Ignored')),
  status_reason        text,
  status_changed_at    timestamptz,
  status_changed_by_id text,
  --endregion
  snooze_until              timestamptz,
  assigned_agent_session_id text references ai_agent_session (id) on delete set null,
  --endregion workflow

  --region draft
  ai_draft                      text,
  ai_draft_through_sequence     bigint check (ai_draft_through_sequence is null or ai_draft_through_sequence >= 0),
  ai_draft_ai                   jsonb  check (check_json_object(ai_draft_ai)),
  manual_draft                  text,
  manual_draft_through_sequence bigint check (manual_draft_through_sequence is null or manual_draft_through_sequence >= 0),
  manual_draft_updated_at       timestamptz,
  --endregion draft

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit, user)
  created_by_id text,
  updated_by_id text,
  deleted_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  deleted_at    timestamptz,
  --endregion

  --region include(meta)
  attributes jsonb not null default '{}'::jsonb,
  properties jsonb not null default '{}'::jsonb,
  extensions jsonb not null default '{}'::jsonb,
  --endregion

  foreign key (tid, context_id) references ai_context (tid, id) on delete cascade,
  foreign key (tid, context_id, source_id) references ai_context_source (tid, context_id, id) on delete set null (source_id),
  foreign key (tid, context_id, topic_id) references ai_context_topic (tid, context_id, id) on delete set null (topic_id),
  unique (tid, context_id, id),
  check (status <> 'Snoozed' or snooze_until is not null)
);

create unique index if not exists ai_context_item_scope_active
  on ai_context_item (tid, context_id, source_type, source_ref_id, thread_key) where deleted_at is null;

create index if not exists ai_context_item_inbox_idx
  on ai_context_item (tid, context_id, status, needs_attention, last_message_at desc nulls last)
  where deleted_at is null;

create index if not exists ai_context_item_topic_idx
  on ai_context_item (tid, context_id, topic_id)
  where topic_id is not null and deleted_at is null;
