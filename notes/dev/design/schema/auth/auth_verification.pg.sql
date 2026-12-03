-- Better Auth style verification / challenge record (OTP, email verification, password reset, OAuth state)
create table if not exists auth_verification
(
  --region include(id, prefix=authver)
  id  text primary key default gen_type_id('authver'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  purpose      text        not null, -- e.g. EmailVerify, PasswordReset, OAuthState, MagicLink, PhoneOtp
  identifier   text        not null, -- email, phone, state key, or subject identifier
  value        text        not null, -- hashed token / verification code / signed state payload
  data         jsonb       not null default '{}'::jsonb,
  expires_at   timestamptz not null,
  consumed_at  timestamptz,

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  unique (purpose, identifier),
  check (expires_at > created_at)
);
