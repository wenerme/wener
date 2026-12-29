---
title: IDE
---

# IDE

- IDE - Integrated Development Environment
- [Awesome](./ide-awesome.md)
- Web REPL/Playground
  - https://repl.it/
- Nodepad++
- Vim
  - 参考
    - [spf13/spf13-vim](https://github.com/spf13/spf13-vim)
      - 面向 Vim、GVim 和 MacVim 的插件与配置发行版；README 中的第 3 版使用 Vundle 管理插件。
- Emacs
- [styfle/awesome-online-ide](https://github.com/styfle/awesome-online-ide)
- 参考
  - [From Theia to OpenVSCode Server - A history of Cloud IDEs](https://www.gitpod.io/blog/cloud-ide-history)
    - 2021

```bash
# --connection-token YOUR_TOKEN
# --connection-token-file YOUR_SECRET_TOKEN_FILE
docker run -it --init -p 3000:3000 -v "$(pwd):/home/workspace:cached" gitpod/openvscode-server
```
