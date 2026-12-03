---
title: Telegram
redirects:
  - /notes/service/im/telegram
---

# Telegram

- [Telegram Reference](./telegram-reference.md) - 接入方式、Chat 类型、Chat ID 换算
- [Telegram FAQ](./telegram-faq.md) - Bot API vs MTProto、相册多事件、UTF-16 实体偏移
- [Bot API Reference](./bot/telegram-bot-reference.md) / [Bot FAQ](./bot/telegram-bot-faq.md) / [Bot Awesome](./bot/telegram-bot-awesome.md)
  - [MarkdownV2](./bot/telegram-markdownv2.md) / [HTML](./bot/telegram-html.md)
- [MTProto Reference](./mtproto/telegram-mtproto-reference.md) / [TL Schema](./mtproto/tl-schema.md)

## 官方网址

- [telegram.org](https://telegram.org) - 官网
  - [Applications](https://telegram.org/apps) - 官方客户端与开源应用索引
- [my.telegram.org](https://my.telegram.org) - 开发者控制台（申请 MTProto `api_id` / `api_hash`）
- [core.telegram.org](https://core.telegram.org) - 开发者文档总入口
  - [Bots](https://core.telegram.org/bots) / [Bot API](https://core.telegram.org/bots/api) - Bot 平台与 HTTP API 参考
  - [Mini Apps](https://core.telegram.org/bots/webapps) - Telegram Web Apps / Mini Apps 文档
  - [TDLib](https://core.telegram.org/tdlib) - 跨平台客户端核心库文档
  - [MTProto](https://core.telegram.org/mtproto) - 传输与加密协议规范
  - [TL Schema](https://core.telegram.org/schema) - MTProto API 类型与方法定义
  - [Gateway API](https://core.telegram.org/gateway) - 验证码消息发送服务
  - [Widgets](https://core.telegram.org/widgets) - 网页登录、帖子嵌入与评论组件
- [translations.telegram.org](https://translations.telegram.org) - 官方多语言众包翻译平台
- [bugs.telegram.org](https://bugs.telegram.org) - 官方 Bug 与功能建议追踪平台
- [telegra.ph](https://telegra.ph) - 官方轻量发布平台（支持 Instant View）
- [fragment.com](https://fragment.com) - 官方用户名、匿名号码与 Stars / TON 交易平台

## 官方开源项目

- [tdlib/td](https://github.com/tdlib/td)
  - BSL-1.0, C++
  - 跨平台 Telegram 客户端核心库（TDLib）
- [tdlib/telegram-bot-api](https://github.com/tdlib/telegram-bot-api)
  - BSL-1.0, C++
  - 官方 Local Bot API Server，自托管支持 2000 MB 文件上传与无限制下载
- [telegramdesktop/tdesktop](https://github.com/telegramdesktop/tdesktop)
  - GPL-3.0, C++
  - 官方跨平台桌面客户端（Windows / macOS / Linux）
- [TelegramMessenger/Telegram-Android](https://github.com/TelegramMessenger/Telegram-Android)
  - GPL-2.0, Java
  - 官方 Android 客户端
- [TGX-Android/Telegram-X](https://github.com/TGX-Android/Telegram-X)
  - GPL-3.0, Java
  - 基于 TDLib 的官方 Android 客户端（Telegram X）
- [TelegramMessenger/Telegram-iOS](https://github.com/TelegramMessenger/Telegram-iOS)
  - 官方 iOS 客户端（Swift）
- [TelegramMessenger/telegram-macos](https://github.com/TelegramMessenger/telegram-macos)
  - GPL-2.0, Swift
  - 官方原生 macOS 客户端
- [Ajaxy/telegram-tt](https://github.com/Ajaxy/telegram-tt)
  - GPL-3.0, TypeScript
  - 官方 Web A 客户端
- [morethanwords/tweb](https://github.com/morethanwords/tweb)
  - GPL-3.0, TypeScript
  - 官方 Web K 客户端
- [TelegramMessenger/MTProxy](https://github.com/TelegramMessenger/MTProxy)
  - 官方 MTProto 代理服务端（C）

## 社区客户端与工具

- [gotd/td](https://github.com/gotd/td)
  - MIT, Golang
  - Telegram client, in Go. (MTProto API)
- [aykutalparslan/Telegram-Server](https://github.com/aykutalparslan/Telegram-Server)
  - GPLv3, Java
  - Unofficial Telegram Server
- [LonamiWebs/Telethon](https://github.com/LonamiWebs/Telethon)
  - MIT, Python
  - Pure Python 3 MTProto API Telegram client library
- https://github.com/jackwener/tg-cli
