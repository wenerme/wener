CREATE TABLE IF NOT EXISTS snapshot_commit (
    service_name TEXT COLLATE "C" NOT NULL CHECK (octet_length(service_name) BETWEEN 1 AND 64),
    account TEXT COLLATE "C" NOT NULL,
    branch TEXT COLLATE "C" NOT NULL,
    seq BIGINT NOT NULL,
    commit_oid TEXT COLLATE "C" NOT NULL,
    parent_oid TEXT COLLATE "C",
    tree_oid TEXT COLLATE "C" NOT NULL,
    committed_at BIGINT NOT NULL,
    deleted_at BIGINT,
    integrity BYTEA NOT NULL,
    PRIMARY KEY (service_name, account, branch, seq),
    UNIQUE (service_name, account, commit_oid)
);
