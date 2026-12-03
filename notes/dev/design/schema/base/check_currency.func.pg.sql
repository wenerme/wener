-- ---------------------------------------------------------------------------
-- Validate ISO 4217 three-letter uppercase currency code (e.g. CNY, USD, EUR, JPY).
-- STRICT returns NULL on NULL input, so CHECK (check_currency(currency)) works for
-- both nullable and NOT NULL columns.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_currency(val text)
    RETURNS boolean
    LANGUAGE sql
    IMMUTABLE
    STRICT
    PARALLEL SAFE
AS
$$
SELECT octet_length(val) = 3
   AND val ~ '^[A-Z]{3}$';
$$;

COMMENT ON FUNCTION check_currency(text) IS 'Validate ISO 4217 three-letter uppercase currency code (e.g. CNY, USD)';
