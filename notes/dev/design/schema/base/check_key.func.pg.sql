-- ---------------------------------------------------------------------------
-- Validate lowercase ASCII system key (team.key, auth_role.key, setting.key, scope, action):
--   - starts with [a-z] (no leading digit or symbol)
--   - ends with [a-z0-9] (no trailing symbol)
--   - allows single internal separators from . _ : - (no consecutive symbols)
-- STRICT returns NULL on NULL input, so CHECK (check_key(key)) works for
-- both nullable and NOT NULL columns.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_key(
    val     text,
    max_len integer DEFAULT 128,
    min_len integer DEFAULT 1
)
    RETURNS boolean
    LANGUAGE sql
    IMMUTABLE
    STRICT
    PARALLEL SAFE
AS
$$
SELECT octet_length(val) = char_length(val)
   AND char_length(val) BETWEEN min_len AND max_len
   AND val ~ '^[a-z][a-z0-9]*([._:-][a-z0-9]+)*$';
$$;

COMMENT ON FUNCTION check_key(text, integer, integer) IS 'Validate lowercase ASCII system key (letter start, alphanumeric end, separators . _ : -)';
