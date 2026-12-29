---
title: Mattermost IM 设计
---

# Mattermost IM 设计

## 频道计数与成员状态

Mattermost v10.11.0 的 `Post` 属于频道；`RootId` 为空是根帖，回复指向根帖。发送路径写 `Post` 和频道计数，无需为普通新帖同步更新全员的成员记录。

| 计数口径 | 频道侧               | 成员侧                           |
| -------- | -------------------- | -------------------------------- |
| 全部帖子 | `TotalMsgCount`      | `MsgCount`：该成员的已看基线     |
| 仅根帖   | `TotalMsgCountRoot`  | `MsgCountRoot`：同口径的已看基线 |
| 提及     | 不从全频道帖子数推导 | 成员提及计数另行更新             |

例如总帖子从 100 增到 105、根帖从 32 增到 33，没推进基线的成员对应 5 个帖子、1 个根帖未读。两者可以服务不同的线程视图，不能混用计数列。消息 ID 即使可排序，也不是这里的减数。

## 历史、已读与重连

- `GET /api/v4/channels/{channel_id}/posts` 读服务端历史。支持页码和 `before` / `after` 等分页参数；`since` 模式不和这些分页参数混用。`View Channel` 才处理个人已读和推送状态。打开历史列表不等于提交 View 请求。
- 在线更新走 WebSocket。v10.11.0 客户端重连带 `connection_id` 和 `sequence_number`；`hello` 给出不同连接 ID 时，会调用漏事件回调，把补同步交给上层。能尝试接续同一连接并不意味着任意离线时长、重启或换节点后都有一条可完整重放的永久流。

## 消息留存

- 已读或已同步都不移除共享帖子；服务端按全局或自定义 Data Retention Policy 运行删除任务，处理到期的消息和文件。
- 个人已读推进的是计数基线；软删除先改变历史可见性；永久删除是单独的清理动作，也不能撤回用户已经下载的端侧副本。

**设计取舍**：共享计数减少普通写入的成员侧成本，前提是计数口径一致。需要过滤消息、按线程改变角标或记录提及时，保留各自的统计基线，不把它们硬塞进一个未读数。

## 参考

- [mattermost/mattermost](https://github.com/mattermost/mattermost)
  - 可自托管的团队协作平台，提供频道聊天、语音和工作流；上面的未读计数和重连行为以 v10.11.0 为准。
- [Mattermost v10.11.0：Post / Channel SQL store](https://github.com/mattermost/mattermost/tree/v10.11.0/server/channels/store/sqlstore)
- [Mattermost v10.11.0：WebSocket 客户端](https://github.com/mattermost/mattermost/blob/v10.11.0/webapp/platform/client/src/websocket.ts)
- [Mattermost API：Get posts for a channel](https://docs.mattermost.com/api/reference/get-posts-for-channel)
- [Mattermost：Data retention policy](https://docs.mattermost.com/administration-guide/comply/data-retention-policy)
