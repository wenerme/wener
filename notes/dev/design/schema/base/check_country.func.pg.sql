-- ---------------------------------------------------------------------------
-- Validate ISO 3166-1 alpha-2 two-letter uppercase country / region code (e.g. CN, US, JP, SG).
-- STRICT returns NULL on NULL input, so CHECK (check_country(country)) works for
-- both nullable and NOT NULL columns.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_country(val text)
    RETURNS boolean
    LANGUAGE sql
    IMMUTABLE
    STRICT
    PARALLEL SAFE
AS
$$
SELECT octet_length(val) = 2
   AND val ~ '^[A-Z]{2}$';
$$;

COMMENT ON FUNCTION check_country(text) IS 'Validate ISO 3166-1 alpha-2 two-letter uppercase country code (e.g. CN, US)';
