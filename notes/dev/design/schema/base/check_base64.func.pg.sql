-- ---------------------------------------------------------------------------
-- Validate Base64 / Base64URL string (RFC 4648)
--   - url_safe = false (default): standard alphabet [A-Za-z0-9+/]
--   - url_safe = true: URL-safe alphabet [A-Za-z0-9_-]
--   - padded = true (default): requires 4-char blocks with '=' / '==' padding
--   - padded = false: unpadded (length mod 4 in {0, 2, 3})
-- STRICT returns NULL on NULL input, so CHECK (check_base64(col)) works for
-- both nullable and NOT NULL columns.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_base64(
    val      text,
    url_safe boolean DEFAULT false,
    padded   boolean DEFAULT true
)
    RETURNS boolean
    LANGUAGE sql
    IMMUTABLE
    STRICT
    PARALLEL SAFE
AS
$$
SELECT octet_length(val) = char_length(val)
   AND CASE
           WHEN NOT url_safe AND padded THEN
               val ~ '^([A-Za-z0-9+/]{4})*([A-Za-z0-9+/]{2}==|[A-Za-z0-9+/]{3}=|[A-Za-z0-9+/]{4})$'
           WHEN NOT url_safe AND NOT padded THEN
               val ~ '^([A-Za-z0-9+/]{4})*([A-Za-z0-9+/]{2,4})$'
           WHEN url_safe AND padded THEN
               val ~ '^([A-Za-z0-9_-]{4})*([A-Za-z0-9_-]{2}==|[A-Za-z0-9_-]{3}=|[A-Za-z0-9_-]{4})$'
           ELSE
               val ~ '^([A-Za-z0-9_-]{4})*([A-Za-z0-9_-]{2,4})$'
       END;
$$;

COMMENT ON FUNCTION check_base64(text, boolean, boolean) IS 'Validate RFC 4648 Base64 or Base64URL string';
