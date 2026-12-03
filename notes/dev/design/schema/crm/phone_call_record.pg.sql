-- Phone call detail record (CDR) with optional recording & transcription
create table if not exists phone_call_record
(
  --region include(id, prefix=pcrec, eid)
  id  text primary key default gen_type_id('pcrec'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  --endregion

  --region timing
  direction           text        check (direction in ('Inbound', 'Outbound')),
  initialized_at      timestamptz,
  ringing_started_at  timestamptz,
  answered_at         timestamptz,
  released_at         timestamptz,
  terminator          text,
  ringing_seconds     integer     generated always as (extract(epoch from answered_at - ringing_started_at)) stored,
  talk_seconds        integer     generated always as (extract(epoch from released_at - answered_at)) stored,
  total_seconds       integer     generated always as (extract(epoch from released_at - initialized_at)) stored,
  --endregion timing

  --region content
  summary             text,
  transcript          text,
  subtitle            text,
  subtitle_url        text,
  recording_url       text,
  recording_sha256    text,
  recording_md5       text,
  --endregion content

  --region caller
  caller_type         text,
  caller_id           text,
  caller_name         text,
  caller_number       text,
  --endregion caller

  --region callee
  callee_type         text,
  callee_id           text,
  callee_name         text,
  callee_number       text,
  --endregion callee

  --region agent
  agent_type          text,
  agent_id            text,
  agent_name          text,
  agent_number        text,
  agent_external_id   text,
  --endregion agent

  --region relation
  contact_id          text        references crm_contact (id) on delete set null,
  contact_name        text,
  contact_number      text,
  contact_external_id text,
  lead_id             text        references crm_lead (id) on delete set null,
  --endregion relation

  --region include(fields, tags, notes, metadata, raw)
  tags     text[] not null default '{}',
  notes    text,
  metadata jsonb  not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(state, Active, Disabled, Archived, status, status_default=Active)
  state                text not null default 'Active' check (state in ('Active', 'Disabled', 'Archived')),
  status               text not null default 'Active',
  status_reason        text,
  status_changed_at    timestamptz,
  status_changed_by_id text,
  --endregion

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  --region include(meta)
  attributes jsonb not null default '{}'::jsonb,
  properties jsonb not null default '{}'::jsonb,
  extensions jsonb not null default '{}'::jsonb
  --endregion
);
