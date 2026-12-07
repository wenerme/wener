-- Check the syntax of a normalized phone number, not whether it is assigned.
-- By default, accept local digits (including leading zero) or +E.164 syntax.
-- Resolve the dialing region and remove formatting before calling this function.
CREATE OR REPLACE FUNCTION check_phone_number(
    val          text,
    require_e164 boolean DEFAULT false
)
    RETURNS boolean
    LANGUAGE sql
    IMMUTABLE
    STRICT
    PARALLEL SAFE
AS
$$
SELECT val COLLATE "C" ~ '^[+][1-9][0-9]{1,14}$'
    OR (NOT require_e164 AND val COLLATE "C" ~ '^[0-9]{2,15}$');
$$;

COMMENT ON FUNCTION check_phone_number(text, boolean) IS 'Check normalized phone number syntax; require_e164 rejects numbers without an international prefix';
