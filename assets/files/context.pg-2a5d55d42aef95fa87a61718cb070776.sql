-- 上下文统一集合（pgvector 后端，默认表名 context）。
-- 统一承载 Resource / Memory / Skill 的索引记录，实际向量维度由 embedding 模型决定（此处 768 为示例）。
create table context (
    id                    varchar(256) primary key,
    uri                   text,         -- viking:// URI，如 viking://resources/docs/auth
    type                  text,         -- 预留具体资源类型（file / directory / image / repository 等）
    context_type          text,         -- resource | memory | skill
    sparse_vector         jsonb,        -- 稀疏向量 { [term]: weight }，用于混合检索
    created_at            bigint,       -- epoch ms
    updated_at            bigint,       -- epoch ms
    active_count          bigint,       -- 使用/命中热度计数
    level                 bigint,       -- 0 = L0 (.abstract.md) / 1 = L1 (.overview.md) / 2 = L2 (原文)
    name                  text,
    description           text,
    tags                  text,
    search_tags           text[],
    abstract              text,         -- L0 摘要；memory 记录正文也会写入此字段（上限 50,000B）
    content               text,         -- 检索用文本；原文由 AGFS 保存
    md5                   text,         -- 源文件内容 md5，用于增量 diff 跳过未变文件
    account_id            text,
    owner_user_id         text,
    acl_mode              text,         -- none | inherit | restricted
    acl_direct_grants     text[],       -- 直接授权 token，如 1:user:demo；1/3/7 对应 read/write/manage，空用 ['none']
    acl_inherited_grants  text[],       -- 继承授权 token，编码同上
    _ov_content_empty     boolean not null default true, -- 区分空字符串与 NULL
    vector                vector(768)   -- 稠密向量，支持 pgvector HNSW（<=2000 维）或 flat
);

-- 运行时按 ScalarIndex 逐列创建索引，pgvector 后端此处未指定索引方法（默认 B-tree）。
-- 启用 HNSW 时创建物理向量索引（例如 cosine）：
-- create index idx_context_default_vec on context using hnsw (vector vector_cosine_ops) with (m = 16, ef_construction = 64);
