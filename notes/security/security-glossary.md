---
title: Security Glossary
tags:
  - Glossary
---

# Security Glossary

## 系统与约束

| Term | 中文 | 判别 |
| --- | --- | --- |
| Security Context | 安全上下文 | 业务用途、部署、分析范围、保护目标和适用假设。 |
| Asset | 资产 | 有保护价值的对象；包括数据、身份、凭据、操作权限、算力和审计记录。 |
| Principal | 主体 | 发起操作或接受授权的可识别身份，如用户、服务、工作负载。 |
| Authority | 操作权限 | 主体实际能对目标做什么；包括直接授予和委托取得的权限。 |
| Trust Boundary | 信任边界 | 数据或控制权跨过后，适用的身份、权限或信任假设发生变化的位置。 |
| Security Boundary | 安全边界 | 在指定的策略和威胁模型下，由机制强制执行的访问或隔离约束。 |
| Trusted Computing Base (TCB) | 可信计算基 | 共同负责执行所述安全策略的硬件、固件和软件机制；见[安全模型](./security-model.md#tcb)。 |
| Security Property | 安全属性 | 想保持的性质，如保密性、完整性、可用性、真实性和隔离。 |
| Security Invariant | 安全不变量 | 在模型适用的状态及状态转换中必须一直成立的具体约束。 |
| Security Model | 安全模型 | 对主体、资产、权限、边界、约束和信任假设的明确描述。 |
| Adversary Model | 攻击者模型 | 指定分析考虑的对手、初始位置、权限、可控输入和资源上限。 |

## 威胁、风险与证据

| Term | 中文 | 判别 |
| --- | --- | --- |
| Threat Source | 威胁来源 | 可能造成损害的主体、故障或人为错误等来源；不限于攻击者。 |
| Threat | 威胁 | 可能损害资产或安全属性的事件或情况，不代表已经发生。 |
| Threat Model | 威胁模型 | 在给定系统表示和假设下，关于威胁来源、暴露面、场景及应对的记录。 |
| Attack Surface | 攻击面 | 不同权限主体可接触的系统界面，包括入口、出口和跨边界交互。 |
| Attack Surface Reduction (ASR) | 攻击面收缩 | 移除或限制不必要的入口、功能或访问范围，减少特定主体能够接触的能力；不等于建立隔离。 |
| Attack Vector | 攻击向量 | 某一具体场景中，威胁经由什么途径作用到系统。 |
| Attack Pattern | 攻击模式 | 可跨系统复用的攻击方式；不是某个系统是否受影响的结论。 |
| Attack Path | 攻击路径 | 在特定系统和前提下，从初始能力到目标的一系列可达状态。 |
| Weakness | 弱点 | 在某些条件下可造成漏洞的一类设计、实现或配置问题。 |
| Vulnerability | 漏洞 | 特定系统中的安全缺陷；不以是否有 CVE 编号为准。 |
| Threat Scenario | 威胁场景 | 把威胁来源、前提、资产、约束和可能损害放入同一具体系统。 |
| Risk | 风险 | 在具体环境和现有控制下，结合损害影响、发生可能性及不确定性作出的判断。 |
| Residual Risk | 剩余风险 | 考虑实际生效的控制之后仍然存在的风险。 |
| Control | 安全控制 | 降低风险、限制影响，或帮助检测、响应的技术或流程措施。 |
| Finding | 审计发现 | 具体的观察或异常，可支撑进一步验证；不自动等同于已确认漏洞。 |
| Evidence | 证据 | 能支持或反驳主张的可追溯记录，需标明范围、配置及版本。 |
| Verification | 验证 | 用证据判断系统是否满足规定的安全要求。 |
| Assurance | 安全保证 | 在明确假设和范围内，有多少理由相信安全主张成立。 |
| Assurance Case | 保证论证 | 把主张、假设、论证和证据组织成可审查的记录。 |
| Incident | 安全事件 | 已发生且对安全产生影响或构成迫切威胁的事件；与尚未发生的威胁场景区分。 |

- 方法：[安全模型](./security-model.md)、[威胁建模](./security-threat.md)
- 术语：[NIST CSRC Glossary](https://csrc.nist.gov/glossary)、[密码学](./crypto/crypto-glossary.md)、[认证与授权](../service/auth/auth-glossary.md)

## 缩写

| abbr.   | stand for                                     | cn                     |
| ------- | --------------------------------------------- | ---------------------- |
| AEAD    | Authenticated Encryption with Associated Data | 带关联数据的认证加密   |
| ASN.1   | Abstract Syntax Notation One                  | 抽象语法标记一         |
| DER     | Distinguished Encoding Rules                  |                        |
| HSM     | Hardware Security Modules                     | 硬件安全模块           |
| KMS     | Key Management Systems                        | 密钥管理系统           |
| PEM     | Privacy Enhanced Mail [rfc1421]               | 隐私增强邮件           |
| PKCS    | Public-Key Cryptography Standards             | 公钥密码标准           |
| PKCS#1  | RSA Cryptography Standard                     | RSA 密码标准           |
| PKCS#12 | Personal Information Exchange Syntax [rfc7292] | 个人信息交换语法       |
| PKCS#7  | Cryptographic Message Syntax                  | 密码消息语法           |
| RSA     | Rivest–Shamir–Adleman                           |                        |
| TPM     | Trusted Platform Modules                      | 受信任平台模块         |
| EdDSA   | Edwards-curve Digital Signature Algorithm [rfc8032] | 爱德华曲线数字签名算法 |
| Ed25519 | An EdDSA instance using Edwards25519 [rfc8032] |                        |
| ECDSA   | Elliptic Curve Digital Signature Algorithm    | 椭圆曲线数字签名算法   |
| X.509   |                                               |                        |
| SLSA    | Supply chain Levels for Software Artifacts    | 软件构件供应链级别     |
| CA      | Certificate Authority                         | 证书颁发机构           |
| OCSP    | Online Certificate Status Protocol            | 在线证书状态协议       |
| CRL     | Certificate Revocation List                   | 证书吊销列表           |
| PKI     | Public Key Infrastructure                     | 公钥基础设施           |
| GSS     | Generic Security Service                      | 通用安全服务           |
| FIPS    | Federal Information Processing Standards      | 联邦信息处理标准       |
| SNI     | Server Name Indication                        | 服务器名称指示         |
| TLS     | Transport Layer Security                      | 传输层安全             |
| SSL     | Secure Sockets Layer                          | 安全套接字层           |
| ECH     | Encrypted Client Hello                        | 加密客户端 Hello       |
| SSH     | Secure Shell                                  |                        |

[rfc1421]: https://www.rfc-editor.org/rfc/rfc1421
[rfc7292]: https://www.rfc-editor.org/rfc/rfc7292
[rfc8032]: https://www.rfc-editor.org/rfc/rfc8032

## 证书与密钥文件

| pem header              | stand for                   |
| ----------------------- | --------------------------- |
| CERTIFICATE             | Certificate                 |
| X509 CRL                | Certificate Revocation List |
| NEW CERTIFICATE REQUEST | Certificate Request         |
| RSA PRIVATE KEY         | PKCS#1 private key          |
| RSA PUBLIC KEY          | PKCS#1 public key           |
| PRIVATE KEY             | PKCS#8 private key          |

| file extension      | stand for                   | encoding  |
| ------------------- | --------------------------- | --------- |
| .csr                | Certificate Signing Request | PKCS10    |
| .pem                |                             | base64    |
| .key                | private key                 | PEM       |
| .pkcs12, .pfx, .p12 | PKCS#12                     |           |
| .der                |                             | ASN.1     |
| .cert, .cer, .crt   |                             | .pem,.der |
| .p7b                | PKCS#7, [rfc2315]            |           |
| .keystore           | Java KeyStore               | 取决于 store type，如 JKS、PKCS#12 |
| .crl                | certificate revocation list |           |

[rfc2315]: https://www.rfc-editor.org/rfc/rfc2315
