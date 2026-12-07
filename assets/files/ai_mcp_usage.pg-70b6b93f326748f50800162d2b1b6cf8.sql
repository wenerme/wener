-- MCP tool invocation audit, approval, and billing record
create table if not exists ai_mcp_usage
(
  --region include(id, prefix=aimcpu)
  id  text primary key default gen_type_id('aimcpu'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  request_id             text,
  trace_id               text,
  mcp_id                 text, -- MCP instance used for this invocation
  template_id            text,
  template_revision      bigint,
  mcp_name               text,
  tool_name              text            not null,
  agent_id               text,
  agent_session_id       text,
  agent_run_id           text,
  caller_type            text,
  caller_id              text,

  --region include(status, Pending, Running, Succeeded, Failed, Rejected, Cancelled)
  status text not null default 'Pending' check (status in ('Pending', 'Running', 'Succeeded', 'Failed', 'Rejected', 'Cancelled')),
  --endregion
  input                  jsonb,
  output                 jsonb,
  error_code             text,
  error_message          text,
  started_at             timestamptz,
  completed_at           timestamptz,
  duration_ms            bigint,

  approval_status        text            not null default 'NotRequired' check (approval_status in ('NotRequired', 'Pending', 'Approved', 'Rejected', 'Expired', 'Cancelled')),
  approval_requested_at  timestamptz,
  approval_by_type       text,
  approval_by_id         text,
  approval_at            timestamptz,
  approval_note          text,

  billing_status         text            not null default 'NotBillable' check (billing_status in ('NotBillable', 'Pending', 'Rated', 'Billed', 'Failed', 'Waived')),
  quantity               numeric(24, 12) not null default 1,
  unit                   text,
  unit_price             numeric(24, 12) not null default 0,
  amount                 numeric(24, 12) not null default 0,
  currency               text,
  billing_reference_id   text,
  billing_metadata       jsonb,

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp
  --endregion
);
