-- Unified Dry-Run plan, human review, outbound/agent execution linkage, and Agent callback report
create table if not exists ai_context_action
(
  --region include(id, prefix=aicxa, tid)
  id  text primary key default gen_type_id('aicxa'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  context_id       text   not null,
  item_id          text   not null,
  through_sequence bigint not null default 0 check (through_sequence >= 0),
  --region include(idempotency)
  idempotency_key text,
  --endregion

  --region proposal
  kind           text             not null check (kind in ('ReplyChannel', 'DispatchAgent', 'RecordDecision', 'UpdateStatus', 'FollowUp', 'Ignore')),
  execution_mode text             not null default 'DryRun' check (execution_mode in ('DryRun', 'Manual', 'Auto')),
  confidence     double precision check (confidence is null or (confidence >= 0 and confidence <= 1)),
  rationale      text,
  payload        jsonb            not null default '{}'::jsonb check (check_json_object(payload)), -- reply text, dispatch prompt/delivery, target status, etc.
  ai             jsonb            not null default '{}'::jsonb check (check_json_object(ai)),
  --endregion proposal

  --region review
  review_status    text        not null default 'Pending' check (review_status in ('Pending', 'Approved', 'Edited', 'Rejected', 'Skipped')),
  review_note      text,
  reviewed_payload jsonb       check (check_json_object(reviewed_payload)),
  reviewed_by_id   text        references users (id) on delete set null,
  reviewed_at      timestamptz,
  --endregion review

  --region execution
  --region include(status, Proposed, Approved, Executing, Completed, Blocked, Rejected, Failed, Cancelled, reason)
  status        text not null default 'Proposed' check (status in ('Proposed', 'Approved', 'Executing', 'Completed', 'Blocked', 'Rejected', 'Failed', 'Cancelled')),
  status_reason text,
  --endregion
  channel_command_id text        references channel_command (id) on delete set null,
  agent_session_id   text        references ai_agent_session (id) on delete set null,
  agent_command_id   text        references ai_agent_command (id) on delete set null,
  executed_at        timestamptz,
  report             jsonb       check (check_json_object(report)), -- structured callback report (summary, suggestedDraft, artifacts, nextStatus)
  reported_at        timestamptz,
  --region include(error)
  error_code    text,
  error_type    text,
  error_message text,
  --endregion
  --endregion execution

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
  foreign key (tid, context_id, item_id) references ai_context_item (tid, context_id, id) on delete cascade,
  unique (tid, context_id, id),
  check ((review_status = 'Pending') = (reviewed_at is null)),
  check (status <> 'Rejected' or review_status = 'Rejected')
);

create unique index if not exists ai_context_action_idempotency_idx
  on ai_context_action (tid, context_id, idempotency_key) where idempotency_key is not null;

create index if not exists ai_context_action_queue_idx
  on ai_context_action (tid, context_id, status, created_at desc) where deleted_at is null;

create index if not exists ai_context_action_item_idx
  on ai_context_action (tid, item_id, through_sequence desc, created_at desc) where deleted_at is null;
