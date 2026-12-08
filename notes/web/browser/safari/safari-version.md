---
tags:
  - Version
---

# Safari Version

| version     | date       |
| ----------- | ---------- |
| [Safari 27.2] | 2026-10-26 |
| [Safari 27]   | 2026-09-14 |
| [Safari 26]   | 2025-09-15 |
| [Safari 18]   | 2024-09-16 |
| [Safari 17]   | 2023-09-26 |
| Safari 16.1 | 2022-10-24 |
| Safari 16.0 | 2022-09-12 |
| Safari 15.0 | 2021-09-20 |
| Safari 14.0 | 2020-09-17 |

[Safari 27.2]: https://support.apple.com/en-us/100100
[Safari 27]: https://support.apple.com/en-us/149039
[Safari 26]: https://support.apple.com/en-us/125113
[Safari 18]: https://support.apple.com/en-us/121241
[Safari 17]: https://support.apple.com/en-us/120330

- Safari 18 后直接改为 Safari 26，与 Apple 平台的新版本号对齐。17 起表中的日期采用 Apple 的 macOS 发布记录。
- Safari 随 [macOS](../../../os/macos/macos-version.md) 提供，也会为旧系统单独发布更新：Safari 26 提供给 Sonoma、Sequoia；Safari 27 和 27.2 提供给 Sequoia、Tahoe。见 [Apple 安全性发布][Safari 27.2]。
- [Safari Release Notes](https://developer.apple.com/documentation/safari-release-notes)
- https://developer.apple.com/safari/resources/
- https://developer.apple.com/safari/
- https://developer.apple.com/safari/technology-preview/
- [Safari version history](https://en.wikipedia.org/wiki/Safari_version_history)

## 安装 Safari 14

```bash
curl 'http://swcdn.apple.com/content/downloads/28/16/071-89247-A_FL3O60MWEW/t9239srrs8ctufwxntefzkmvjhdqzvllb2/Safari14.1.2MojaveAuto.pkg' --output Safari14.1.2MojaveAuto.pkg
pkgutil --expand-full Safari14.1.2MojaveAuto.pkg ~/Downloads/Safari

open Safari/Payload/Applications/Safari.app
```

- https://swscan.apple.com/content/catalogs/others/index-10.15seed-10.15-10.14-10.13-10.12-10.11-10.10-10.9-mountainlion-lion-snowleopard-leopard.merged-1.sucatalog.gz
- https://gist.github.com/homebysix/5f2470f2ccfcc2d8bb5f882f89e2848b
- https://github.com/zhangyoufu/swscan.apple.com/blob/master/url.txt
