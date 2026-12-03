-- ---------------------------------------------------------------------------
-- Validate lowercase ASCII URL/DNS-safe slug:
--   - starts with [a-z] (no leading digit or hyphen)
--   - ends with [a-z0-9] (no trailing hyphen)
--   - hyphen '-' only as single internal separator (no consecutive hyphens)
-- STRICT returns NULL on NULL input, so CHECK (check_slug(slug)) works for
-- both nullable and NOT NULL columns.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_slug(
    val     text,
    max_len integer DEFAULT 64,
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
   AND val ~ '^[a-z][a-z0-9]*(-[a-z0-9]+)*$';
$$;

COMMENT ON FUNCTION check_slug(text, integer, integer) IS 'Validate lowercase ASCII hyphenated slug (letter start, alphanumeric end, no consecutive hyphens)';
