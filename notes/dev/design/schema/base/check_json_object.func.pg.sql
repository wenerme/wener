-- ---------------------------------------------------------------------------
-- Validate that a jsonb value is a JSON object
-- STRICT returns NULL on NULL input, so CHECK (check_json_object(col)) works
-- for both nullable and NOT NULL columns.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_json_object(val jsonb)
    RETURNS boolean
    LANGUAGE sql
    IMMUTABLE
    STRICT
    PARALLEL SAFE
AS
$$
SELECT jsonb_typeof(val) = 'object';
$$;

COMMENT ON FUNCTION check_json_object(jsonb) IS 'Validate that a jsonb value is a JSON object';
