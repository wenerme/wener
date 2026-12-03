-- ---------------------------------------------------------------------------
-- Validate normalized lowercase ASCII email address (RFC 5321 length limits)
-- STRICT returns NULL on NULL input, so CHECK (check_email(email)) works for
-- both nullable and NOT NULL columns.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_email(val text)
    RETURNS boolean
    LANGUAGE sql
    IMMUTABLE
    STRICT
    PARALLEL SAFE
AS
$$
SELECT val = lower(btrim(val, E' \t\n\r\f\v'))
   AND octet_length(val) = char_length(val)
   AND octet_length(val) <= 254
   AND octet_length(split_part(val, '@', 1)) BETWEEN 1 AND 64
   AND octet_length(split_part(val, '@', 2)) BETWEEN 1 AND 253
   AND val ~ '^[a-z0-9!#$%&''*+/=?^_`{|}~-]+(\.[a-z0-9!#$%&''*+/=?^_`{|}~-]+)*@[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?(\.[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?)*$';
$$;

COMMENT ON FUNCTION check_email(text) IS 'Validate normalized lowercase ASCII email address';
