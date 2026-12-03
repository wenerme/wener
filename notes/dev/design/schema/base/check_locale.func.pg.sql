-- ---------------------------------------------------------------------------
-- Validate normalized BCP 47 language / locale tag (e.g. en, zh, zh-CN, zh-Hans-CN, en-US, es-419).
-- Enforces canonical casing: lowercase language, TitleCase script, UPPERCASE / 3-digit region, hyphen separators.
-- STRICT returns NULL on NULL input, so CHECK (check_locale(locale)) works for
-- both nullable and NOT NULL columns.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION check_locale(val text)
    RETURNS boolean
    LANGUAGE sql
    IMMUTABLE
    STRICT
    PARALLEL SAFE
AS
$$
SELECT octet_length(val) = char_length(val)
   AND char_length(val) BETWEEN 2 AND 35
   AND val ~ '^[a-z]{2,3}(-[A-Z][a-z]{3})?(-([A-Z]{2}|[0-9]{3}))?(-([A-Za-z0-9]{5,8}|[0-9][A-Za-z0-9]{3}))*$';
$$;

COMMENT ON FUNCTION check_locale(text) IS 'Validate normalized BCP 47 language / locale tag (e.g. en, zh-CN, zh-Hans-CN)';
