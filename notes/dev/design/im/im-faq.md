---
tags:
  - FAQ
---

# IM 设计 FAQ

## 入群前历史消息是否可见？

- 不可见：设置 `visible_from_seq = current_last_seq + 1`。
- 可见全部：适合公开群、频道、知识库型讨论。
- 可见最近 N 条：适合兼顾上下文和隐私。

可见起点是成员的历史访问范围，不是个人已读水位。会话预览、历史、搜索和附件要用同一套可见规则。

## 撤回和删除有什么区别？

- 撤回：发送者或管理员让原本能看到消息的人看到「该消息已撤回」，通常有时间窗口。
- 删除：对某个用户隐藏，或管理员全局删除；可见性变化不一定改变消息事实。
- 审计记录是否保留、保留多久，按合规和数据留存策略决定。

## 已读回执要不要精确到每条消息？

- 如果只问「对方是否已读到这条」，连续的 `last_read_seq` 通常足够，不用每条写 Receipt。
- 如果要逐条独立确认、跨设备证明送达、记录每条的确认时间，才需要相应的个人或设备记录。公开已读人数和个人未读状态可独立取舍。

## Agent Session 能直接用 Message 做输入队列吗？

用 [`ai_agent_input`](../schema/ai/agent/ai_agent_input.pg.sql) 记录已受理的输入，绑定 Run 后再把实际接收的输入写入历史。用户消息也可能来自历史导入，`role = 'user'` 不表示该喂给 Agent；`assistant` / `tool` 的输出也不参与输入认领。

Subscription Delivery 投到 Session Inbox，不直接写历史消息。外部 Adapter 需要转发时再走 [Agent Command](../schema/ai/agent/ai_agent_command.pg.sql)；投递受理不等于 Run 已消费。
