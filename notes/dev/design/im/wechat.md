---
title: 微信 IM 设计
---

# 微信 IM 设计

范围是个人微信（Weixin）和国际 WeChat，不包含企业微信会话存档。以下分别依据公开策略和微信 4.x 桌面端本地 SQLite 结构，后者不能说明服务端怎么写库。

## 设备历史与近期同步

大陆微信隐私指引 §1.35 将聊天记录归于终端保存，用户可以自行备份、删除或迁移。近期同步和恢复完整历史用的不是同一种副本：

| 路径 | 数据来源与触发 |
| --- | --- |
| 桌面近期同步 | 桌面同步说明称登录或待机唤醒时同步一次近期记录，建议主设备保持活跃。不承诺凭账号全量回放。 |
| 新旧设备迁移 | 从仍有聊天记录的设备迁移已有历史；源端记录丢失时，不能把迁移当成重新从服务器读取。 |
| Windows 备份与恢复 | 备份留在电脑，还可以从电脑删除。客服说明恢复时需手机确认，将备份记录合并到手机，而不是覆盖手机原有记录。 |

## 客户端落库

| 本地结构 | 存什么 |
| --- | --- |
| `Msg_*` | 按会话组织的消息表，分布于 `message_*.db`。`local_id` 是表内主键，`server_id`、`sort_seq` 与 `create_time` 分开保存，不能把本地主键当跨端 ID。 |
| `Name2Id` | 本地用户名映射；群消息的 `real_sender_id` 指向所在分片的 `Name2Id.rowid`，不等于会话身份。 |
| `SessionTable` | 列表摘要、最近消息、排序时间、未读数和首条未读位置；另有 `SessionUnreadListTable_1`、`SessionUnreadStatTable_1`、`SessionDraft`。列表不必扫每条正文。 |
| `MessageResourceInfo` / `MessageResourceDetail` | 消息到媒体资源的索引，另存资源状态、大小等信息。语音数据与图片、文件等的本地资源索引不必塞在会话摘要里。 |

这些字段是本地存储、排序和显示的证据。看到 `server_seq` 不能据此确认服务端的游标范围、去重键或客户端 ACK 协议。

## 消息留存

- **大陆微信**：客服区分本机已下载的记录、未登录时的服务端暂存，以及可能过期的未下载附件。收到带附件的消息与第一次下载文件是两个动作，稍后点开可能已过期。退出登录不删除本机历史；卸载清理本机记录后，缺少备份则不能依赖服务器恢复。所查说明未给出可推广到全部个人聊天的固定暂存期。
- **国际 WeChat**：隐私政策 `Chat data` 称普通消息在送达接收设备后不久删除，最迟是发送后 72 小时；图片、音视频和文件等聊天媒体为发送后 120 小时。收藏、群公告等另有规则。这些时间只按所引 WeChat 条款理解，不套给大陆微信，也不等于用户已读才清理。
- **设计边界**：暂存能帮离线设备补送，不提供完整的云历史恢复。历史条目、附件字节和迁移副本的留存是三回事。

## 参考

- [微信隐私保护指引 §1.35](https://weixin.qq.com/cgi-bin/readtemplate?lang=zh_CN&s=privacy&t=weixin_agreement)
- [微信桌面端聊天记录同步说明](https://support.weixin.qq.com/cgi-bin/mmsupport-bin/newreadtemplate?t=wechat_agreements%2Fpage%2Fchat-record%2Fprivacy)
- [腾讯客服：聊天记录保存规则](https://kf.qq.com/faq/161224feeE3I161224MrMvqY.html)
- [腾讯客服：Windows 备份和恢复](https://kf.qq.com/faq/161224mmmUju161224A3UVrE.html)
- [WeChat Privacy Policy：Chat data](https://www.wechat.com/en/privacy_policy.html)
- [微信 4.x 桌面端本地库参考](../schema/reference/wechat/README.md)
