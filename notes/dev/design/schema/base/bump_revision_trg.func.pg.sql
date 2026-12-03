CREATE OR REPLACE FUNCTION bump_revision_trg()
    RETURNS trigger
    LANGUAGE plpgsql
AS
$$
BEGIN
    NEW.revision = OLD.revision + 1;
    RETURN NEW;
END;
$$;

COMMENT ON FUNCTION bump_revision_trg() IS 'Increment revision monotonically before row update';
