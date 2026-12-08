---
title: vCard
---

# vCard

- `.vcf` · `text/vcard` · [RFC 6350](https://www.rfc-editor.org/rfc/rfc6350)（vCard 4.0）
- 交换个人或组织的联系人数据，一个文件可以连续包含多张名片。

| field     | for                                                          |
| --------- | ------------------------------------------------------------ |
| `VERSION` | 格式版本。4.0 的 `VERSION:4.0` 必须紧跟 `BEGIN:VCARD`。      |
| `FN`      | 显示名，必填。                                               |
| `N`       | 结构化姓名：姓、名、附加名、前缀、后缀，以分号分隔。         |
| `TEL`     | 电话。4.0 推荐声明 `VALUE=uri` 并使用 `tel:` URI。           |
| `EMAIL`   | 邮箱地址，可用 `TYPE=work` 或 `TYPE=home` 分类。             |
| `ADR`     | 邮政地址：邮政信箱、附加地址、街道、城市、州省、邮编、国家。 |
| `ORG`     | 组织和下级单位，以分号分隔。                                 |
| `UID`     | 联系人的稳定标识，便于同步时匹配记录。                       |

## 数据结构

这是解析后的简化结构，仅用于说明数据模型，不能替代交换格式或完整规范。

```ts
type VCardProperty<T> = {
  value: T;
  params?: {
    type?: string[]; // TYPE，例如 work、home
    pref?: number; // PREF，1–100，数值越小优先级越高
    [name: string]: string | string[] | number | undefined;
  };
};

type VCardName = {
  family: string[];
  given: string[];
  additional: string[];
  prefixes: string[];
  suffixes: string[];
};

type VCardAddress = {
  poBox: string[];
  extended: string[];
  street: string[];
  locality: string[];
  region: string[];
  postalCode: string[];
  country: string[];
};

type VCardTelephone =
  | { kind: 'uri'; value: string } // 例如 tel:+1-202-555-0100
  | { kind: 'text'; value: string };

interface VCard {
  version: '4.0';
  fn: [VCardProperty<string>, ...VCardProperty<string>[]];
  n?: VCardProperty<VCardName>;
  tel?: VCardProperty<VCardTelephone>[];
  email?: VCardProperty<string>[];
  adr?: VCardProperty<VCardAddress>[];
  org?: VCardProperty<[name: string, ...units: string[]]>[];
  uid?: VCardProperty<string>;
}

type VCardFile = [VCard, ...VCard[]];
```

## 示例

```text
BEGIN:VCARD
VERSION:4.0
FN:Alice Example
N:Example;Alice;;;
EMAIL;TYPE=work:alice@example.com
TEL;TYPE=cell;VALUE=uri:tel:+1-202-555-0100
END:VCARD
```

## 内容行与版本

- 内容行形如 `NAME;PARAM=VALUE:内容`，以 CRLF 结束。`N`、`ADR` 的空分量保留分号占位；文本值内的分号等分隔符需转义。
- vCard 4.0 使用 UTF-8。内容行应折到最多 75 字节（不含换行）；续行用空格或制表符开头，不可拆开多字节字符。
- 先按 `VERSION` 选择解析规则；[vCard 3.0](https://www.rfc-editor.org/rfc/rfc2426) 与 4.0 的属性值和参数表示有差异。[CardDAV](https://www.rfc-editor.org/rfc/rfc6352) 是访问和同步联系人数据的协议。
