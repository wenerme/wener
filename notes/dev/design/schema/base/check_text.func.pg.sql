-- ---------------------------------------------------------------------------
-- Validate trimmed text with length bounds.
--   - multiline = false (default): rejects all ASCII control characters
--   - multiline = true: allows \t, \n, \r while rejecting other control chars
-- STRICT returns NULL on NULL input, so CHECK (check_text(col)) works for
-- both nullable and NOT NULL columns.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_text(
    val       text,
    max_len   integer DEFAULT 256,
    min_len   integer DEFAULT 1,
    multiline boolean DEFAULT false
)
    RETURNS boolean
    LANGUAGE sql
    IMMUTABLE
    STRICT
    PARALLEL SAFE
AS
$$
SELECT val = btrim(val, E' \t\n\r\f\v')
   AND char_length(val) BETWEEN min_len AND max_len
   AND (
       CASE
           WHEN multiline THEN val !~ '[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'
           ELSE val !~ '[[:cntrl:]]'
       END
   );
$$;

COMMENT ON FUNCTION check_text(text, integer, integer, boolean) IS 'Validate trimmed text within length bounds (single-line by default)';
