---
title: Instant Messaging
tags:
  - Service
  - IM
---

# Instant Messaging

| Level    | Name                              | Note                           |
| -------- | --------------------------------- | ------------------------------ |
| 行业     | Communication Technology          | 通讯技术行业                   |
| 细分行业 | Instant Messaging（IM）           | 即时通讯                       |
| 服务模式 | OTT Messaging                     | 基于互联网提供消息、语音等服务 |
| 产品类别 | Messaging Platform                | 消息通讯平台                   |
| 扩展领域 | Social Media / Community Platform | 社交媒体、社区平台             |
| 内容分发 | Broadcasting / Pub-Sub            | 频道广播、订阅发布             |

- [Telegram](../../platform/telegram/README.md)
- WhatsApp
- Signal
  - Secure Messaging
- Discord
  - Community Platform
- Slack
  - Team Collaboration
- 微信
- Matrix
  - Federated Messaging
- QQ
- [Awesome](./im-awesome.md)

## Message System

- [Wiki: Instant messaging](https://en.wikipedia.org/wiki/Instant_messaging)

## Resources

- [Matrix](http://matrix.org/)
- [Wiki: Matrix (communication protocol)](<https://en.wikipedia.org/wiki/Matrix_(communication_protocol)>)
- [Kickball/awesome-selfhosted#xmpp-servers](https://github.com/Kickball/awesome-selfhosted#xmpp-servers)
- [Apache ActiveMQ](http://activemq.apache.org/features.html)
  - Support XMPP
- [nsqio/nsq](https://github.com/nsqio/nsq)

- IRC - because dead simple & extendable
- Tox - because fully decentralized & encrypted
- SIP - because rock solid for voice & video

- [Matrix Client-Server API](https://matrix.org/docs/api/client-server/)
- [matrix-org/synapse](https://github.com/matrix-org/synapse)
  - Synapse: Matrix reference homeserver
- [matrix-org/dendrite](https://github.com/matrix-org/dendrite)
  - Dendrite will be a matrix homeserver written in go
- [Wiki: Comparison of instant messaging protocols](https://en.wikipedia.org/wiki/Comparison_of_instant_messaging_protocols)
- [Signal Protocol](https://en.wikipedia.org/wiki/Signal_Protocol)
- [Open Whisper Systems](https://en.wikipedia.org/wiki/Open_Whisper_Systems)
- Matrix.org 2014 Sep
- [Matrix FAQ](https://matrix.org/docs/guides/faq.html)
- [Why I won't recommend Signal anymore](https://news.ycombinator.com/item?id=12880520)
- [signalapp/Signal-Server](https://github.com/signalapp/Signal-Server)
  - You can't run your own signal server. All accounts use phone numbers in the same namespace as ID, and all messages go from the phone to opensystems.org, further on to google, and from google to the destination phone (with lots of encryption being added and removed at various points). This has advantages (it's difficult for the Man distinguish a received signal message from other android notifications) but also disadvantage (moxie can do traffic analysis and you can't do anything about it).
- [Signal vs Telegram in terms of protocols](https://crypto.stackexchange.com/questions/31418/signal-vs-telegram-in-terms-of-protocols)
- [Signal vs Matrix](https://www.slant.co/versus/1989/12764/~signal_vs_matrix)
- [Mattermost](https://www.mattermost.org/)
- [Apache OpenMeetings](http://openmeetings.apache.org/)
- [WebRTC](https://chromium.googlesource.com/external/webrtc)
