------------------------
-- get current user id as text
------------------------
CREATE OR REPLACE FUNCTION current_user_id() RETURNS text
    LANGUAGE plpgsql
    STABLE
    PARALLEL SAFE
AS
$$
DECLARE
    uid text := nullif(current_setting('user.id', true), '')::text;
BEGIN
    IF uid IS NULL THEN
        RAISE EXCEPTION 'Missing user in context'
            USING HINT = 'Please check your execution context';
    END IF;
    RETURN uid;
END;
$$;
