-- Validate a slash-separated logical path, either absolute or relative.
-- Allow root (/); reject blank paths, ASCII control characters, backslashes,
-- empty segments, and "." or ".." segments. No filesystem lookup.
CREATE OR REPLACE FUNCTION check_path(val text)
    RETURNS boolean
    LANGUAGE sql
    IMMUTABLE
    STRICT
    PARALLEL SAFE
AS
$$
SELECT val = '/' OR (
    btrim(val) <> ''
    AND strpos(val, chr(92)) = 0
    AND val COLLATE "C" !~ '[[:cntrl:]]|//|/$|(^|/)[.]{1,2}(/|$)'
);
$$;

COMMENT ON FUNCTION check_path(text) IS 'Check normalized slash-separated logical path syntax without validating segments as IDs';
