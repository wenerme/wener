-- ---------------------------------------------------------------------------
-- Typed business ID: constrained type prefix + UUIDv7, readable and K-sortable
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION gen_type_id(typ text)
    RETURNS text
    LANGUAGE plpgsql
    VOLATILE
    STRICT
AS
$$
BEGIN
    IF typ !~ '^[a-z][a-z0-9]{0,15}$' THEN
        RAISE EXCEPTION USING
            ERRCODE = '22023',
            MESSAGE = 'invalid id type prefix';
    END IF;
    RETURN typ || '_' || replace(uuidv7()::text, '-', '');
END;
$$;
COMMENT ON FUNCTION gen_type_id(text) IS 'Generate a typed text ID using a constrained prefix and UUIDv7';
