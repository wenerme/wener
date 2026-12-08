---
title: XMP
---

# XMP

- XMP（Extensible Metadata Platform）描述照片等资源的元数据。数据模型支持简单值、结构和数组，使用 RDF/XML 的子集序列化。照片像素仍由 JPEG、RAW 等文件格式承载。
- 属性由命名空间 URI 和局部名共同标识。`dc`、`xmp` 等 XML 前缀可以替换，绑定的 URI 决定字段含义。
- XMP 可以按宿主格式的规则嵌入文件，也可以单独存为 `.xmp` sidecar。照片工具通常用同目录下的文件名配对，命名和读取优先级由工具决定。

## 常用字段

| 字段         | XMP 类型 / RDF/XML   | 含义                                                                    |
| ------------ | -------------------- | ----------------------------------------------------------------------- |
| `dc:title`   | 语言备选 / `rdf:Alt` | 用 `xml:lang` 区分各语言标题，可用 `x-default` 提供默认标题。           |
| `dc:creator` | 有序数组 / `rdf:Seq` | 创作者名称，保留署名顺序。                                              |
| `dc:subject` | 无序数组 / `rdf:Bag` | 关键词，每个关键词占一个 `rdf:li`。                                     |
| `xmp:Rating` | 实数                 | `-1` 表示拒绝，`0` 表示未评分，评分范围为 `0` 到 `5`。缺省按 `0` 处理。 |

## 数据结构

下面是解析后按资源汇总的简化结构，不是 RDF/XML 的另一种交换格式。属性用命名空间 URI 和局部名标识，不依赖 `dc`、`xmp` 等前缀的拼写。

```ts
interface XmpMetadata {
  about?: string; // rdf:about
  properties: XmpProperty[];
}

interface XmpProperty {
  namespaceUri: string;
  localName: string;
  value: XmpValue;
}

type XmpValue =
  | string
  | number
  | boolean
  | { kind: 'Struct'; fields: XmpProperty[] }
  | { kind: 'Bag' | 'Seq' | 'Alt'; items: XmpArrayItem[] };

interface XmpArrayItem {
  value: XmpValue;
  lang?: string; // 如语言备选项的 xml:lang="x-default"
}
```

下例中的 `dc:title` 映射到 `Alt`，每项保留语言标签；`dc:creator` 的 `Seq` 有顺序，`dc:subject` 的 `Bag` 没有顺序语义。

## UTF-8 RDF/XML 示例

```xml
<?xml version="1.0" encoding="UTF-8"?>
<x:xmpmeta xmlns:x="adobe:ns:meta/">
  <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">
    <rdf:Description rdf:about=""
        xmlns:dc="http://purl.org/dc/elements/1.1/"
        xmlns:xmp="http://ns.adobe.com/xap/1.0/">
      <dc:title>
        <rdf:Alt>
          <rdf:li xml:lang="x-default">纸月港</rdf:li>
          <rdf:li xml:lang="en">Paper Moon Harbor</rdf:li>
        </rdf:Alt>
      </dc:title>
      <dc:creator>
        <rdf:Seq><rdf:li>雾灯七号</rdf:li></rdf:Seq>
      </dc:creator>
      <dc:subject>
        <rdf:Bag><rdf:li>纸月</rdf:li><rdf:li>浮岛</rdf:li></rdf:Bag>
      </dc:subject>
      <xmp:Rating>4</xmp:Rating>
    </rdf:Description>
  </rdf:RDF>
</x:xmpmeta>
```

## 照片库迁移

- Exif 常记录相机与拍摄参数。传统 IPTC IIM 和 IPTC Photo Metadata 的 XMP 字段都可承载图片描述、署名等内容。XMP 提供属性模型和序列化，同一语义可能在原生元数据和 XMP 中各有一份，迁移时要核对读取优先级与字段映射。
- digiKam 默认把 `paper.dng` 的 sidecar 命名为 `paper.dng.xmp`，启用兼容商业软件的命名选项后使用 `paper.xmp`。启用从 sidecar 读取时，digiKam 忽略内嵌元数据。 [digiKam 元数据设置](https://docs.digikam.org/en/setup_application/metadata_settings.html)
- darktable 初始版本使用 `paper.dng.xmp`，其他编辑版本使用 `paper_<number>.dng.xmp`。导入时也检查 `paper.xmp`，对这种文件只读。图片进库后，数据库记录优先于 sidecar，外部修改可能在同步时被覆盖。 [darktable sidecar](https://docs.darktable.org/usermanual/5.6/en/overview/sidecar-files/sidecar/) · [导入其他工具的 sidecar](https://docs.darktable.org/usermanual/5.6/en/overview/sidecar-files/sidecar-import/)
- 迁移时一起保留原文件和配套 sidecar，先用少量样本核对标题、署名、关键词与评分。文件名配对成功后仍需确认目标工具读取了哪些字段。备份照片库时同时保留数据库和配套文件。darktable 的显影历史和私有数据依赖其处理引擎，跨工具只能按目标工具支持的映射迁移。需要保留显影效果时，另存一份导出的成片。

```bash
exiftool -G1 -a -s -XMP:All paper.dng paper.dng.xmp
```

## 参考

- [Adobe XMP Specification Part 1](https://github.com/adobe/XMP-Toolkit-SDK/blob/main/docs/XMPSpecificationPart1.pdf) · [Part 3](https://github.com/adobe/XMP-Toolkit-SDK/blob/main/docs/XMPSpecificationPart3.pdf)
- [ExifTool XMP Tags](https://exiftool.org/TagNames/XMP.html)
- [Exif](../../service/media/exif.md) · [digiKam](../../software/digikam.md) · [darktable](../../software/darktable.md)
