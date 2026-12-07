CREATE TABLE ov_accounts_group_members (
    service_name VARCHAR(255) COLLATE "C" NOT NULL,
    account_pk BIGINT NOT NULL,
    group_pk BIGINT NOT NULL,
    user_pk BIGINT NOT NULL,
    PRIMARY KEY (service_name, account_pk, group_pk, user_pk),
    CONSTRAINT fk_ov_accounts_member_group FOREIGN KEY (service_name, account_pk, group_pk)
        REFERENCES ov_accounts_groups (service_name, account_pk, group_pk) ON DELETE CASCADE,
    CONSTRAINT fk_ov_accounts_member_user FOREIGN KEY (service_name, account_pk, user_pk)
        REFERENCES ov_accounts_users (service_name, account_pk, user_pk) ON DELETE CASCADE
);
CREATE INDEX ix_ov_accounts_member_user ON ov_accounts_group_members (service_name, account_pk, user_pk);
