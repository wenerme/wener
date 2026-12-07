-- Portable placeholder. Deployments with pg_jsonschema can replace the body
-- with jsonb_matches_schema(schema_doc::json, val) from the extension schema.
-- SQL NULL skips validation; JSON null is passed to the validator as a value.
CREATE OR REPLACE FUNCTION verify_json_schema(val jsonb, schema_doc jsonb)
    RETURNS boolean
    LANGUAGE sql
    IMMUTABLE
    STRICT
    PARALLEL SAFE
AS
$$
SELECT true;
$$;

COMMENT ON FUNCTION verify_json_schema(jsonb, jsonb) IS 'JSON Schema validation hook; the default implementation accepts all values';
