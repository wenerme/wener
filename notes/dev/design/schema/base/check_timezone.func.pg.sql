-- ---------------------------------------------------------------------------
-- Validate IANA timezone identifier format (e.g. UTC, Asia/Shanghai, America/Argentina/Buenos_Aires, Etc/GMT+8).
-- Uses IMMUTABLE syntax validation rather than querying pg_timezone_names (which scans
-- zoneinfo on disk and is STABLE), making it safe and fast for CHECK constraints.
-- STRICT returns NULL on NULL input, so CHECK (check_timezone(timezone)) works for
-- both nullable and NOT NULL columns.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_timezone(val text)
    RETURNS boolean
    LANGUAGE sql
    IMMUTABLE
    STRICT
    PARALLEL SAFE
AS
$$
SELECT octet_length(val) = char_length(val)
   AND char_length(val) BETWEEN 3 AND 64
   AND val ~ '^(UTC|GMT|Etc/(UTC|GMT([+-](0?[0-9]|1[0-4]))?)|[A-Z][A-Za-z0-9_-]{1,23}(/[A-Z0-9][A-Za-z0-9_+-]{0,31}){1,2})$';
$$;

COMMENT ON FUNCTION check_timezone(text) IS 'Validate IANA timezone identifier format (IMMUTABLE, safe for CHECK constraints)';
