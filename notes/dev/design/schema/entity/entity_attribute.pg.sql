-- Typed, namespaced entity attribute with an optional JSON Schema and CAS via revision
create table if not exists entity_attribute
(
  --region include(id, prefix=entatt)
  id  text primary key default gen_type_id('entatt'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(entity, required)
  entity_type text not null,
  entity_id   text not null,
  --endregion

  --region key
  namespace text not null default 'default',
  key       text not null,
  --endregion key

  --region include(visibility, System, Private, Internal, Public, default=Private)
  visibility text not null default 'Private' check (visibility in ('System', 'Private', 'Internal', 'Public')),
  --endregion

  --region value
  type         text    check (type in ('string', 'number', 'integer', 'boolean', 'object', 'array', 'null')),
  format       text, -- JSON Schema format (e.g. date-time, uri, uuid)
  json_schema  jsonb   check (json_schema is null or check_json_object(json_schema)), -- optional JSON Schema document
  value        jsonb,  -- single source of truth for the attribute value
  text_value   text    generated always as (case when jsonb_typeof(value) = 'string' then value #>> '{}' end) stored,
  number_value numeric generated always as (case when jsonb_typeof(value) = 'number' then value::numeric end) stored,
  expires_at   timestamptz, -- optional TTL for transient runtime or worker state
  --endregion value

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit, user, !delete)
  created_by_id text,
  updated_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  --endregion

  unique (entity_type, entity_id, namespace, key),
  constraint entity_attribute_value_schema_ck check (verify_json_schema(value, json_schema))
);
