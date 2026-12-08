---
tags:
  - Model
---

# Decision Model

- Decision Model / 决策模型
- Classifer Model / 分类模型
- Structured Inference Model / 结构化推断模型
- Semantic Query
- type
  - choice / 选择
    - 归类与分流
  - score / 评分
    - 程度评估与分级
  - noul / 是否
    - 单一事实确认
  - box - 定位
    - 在哪里
  - point
  - bbox
- Decision - noul/choice/score/rank
- Refression - number/range
- Grounding - poin/box/mask/span (text span)/interval (video,audio)
- Extraction - field/entity/relation
- Representation - embedding
- 参考
  - https://system-one.dev/
    - https://system-one.dev/en/models/clairic
      - 支持 text, number, date, time, datetime, duration, list. estimate, forecast

```json
{
  "model": "jev-latest",
  "state": { "message": "I was charged twice for one order." },
  "questions": {
    "team": {
      "type": "choice",
      "instructions": "Choose the reviewing team.",
      "criteria": { "billing": "Payments and refunds", "support": "Technical help" }
    },
    "urgency": {
      "type": "score",
      "instructions": "Evaluate urgency with the ordered rubric.",
      "criteria": ["Normal review", "Timely response", "Immediate human attention"]
    },
    "duplicate": {
      "type": "noul",
      "instructions": "Does the message report a duplicate charge?"
    }
  }
}
```

---

- 参考
  - https://docs.system-one.dev/en/docs/api
  - https://openrouter.ai/docs/api/api-reference/alphadecisions/submit-a-decisions-request
