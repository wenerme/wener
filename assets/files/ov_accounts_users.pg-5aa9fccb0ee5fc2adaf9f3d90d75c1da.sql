CREATE TABLE ov_accounts_users (
    user_pk BIGSERIAL PRIMARY KEY,
    service_name VARCHAR(255) COLLATE "C" NOT NULL,
    account_pk BIGINT NOT NULL,
    user_id VARCHAR(255) COLLATE "C" NOT NULL,
    role VARCHAR(16) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP(6) NOT NULL,
    deletion_task_id VARCHAR(64),
    deletion_owner_account_id VARCHAR(255) COLLATE "C",
    deletion_owner_user_id VARCHAR(255) COLLATE "C",
    frozen_files TEXT,
    CONSTRAINT fk_ov_accounts_user_account FOREIGN KEY (service_name, account_pk)
        REFERENCES ov_accounts (service_name, account_pk) ON DELETE CASCADE,
    CONSTRAINT uq_ov_accounts_user_identity UNIQUE (service_name, account_pk, user_id),
    CONSTRAINT uq_ov_accounts_user_service_pk UNIQUE (service_name, user_pk),
    CONSTRAINT uq_ov_accounts_user_account_pk UNIQUE (service_name, account_pk, user_pk)
);
CREATE INDEX ix_ov_accounts_user_admin ON ov_accounts_users (service_name, account_pk, role);
CREATE INDEX ix_ov_accounts_user_deletion ON ov_accounts_users (service_name, deletion_task_id);
CREATE INDEX ix_ov_accounts_user_active_created ON ov_accounts_users (service_name, account_pk, deletion_task_id, created_at, user_pk);
CREATE INDEX ix_ov_accounts_user_role_active_created ON ov_accounts_users (service_name, account_pk, role, deletion_task_id, created_at, user_pk);
