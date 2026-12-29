---
title: IO
---

# JavaScript IO

```ts
interface Blob {
  readonly size: number;
  readonly type: string;
  arrayBuffer(): Promise<ArrayBuffer>;
  slice(start?: number, end?: number, contentType?: string): Blob;
  stream(): ReadableStream<Uint8Array>;
  text(): Promise<string>;
}

interface File extends Blob {
  readonly lastModified: number;
  readonly name: string;
  readonly webkitRelativePath: string;
}
```

- File, Blob, FileReader, ArrayBuffer, URL.createObjectURL
  - Chrome 76+, NodeJS 16+
- BigInt - Chrome 67, Firefox 68, Safari 14
- Buffer - NodeJS - 为 Uint8Array
- SharedArrayBuffer
  - 用于共享内存，但不是 transferable
  - WebAssembly.Memory
  - WebGLRenderingContext.bufferData()
  - WebGLRenderingContext.bufferSubData()
  - WebGL2RenderingContext.getBufferSubData()
- Blob - 不可变
  - 类似文件 - 可用于处理
  - 可转为 ReadableStream
  - File 基于 Blob
  - arrayBuffer() -> ArrayBuffer
  - stream() -> ReadableStream
  - text() -> string
  - `URL.createObjectURL(blob)`
  - FileReader 可读取 Blob
  - `new Response(blob)` - 可用于构造 Response

**操作处理相关**

- Atomics
  - 原子化操作 SharedArrayBuffer, ArrayBuffer
- ArrayBufferView - `ArrayBuffer.isView` - 常见的接口
  - buffer
  - byteLength
  - byteOffset
- DataView
  - 提供操作 `{get,set}{BigInt,BigUint,Float,Int,Uint}{32,64,8}`
  - 支持 endian 设置
- TypedArray
  - Uint8Array
  - Uint8ClampedArray
  - Uint16Array
  - Uint32Array
  - Int8Array
  - Int16Array
  - Int32Array
  - BigUint64Array
  - BigInt64Array
  - Float32Array
  - Float64Array
  - 参考
    - [sindresorhus/uint8array-extras](https://github.com/sindresorhus/uint8array-extras)
      - MIT, JavaScript
      - 为 `Uint8Array` 提供转换和比较等工具；Node.js 的 `Buffer` 是其子类，也可直接传入。
- [TransferableObject](https://developer.mozilla.org/en-US/docs/Glossary/Transferable_objects)
  - 可在 Worker 之间传递 - 内存共享
  - ArrayBuffer
  - MessagePort
  - ReadableStream
  - WritableStream
  - TransformStream
  - AudioData
  - ImageBitmap
  - VideoFrame
  - OffscreenCanvas
  - RTCDataChannel
- TextDecoder, TextEncoder, TextDecoderStream, TextEncoderStream
  - UTF8 编码解码
  - Encoder 只支持 UTF-8
  - 解码支持 UTF-8, ISO-8859-2, KOI8-R, GBK
  - `new TextDecoder('windows-1251')`

---

- 参考
  - https://w3c.github.io/FileAPI/
  - https://encoding.spec.whatwg.org/
  - [sindresorhus/merge-streams](https://github.com/sindresorhus/merge-streams)
    - MIT, JavaScript, Node.js
    - 将多个 Node.js Readable 流合并成一个供下游消费的流。
  - [sindresorhus/file-type](https://github.com/sindresorhus/file-type)
    - Detect the file type of a Buffer/Uint8Array/ArrayBuffer
  - [bevry/istextorbinary](https://github.com/bevry/istextorbinary)
    - 根据文件扩展名或缓冲区样本判断文本与二进制；扩展名不明确时再检查内容，不是编码探测器。

## Stream

> **Notes** 使用场景
>
> - 大文件
> - 数据流
> - 异步数据

- Streams/WebStream - `node:stream/web`
  - ReadableStream
    - interface
    - getReader().read()
    - pipeTo(), pipeThrough()
  - WritableStream
  - TransformStream
- Readable/Writable - `node:stream`
  - Readable
    - class
    - event-driven
    - 'data', 'readable', 'end', 'error', 'close'
  - Writable
  - Duplex
  - Transform
- 参考
  - npm:[readable-stream](https://npmjs.com/package/readable-stream)
    - Node.js core streams for userland
    - [nodejs/readable-stream](https://github.com/nodejs/readable-stream)
  - https://streams.spec.whatwg.org/
  - https://nodejs.org/api/webstreams.html
  - https://nodejs.org/api/stream.html
  - [lovell/sharp#179](https://github.com/lovell/sharp/issues/179)

## Stream to ReadableStream

- Readable.toWeb

## ReadableStream to Buffer

```ts
async function readStreamToBuffer(rs) {
  const reader = rs.getReader();
  const chunks = [];
  while (true) {
    const { done, value } = await reader.read();
    if (done) break;
    chunks.push(value);
  }
  return Buffer.concat(chunks);
}
```

## ReadableStream to String

```ts
async function readStreamToString(rs) {
  const reader = rs.getReader();
  const decoder = new TextDecoder();
  const chunks = [];
  while (true) {
    const { done, value } = await reader.read();
    if (done) break;
    chunks.push(decoder.decode(value));
  }
  return chunks.join('');
}
```

## Buffer to ReadableStream

```ts
function bufferToStream(buffer) {
  return new ReadableStream({
    start(controller) {
      controller.enqueue(buffer);
      controller.close();
    },
  });
}
```

## multipart/form-data 序列化为字符串

```ts
function formDataToString(formData) {
  const r = new Request('http://127.0.0.1', { method: 'POST', body: formData });
  return readStreamToString(r.body);
}

const data = new FormData();
data.append('a', '1');
data.append('file', new Blob([new Uint8Array([97, 98, 99, 100])], { type: 'application/octet-stream' }), 'c.bin');
console.log(await formDataToString(data));

// FormData 作为 Response
const fd = await new Response(data).formData();
console.log(Object.fromEntries(fd.entries()));
```

## data url to Blob

```ts
const blob = await fetch(
  'data:image/gif;base64,R0lGODlhEAAQAPIAAP///wAAAMLCwkJCQgAAAGJiYoKCgpKSkiH+GkNyZWF0ZWQgd2l0aCBhamF4bG9hZC5pbmZvACH5BAAKAAAAIf8LTkVUU0NBUEUyLjADAQAAACwAAAAAEAAQAAADMwi63P4wyklrE2MIOggZnAdOmGYJRbExwroUmcG2LmDEwnHQLVsYOd2mBzkYDAdKa+dIAAAh+QQACgABACwAAAAAEAAQAAADNAi63P5OjCEgG4QMu7DmikRxQlFUYDEZIGBMRVsaqHwctXXf7WEYB4Ag1xjihkMZsiUkKhIAIfkEAAoAAgAsAAAAABAAEAAAAzYIujIjK8pByJDMlFYvBoVjHA70GU7xSUJhmKtwHPAKzLO9HMaoKwJZ7Rf8AYPDDzKpZBqfvwQAIfkEAAoAAwAsAAAAABAAEAAAAzMIumIlK8oyhpHsnFZfhYumCYUhDAQxRIdhHBGqRoKw0R8DYlJd8z0fMDgsGo/IpHI5TAAAIfkEAAoABAAsAAAAABAAEAAAAzIIunInK0rnZBTwGPNMgQwmdsNgXGJUlIWEuR5oWUIpz8pAEAMe6TwfwyYsGo/IpFKSAAAh+QQACgAFACwAAAAAEAAQAAADMwi6IMKQORfjdOe82p4wGccc4CEuQradylesojEMBgsUc2G7sDX3lQGBMLAJibufbSlKAAAh+QQACgAGACwAAAAAEAAQAAADMgi63P7wCRHZnFVdmgHu2nFwlWCI3WGc3TSWhUFGxTAUkGCbtgENBMJAEJsxgMLWzpEAACH5BAAKAAcALAAAAAAQABAAAAMyCLrc/jDKSatlQtScKdceCAjDII7HcQ4EMTCpyrCuUBjCYRgHVtqlAiB1YhiCnlsRkAAAOwAAAAAAAAAAAA==',
).then((r) => r.blob());

const url = URL.createObjectURL(blob);
window.open(url);
```

## application/x-www-form-urlencoded

```ts
const p = new URLSearchParams({ b: 2, a: 1 });
p.sort();
p.toString();
```

## NodeJS

- NodeJS 没有 mmap
- fs.readFile 会将整个文件加载到内存
- fs.open 能打开 URL

**Stream**

- fs.ReadStream extends stream.Readable implements NodeJS.ReadableStream

# FAQ

## TextEncoder byteOffset

- NodeJS 忽略 byteOffset

```js
var buf = new Uint8Array(new TextEncoder().encode('wrong hello').buffer, 6);
console.assert(new TextDecoder().decode(buf) === 'hello', 'should be hello');
```

- https://github.com/anonyco/FastestSmallestTextEncoderDecoder/issues/17

## BufferSource vs ArrayBuffer

> Helper types for ArrayBufferView and related Typed Arrays.

```ts
/**
 * Allowed ArrayBuffer types for the buffer of an ArrayBufferView and related Typed Arrays.
 */
interface ArrayBufferTypes {
  ArrayBuffer: ArrayBuffer;
}
type ArrayBufferLike = ArrayBufferTypes[keyof ArrayBufferTypes];

type BufferSource = ArrayBufferView | ArrayBuffer;

type BinaryData = ArrayBuffer | ArrayBufferView;

type AllowSharedBufferSource = ArrayBuffer | ArrayBufferView;
```
