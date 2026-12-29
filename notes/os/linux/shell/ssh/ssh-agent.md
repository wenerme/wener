---
title: ssh-agent
---

# ssh-agent

```bash
ssh-add     # 添加 ~/.ssh/id_rsa
ssh-add -l  # 显示
ssh-add -D  # 删除所有
```

- 参考
  - [ndbeals/winssh-pageant](https://github.com/ndbeals/winssh-pageant)
    - BSD-3-Clause, Go
    - 将 Pageant 请求代理到 Windows OpenSSH agent，供只支持 Pageant 的应用使用；需要 Microsoft OpenSSH。
