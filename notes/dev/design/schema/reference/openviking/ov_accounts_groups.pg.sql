CREATE TABLE ov_accounts_groups (
    group_pk BIGSERIAL PRIMARY KEY,
    service_name VARCHAR(255) COLLATE "C" NOT NULL,
    account_pk BIGINT NOT NULL,
    group_id VARCHAR(255) COLLATE "C" NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP(6) NOT NULL,
    CONSTRAINT fk_ov_accounts_group_account FOREIGN KEY (service_name, account_pk)
        REFERENCES ov_accounts (service_name, account_pk) ON DELETE CASCADE,
    CONSTRAINT uq_ov_accounts_group_identity UNIQUE (service_name, account_pk, group_id),
    CONSTRAINT uq_ov_accounts_group_service_pk UNIQUE (service_name, group_pk),
    CONSTRAINT uq_ov_accounts_group_account_pk UNIQUE (service_name, account_pk, group_pk)
);
