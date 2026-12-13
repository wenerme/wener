-- Durable append-only decisions recorded inside an ai_context (grounding future triage, drafting, and plans)
create table if not exists ai_context_decision
(
  --region include(id, prefix=aicxd, tid)
  id  text primary key default gen_type_id('aicxd'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  context_id             text        not null,
  item_id                text,
  through_sequence       bigint      check (through_sequence is null or through_sequence >= 0),

  kind                   text        not null default 'Human' check (kind in ('Human', 'ApprovedPlan', 'Policy')),
  decision               text        not null check (length(btrim(decision)) > 0),
  rationale              text,

  decided_by_id          text        references users (id) on delete set null,
  decided_at             timestamptz not null default current_timestamp,
  supersedes_decision_id text,

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  foreign key (tid, context_id) references ai_context (tid, id) on delete cascade,
  foreign key (tid, context_id, item_id) references ai_context_item (tid, context_id, id) on delete set null (item_id),
  foreign key (tid, context_id, supersedes_decision_id) references ai_context_decision (tid, context_id, id) on delete set null (supersedes_decision_id),
  unique (tid, context_id, id)
);

create index if not exists ai_context_decision_context_idx
  on ai_context_decision (tid, context_id, decided_at desc);

create index if not exists ai_context_decision_item_idx
  on ai_context_decision (tid, item_id, decided_at desc) where item_id is not null;
