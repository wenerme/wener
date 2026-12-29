create table if not exists ai_model_price
(
  --region include(id, prefix=aimpr, uid=v7)
  id  text primary key default gen_type_id('aimpr'),
  uid uuid not null default uuidv7() unique,
  --endregion

  model_name               text            not null,
  --region include(fields, revision)
  revision bigint not null default 1,
  --endregion
  previous_price_id        text            references ai_model_price (id),
  source_url               text,
  effective_start_at       timestamptz,
  currency                 text, -- ISO 4217, e.g. USD

  input_token_per_1m       numeric(24, 12) not null default 0,
  output_token_per_1m      numeric(24, 12) not null default 0,
  reasoning_token_per_1m   numeric(24, 12) not null default 0,
  image_token_per_1m       numeric(24, 12) not null default 0,
  cache_read_token_per_1m  numeric(24, 12) not null default 0,
  cache_write_token_per_1m numeric(24, 12) not null default 0,

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  unique (model_name, revision)
);
