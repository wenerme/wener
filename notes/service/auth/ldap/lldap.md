---
title: LLDAP
---

# LLDAP

- 参考
  - [lldap/lldap](https://github.com/lldap/lldap)
    - GPL-3.0, Rust
    - 用于认证的轻量 LDAP 实现；上游说明开发速度放缓，非紧急修复的审查也可能需要数月。
    - 支持 TOTP、MFA
    - 支持 SQLite、MySQL、PostgreSQL
      - by sea-orm
    - 内置 WebUI，支持 [GraphQL](https://github.com/lldap/lldap/blob/main/schema.graphql)

```bash
# http://127.0.0.1:17170
# admin,LLDAP_LDAP_USER_PASS
docker run --rm -it \
  -p 3890:3890 \
  -p 17170:17170 \
  -v $PWD/data:/data \
  -e UID=1000 \
  -e GID=1000 \
  -e TZ=Asia/Shanghai \
  -e LLDAP_JWT_SECRET=LLDAP_JWT_SECRET \
  -e LLDAP_LDAP_USER_PASS=LLDAP_LDAP_USER_PASS \
  -e LLDAP_LDAP_BASE_DN=dc=wener,dc=me \
  --name lldap nitnelave/lldap:stable

cat data/lldap_config.toml
file data/private_key
sqlite3 data/users.db .schema
```

- 默认管理员名字 admin
- 内置分组
  - lldap_admin
  - lldap_password_manager
  - lldap_strict_readonly
