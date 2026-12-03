-- ---------------------------------------------------------------------------
-- UUIDv7 polyfill for PostgreSQL 13–17 (RFC 9562)
-- PostgreSQL 18+ 已内置 pg_catalog.uuidv7([shift interval])；检测到内置函数时跳过创建。
-- 仅依赖核心内置 gen_random_uuid()（PostgreSQL 13+），无需 pgcrypto 扩展。
-- 升级至 PostgreSQL 18+ 后可直接 DROP FUNCTION IF EXISTS uuidv7(interval);
-- ---------------------------------------------------------------------------
DO
$$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM pg_catalog.pg_proc p
        JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'pg_catalog'
          AND p.proname = 'uuidv7'
    ) THEN
        RAISE NOTICE 'pg_catalog.uuidv7 already exists (PostgreSQL 18+); skipping polyfill';
        RETURN;
    END IF;

    EXECUTE $fn$
        CREATE OR REPLACE FUNCTION uuidv7(shift interval DEFAULT '0 seconds'::interval)
            RETURNS uuid
            LANGUAGE plpgsql
            VOLATILE
            STRICT
            PARALLEL SAFE
        AS
        $body$
        DECLARE
            ts          timestamptz;
            ts_ms       bigint;
            unix_ts_hex text;
            rand_bytes  bytea;
        BEGIN
            ts := clock_timestamp() + shift;
            IF NOT isfinite(ts) THEN
                RAISE EXCEPTION USING
                    ERRCODE = '22023',
                    MESSAGE = 'timestamp cannot be infinite for UUIDv7';
            END IF;

            ts_ms := floor(extract(epoch FROM ts) * 1000)::bigint;
            IF ts_ms < 0 OR ts_ms > 281474976710655 THEN -- 2^48 - 1 (1970-01-01 .. ~10889)
                RAISE EXCEPTION USING
                    ERRCODE = '22008',
                    MESSAGE = 'timestamp out of range for UUIDv7';
            END IF;

            -- 48-bit Unix timestamp (ms)
            unix_ts_hex := lpad(to_hex(ts_ms), 12, '0');
            -- 复用内核 gen_random_uuid() 获取随机字节，覆盖前 6 字节并写入 version=7 / variant=10
            rand_bytes := decode(replace(gen_random_uuid()::text, '-', ''), 'hex');
            rand_bytes := overlay(rand_bytes PLACING decode(unix_ts_hex, 'hex') FROM 1 FOR 6);
            rand_bytes := set_byte(rand_bytes, 6, (get_byte(rand_bytes, 6) & 15) | 112);  -- 0x0f | 0x70
            rand_bytes := set_byte(rand_bytes, 8, (get_byte(rand_bytes, 8) & 63) | 128);  -- 0x3f | 0x80

            RETURN encode(rand_bytes, 'hex')::uuid;
        END;
        $body$;
    $fn$;

    EXECUTE $doc$
        COMMENT ON FUNCTION uuidv7(interval) IS 'RFC 9562 UUIDv7 polyfill for PostgreSQL < 18 (skipped on PostgreSQL 18+)';
    $doc$;
END;
$$;
