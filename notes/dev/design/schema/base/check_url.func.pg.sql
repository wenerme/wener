-- ---------------------------------------------------------------------------
-- Validate HTTP(S) URL:
--   - pure ASCII, no whitespace or control characters
--   - rejects embedded userinfo (user:pass@host)
--   - validates optional port range (1..65535)
--   - optional toggles for http://, query string, and fragment
-- STRICT returns NULL on NULL input, so CHECK (check_url(url)) works for
-- both nullable and NOT NULL columns.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_url(
    val            text,
    max_len        integer DEFAULT 2048,
    allow_http     boolean DEFAULT true,
    allow_query    boolean DEFAULT true,
    allow_fragment boolean DEFAULT false
)
    RETURNS boolean
    LANGUAGE sql
    IMMUTABLE
    STRICT
    PARALLEL SAFE
AS
$$
SELECT octet_length(val) = char_length(val)
   AND octet_length(val) BETWEEN 8 AND max_len
   AND val !~ '[[:space:][:cntrl:]]'
   AND val !~ '^https?://[^/?#]*@'
   AND (CASE WHEN allow_http THEN val ~ '^https?://' ELSE val ~ '^https://' END)
   AND (allow_query OR position('?' IN val) = 0)
   AND (allow_fragment OR position('#' IN val) = 0)
   AND val ~ '^https?://(\[[0-9A-Fa-f:]+\]|[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?)*)(:[0-9]{1,5})?(/[^?#]*)?(\?[^#]*)?(#.*)?$'
   AND (
       substring(val FROM '^https?://(?:\[[0-9A-Fa-f:]+\]|[^/?#:]+):([0-9]{1,5})(?:[/?#]|$)') IS NULL
       OR substring(val FROM '^https?://(?:\[[0-9A-Fa-f:]+\]|[^/?#:]+):([0-9]{1,5})(?:[/?#]|$)')::integer BETWEEN 1 AND 65535
   );
$$;

COMMENT ON FUNCTION check_url(text, integer, boolean, boolean, boolean) IS 'Validate HTTP(S) URL without credentials or control characters';
