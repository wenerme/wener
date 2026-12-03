CREATE OR REPLACE FUNCTION touch_updated_at_trg()
    RETURNS trigger
    LANGUAGE plpgsql
AS
$$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$;

COMMENT ON FUNCTION touch_updated_at_trg() IS 'Refresh updated_at before row update';
