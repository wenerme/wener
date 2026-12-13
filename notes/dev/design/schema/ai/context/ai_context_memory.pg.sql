-- Distilled style, facts, rules, and lessons learned within an ai_context
create table if not exists ai_context_memory
(
  --region include(id, prefix=aicxm, tid)
  id  text primary key default gen_type_id('aicxm'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  context_id text             not null,
  kind       text             not null check (kind in ('Style', 'Fact', 'Rule', 'Preference', 'Lesson')),
  scope      text             not null default 'Global', -- Global, Channel:<type>, Chat:<id>, Topic:<id>

  --region include(fields, title, summary, tags)
  title   text   not null default '',
  summary text,
  tags    text[] not null default '{}',
  --endregion
  --region include(content, !html, !json, required)
  format   text not null default 'PlainText',
  text     text,
  markdown text,
  check (text is not null or markdown is not null),
  --endregion
  confidence double precision check (confidence is null or (confidence >= 0 and confidence <= 1)),

  --region provenance
  source_type        text  check (source_type in ('ChannelCommand', 'ContextAction', 'ContextDecision', 'Manual')),
  source_id          text,
  channel_command_id text  generated always as (case when source_type = 'ChannelCommand' then source_id end) stored references channel_command (id),
  action_id          text  generated always as (case when source_type = 'ContextAction' then source_id end) stored,
  decision_id        text  generated always as (case when source_type = 'ContextDecision' then source_id end) stored,
  ai                 jsonb not null default '{}'::jsonb check (check_json_object(ai)),
  --endregion provenance

  --region include(state)
  state text not null default 'Active' check (state in ('Active', 'Disabled', 'Archived')),
  --endregion
  expires_at           timestamptz,
  supersedes_memory_id text,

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

  foreign key (tid, context_id) references ai_context (tid, id) on delete cascade,
  foreign key (tid, context_id, action_id) references ai_context_action (tid, context_id, id),
  foreign key (tid, context_id, decision_id) references ai_context_decision (tid, context_id, id),
  foreign key (tid, context_id, supersedes_memory_id) references ai_context_memory (tid, context_id, id) on delete set null (supersedes_memory_id),
  unique (tid, context_id, id),
  check ((source_type is null) = (source_id is null))
);

create index if not exists ai_context_memory_active_idx
  on ai_context_memory (tid, context_id, kind, scope, updated_at desc)
  where state = 'Active' and deleted_at is null;
