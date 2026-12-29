---
title: Meilisearch
---

# Meilisearch

- [meilisearch/meilisearch](https://github.com/meilisearch/meilisearch)
  - MIT, Rust
  - 支持容错全文检索，也能结合向量语义检索做混合搜索。
  - LMDB 存储 - mmap

```bash
# https://hub.docker.com/r/getmeili/meilisearch
docker run --rm -it \
  -p 7700:7700 \
  -e MEILI_MASTER_KEY='MASTER_KEY' \
  -v $(pwd)/data:/meili_data \
  --name meilisearch getmeili/meilisearch:v1.5
```
