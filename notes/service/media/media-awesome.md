---
title: Media Awesome
tags:
  - Awesome
---

# Media Awesome

## 弹幕

- 参考
  - [bytedance/danmu.js](https://github.com/bytedance/danmu.js)
    - MIT, JavaScript
    - 为普通 DOM 元素（包括视频）渲染弹幕，支持顶部、底部、滚动和自定义 DOM 内容。
  - [w3c/danmaku](https://github.com/w3c/danmaku)
    - W3C 弹幕用例、API 提案与演示，用于了解浏览器弹幕接口的设计讨论，不能当作已发布的 Recommendation。
  - [weizhenye/Danmaku](https://github.com/weizhenye/Danmaku)
    - MIT, JavaScript
    - 浏览器弹幕渲染引擎，支持 DOM 和 Canvas；实时弹幕的传输需另行实现。
  - [jabbany/CommentCoreLibrary](https://github.com/jabbany/CommentCoreLibrary)
    - MIT, TypeScript
    - 给音视频叠加按时间显示的弹幕，提供调度和显示组件；播放器集成可参考上游的 ABPlayerHTML5。

## Player

- [mpv](./player/mpv.md)
- vlc
- 命令行音乐播放器
  - [cmus](./player/cmus.md)
    - cmus-remote
  - [termusic](https://github.com/tramhao/termusic)
- [MusicPlayerDaemon](./player/mpd.md)

## Metadata

- Audio/Music
  - [taglib/taglib](https://github.com/taglib/taglib)
    - https://taglib.org/
    - TagLib Audio Meta-Data Library
- Anime
  - https://anidb.net/
    - https://anidb.net/group/15631
- Movie & Shows
  - https://www.imdb.com/interfaces/
  - openmovie
  - TMDB https://www.themoviedb.org/documentation/api
- Subtitles
  - opensubtitle
  - https://www.media.io/
- Artwork
  - Discogs https://www.discogs.com/
  - Cover Art Archive https://coverartarchive.org/

## Music Server

- 参考
  - [kaangiray26/forte](https://github.com/kaangiray26/forte)
    - GPL-3.0, Vue
    - 自托管的音乐流媒体平台；网页客户端可连接自行部署的 Forte 服务端。
- [navidrome/navidrome](https://github.com/navidrome/navidrome)
  - GPLv3, Go
  - Modern Music Server and Streamer compatible with Subsonic/Airsonic
- [owntone/owntone-server](./server/owntone.md)
  - GPLv2, C+Vue
  - 🌟 推荐 - WebUI, 支持较多客户端
  - DAAP (iTunes), MPD (Music Player Daemon) and RSP (Roku) media server
  - forked-daapd
  - DAAP - Digital Audio Access Protocol
- [sentriz/gonic](https://github.com/sentriz/gonic)
  - GPLv3, Golang
- [epoupon/lms](https://github.com/epoupon/lms)
  - GPLv3, C++
- [blackcandy-org/black_candy](https://github.com/blackcandy-org/black_candy)
  - MIT, Ruby
- [koel/koel](https://github.com/koel/koel)
  - MIT, PHP+Laravel+Vue
  - [koel/docker](https://github.com/koel/docker)
  - [koel/player](https://github.com/koel/player)
    - Mobile
- [mopidy/mopidy](https://github.com/mopidy/mopidy)
  - Apache-2.0, Python
- [MusicPlayerDaemon/MPD](https://github.com/MusicPlayerDaemon/MPD)
  - GPLvv2, C++
- [nukeop/nuclear](https://github.com/nukeop/nuclear)
  - AGPLv3, TS
  - Streaming music player that finds free music for you
- [airsonic-advanced/airsonic-advanced](https://github.com/airsonic-advanced/airsonic-advanced)
  - GPL-3.0, Java
- [mpache/ampache](https://github.com/ampache/ampache)
  - PHP
- Icecast
  - Ogg Vorbis and MP3 streaming media server
- Gerbera
  - UPnP media server
- Subsonic
- Airsonic
- [ironsmile/euterpe](https://github.com/ironsmile/euterpe)
  - GPLv3, Go

## Media Server

- [jellyfin](./server/jellyfin.md)
  - GPLv2, C#
  - fork of Emby 3.5.2
  - 🌟 推荐 - 简单易用，开发活跃
- Plex
- Emby
  - $119/Lifetime
  - https://hub.docker.com/r/emby/embyserver
  - https://emby.media/premiere.html
- [midarrlabs/midarr-server](https://github.com/midarrlabs/midarr-server)
  - MIT, Elixir
  - 类似 Radarr, Sonarr
  - 使用现有的 Plex, Jellyfin, Emby
- ~~[Dusk-Labs/dim](https://github.com/Dusk-Labs/dim)~~
  - AGPLv3, Rust
- ~~[olaris/olaris-server](https://gitlab.com/olaris/olaris-server)~~
  - GPLv3, Go
- [advplyr/audiobookshelf](https://github.com/advplyr/audiobookshelf)
  - GPLv3, JS, Vue
- [Radarr/Radarr](https://github.com/Radarr/Radarr)
  - GPLv3, C#
  - fork of Sonarr
  - Movie organizer/manager for usenet and torrent users.
- [Sonarr/Sonarr](https://github.com/Sonarr/Sonarr)
  - GPLv3, C#
  - PVR for newsgroup and bittorrent users
- [Red5/red5-server](https://github.com/Red5/red5-server)
  - Apache-2.0, Java
- [ant-media/Ant-Media-Server](https://github.com/ant-media/Ant-Media-Server)
  - GPL-3.0, Java
    - Red5 fork
- [Wizarrrr/wizarr](https://github.com/Wizarrrr/wizarr)
  - user invitation and management system for Jellyfin, Plex, Emby
- [causefx/Organizr](https://github.com/causefx/Organizr)
- [streamaserver/streama](https://github.com/streamaserver/streama)
- [Kareadita/Kavita](https://github.com/Kareadita/Kavita)
  - 漫画

## Video Server

- [ossrs/srs](https://github.com/ossrs/srs)
  - MIT, C++
  - RTMP, WebRTC, SRT, GB28181, HLS, HTTP-FLV
- [illuspas/Node-Media-Server](https://github.com/illuspas/Node-Media-Server)
  - Apache-2.0, JavaScript, Node.js
  - 直播服务器；v4 支持 RTMP/RTMPS、HTTP/WS-FLV 推拉流及 FLV 录制。
  - v4 与 v2 不兼容，也不兼容旧的 cn_cdn 扩展 ID FLV 265；不要直接沿用旧版协议假设或配置。当前配置见 [示例](https://github.com/illuspas/Node-Media-Server/blob/main/bin/config.json)。
  - 上游另列商业版 v3 的 WebRTC、SRT、HLS 等功能，不应当作开源 v4 的功能。
- [bluenviron/mediamtx](https://github.com/bluenviron/mediamtx)

## Streaming

- Web/Client
  - [xqq/mpegts.js](https://github.com/xqq/mpegts.js)
    - Apache-2.0, JS, TS
    - HTML5 MPEG2-TS / FLV Stream Player
  - ~~[bilibili/flv.js](https://github.com/bilibili/flv.js)~~
    - Apache-2.0, JS
  - [mediaelement/mediaelement](https://github.com/mediaelement/mediaelement)
    - HTML5 audio, video
    - 支持 MP4, WebM, MP3
    - 支持 HLS, Dash, YouTube, Facebook, SoundCloud
    - http://www.mediaelementjs.com/

## Converter

- [ffmpegwasm/ffmpeg.wasm](https://github.com/ffmpegwasm/ffmpeg.wasm)
  - MIT, C, TS
  - https://ffmpegwasm.netlify.app/playground/
  - https://ffmpeg-web.netlify.app/
- [C4illin/ConvertX](https://github.com/C4illin/ConvertX)
  - AGPLv3, TS
  - based on libjxl, resvg, vips, libheif, xelatex, calibre, pandoc, GraphicsMagick, inkscape, assimp, ffmpeg
- https://vididoo.vercel.app/

## Library

- [livekit/livekit](https://github.com/livekit/livekit)
  - Golang

## Container

- [Matroska](https://www.matroska.org/)
  - mkv - viedo
  - mka - audio
  - mks - subtitle
  - mk3d - stereoscopic/3d video
  - webm 的基础

# Formats

[av1]: ./format/av1.md
[jpeg-xl]: ./format/jpeg-xl.md
[avif]: ./format/avif.md
[nfo]: ./format/nfo.md

## Audio

:::tip 音乐最佳选择 AAC

- 支持广泛
- 码率支持好
- 音质优先

:::

:::tip 一般最佳选择 Opus

- 面向 low bit rate, low latency, speech 设计
- 低码率人声 优于 speedx - 适用于 VoIP, WebRTC
- Web 支持程度高, 压缩率高, 同等码率音质优于 mp3, 没有 License 问题
- 支持范围非常广

:::

| format | ext                                                    | mime                                                                                            | stand for                                                     | since      |
| ------ | ------------------------------------------------------ | ----------------------------------------------------------------------------------------------- | ------------------------------------------------------------- | ---------- |
| amr    | .amr, .3ga                                             | audio/amr, audio/3gpp, audio/3gpp2                                                              | Adaptive Multi-Rate, AMR-NB, GSM-AMR                          | 1999-06-23 |
| mp3    | .mp3, .mpga, .bit                                      | audio/mpeg, audio/MPA, audio/mpa-robust                                                         | MPEG-1 Audio Layer III, MPEG-2 Audio Layer III                | 1991-12-06 |
| ac3    | .ac3                                                   | audio/ac3,audio/eac3                                                                            | Dolby AC-3, Audio Codec 3, Advanced Codec 3, Acoustic Coder 3 |
| aac    | .3gp, .aac, .adif, .adts, .m4a, .m4b, .m4p, .m4r, .mp4 | audio/aac, audio/aacp, audio/3gpp, audio/3gpp2, audio/mp4, audio/mp4a-latm, audio/mpeg4-generic | Advanced Audio Coding                                         | 1997-12    |
| opus   | .opus                                                  | audio/ogg, audio/opus                                                                           | Opus Audio Codec                                              | 2012-09-11 |
| wav    |                                                        | audio/wav                                                                                       | Waveform Audio File Format                                    |
| pcm    |                                                        | audio/pcm                                                                                       | Pulse Code Modulation                                         |

- amr - Adaptive Multi-Rate
  - 专为语音编码设计的压缩格式
  - 用于移动电话和语音
    - 能够根据网络条件和通话质量自适应地调整编码速率
    - 保持相对较低的数据传输速率的同时，最大限度地提高语音质量。
  - AMR-NB（Narrowband）
  - AMR-WB（Wideband）
  - 3GPP标准化
- mp3
- ac3
- aac
- opus
  - since 2012
  - 非常适合人声
  - 目前主流平台都支持
  - [Rillke/opusenc.js](https://github.com/Rillke/opusenc.js)
- Ogg Vorbis
  - zero licensing costs
- .dff
  - Direct Stream Digital - DSD
  - by Sony and Philips for Super Audio CD - SACD
  - DST - Direct Stream Transfer 压缩
  - wikipedia [Direct Stream Digital](https://en.wikipedia.org/wiki/Direct_Stream_Digital)
- 音乐大多 44.1
- 48 <-> 44.1 无法很好 resample
- https://support.spotify.com/us/article/audio-quality/
  - AAC 128kbit/s
  - AAC 256kbit/s
- [Audio file formats for Spotify](https://artists.spotify.com/help/article/audio-file-formats)
  - FLAC/WAV
  - Ogg/Vorbis (96, 160, 320 kbps)
  - AAC (128, 256 kbps)
  - HE-AACv2 (24kbps)
- [Youtube Music Audio Quality](https://support.google.com/youtubemusic/answer/9076559)
  - 48kbps AAC
  - 128kbps AAC
  - 256kbps AAC
- https://superuser.com/questions/1049075
- Low-Bitrate
  - [TSAC](https://bellard.org/tsac/)
    - Very Low Bitrate Audio Compression
  - [google/lyra](https://github.com/google/lyra)
    - Apache-2.0, C++
    - Very Low-Bitrate Codec for Speech
  - [MLow: Meta’s low bitrate audio codec](https://engineering.fb.com/2024/06/13/web/mlow-metas-low-bitrate-audio-codec/)

## Image

:::tip

- 考虑兼容选择 WebP
  - Chrome 23+, Firefox 65+, Safari 14+
- 考虑多环境和历史选择 PNG, JPEG
- 考虑未来和成本选择 AVIF
  - Chrome 85+, Firefox 93+, Safari 16.1+, 2022+
  - https://caniuse.com/avif
- 已有 JPEG 的可以考虑 JPEG XL
  - 无损转换JPEG - 对 JPEG 二次压缩体积能减少约20%

:::

| Initial    | format       | name                              | author                      | notes                                                        |
| ---------- | ------------ | --------------------------------- | --------------------------- | ------------------------------------------------------------ |
| 2022-03-13 | .jxl         | JPEG XL                           | JPEG Committee              | 可无损重编码JPEG, HDR, 动画, 有损,无损                       |
| 2019-02-19 | .avif        | AV1 Image File Format             | AOMedia                     | AV1编码，支持 HDR（10bit/12bit）                             |
| 2015-06-29 | .heic, .heif | High Efficiency Image File Format | MPEG                        | HEVC/H.265 编码，支持无损/有损，支持 HDR（10bit/12bit）      |
| 2010-09-30 | .webp        | WebP                              | Google                      | 无损/有损，压缩比优于 png，支持动画                          |
| 1996-10-01 | .png         | Portable Network Graphics         | PNG Development Group / W3C | RFC 2083, 无损压缩, deflate, 支持透明                        |
| 1992-09-18 | .jpeg, .jpg  | JPEG                              | JPEG Committee              | DCT 有损压缩                                                 |
| 1987-06-15 | .gif         | GIF                               | CompuServe                  | 支持动画, 8bit，256 色，LZW 压缩                             |
| 1986-09-12 | .tiff, .tif  | Tagged Image File Format          | Aldus -> Adobe              | 无损/有损, LZW, ZIP, 图层、通道、路径，类似 PSD，无 Web 支持 |
| 1985-11-20 | .bmp         | Bitmap                            | Microsoft                   | 无损，未压缩, RLE，Windows 位图格式                          |

- 矢量
  - .svg, .pdf, .eps, .ai
  - emf
    - Windows Enhanced Metafile
- 相机原始数据格式:
  - 相机传感器记录的最原始、未经处理的数据
  - .CR2, .CR3 (Canon), .NEF (Nikon), .ARW (Sony)
    - 各大相机厂商自己的私有RAW格式
  - .dng - (Digital Negative)
    - by Adobe
    - 标准化 RAW 格式
- 软件专用/工程文件格式
  - .psd - Photoshop Document
  - .xcf - GIMP
- 专用格式
  - .icns - macOS 图标文件
  - .ico - Windows 图标文件
  - .icb, .tga - Targa 图像文件
    - 游戏开发、三维动画

---

- [GoogleChromeLabs/squoosh](https://github.com/GoogleChromeLabs/squoosh)
  - https://squoosh.app
  - 对比不同算法
- https://storage.googleapis.com/demos.webmproject.org/webp/cmp/2021_08_10/index.html
- https://storage.googleapis.com/demos.webmproject.org/webp/cmp/2021_06_08/plots.html
  - bpp - bits per pixel
- https://web.dev/fast/#optimize-your-images
- Tools
  - [libvips/libvips](https://github.com/libvips/libvips)
    - fast image processing library
    - [libvips/nip2](https://github.com/libvips/nip2)
      - spreadsheet-like GUI for libvips
  - [lovell/sharp](https://github.com/lovell/sharp)
    - Node.js image processing
    - 底层基于 vips
  - online [butteraugli](http://libwebpjs.hohenlimburg.org/butteraugli/)
- Service
  - [thumbor/thumbor](https://github.com/thumbor/thumbor)
    - MIT, Python
    - photo thumbnail service
  - [imgproxy](./server/imgproxy.md)
    - MIT, Go
    - JPEG, PNG, WebP, AVIF, GIF, SVG, ICO, HEIC, BMP, TIFF, and animated GIF and WebP
  - [cshum/imagor](https://github.com/cshum/imagor)
    - Apache-2.0, Go, libvips
    - 图片处理服务和 Go 库，采用 Thumbor URL 语法；支持可扩展存储和签名 URL。
    - jpeg, png, gif, webp, tiff, avif, jp2, pdf
    - [配置与安全文档](https://docs.imagor.net/)
  - [cactus/go-camo](https://github.com/cactus/go-camo)
    - MIT, Go
  - [joe-bell/plaiceholder](https://github.com/joe-bell/plaiceholder)
    - 生成 blur dataURL
    - [strapi-plugin-placeholder](https://market.strapi.io/plugins/strapi-plugin-placeholder)
  - [thoas/picfit](https://github.com/thoas/picfit)
    resizing server
    - 开发停滞
  - [cshum/imagorvideo](https://github.com/cshum/imagorvideo)
    - Apache-2.0, Go
    - video thumbnail
- optimizer
  - Optimizilla
  - TinyPNG
  - TinyJPG
  - Squoosh
  - jpegtran
  - pngquant
  - [imagemin](https://github.com/imagemin/imagemin)
  - [jamsinclair/jSquash](https://github.com/jamsinclair/jSquash)
    - WebAssembly image codecs
    - 从 Squoosh 提取
- eval
  - [cloudinary/ssimulacra2](https://github.com/cloudinary/ssimulacra2)
    - BSD-3, C++
    - SSIMULACRA 2 - Structural SIMilarity Unveiling Local And Compression Related Artifacts
  - [google/butteraugli](https://github.com/google/butteraugli)
    - Apache-2.0, C++
    - HVS-aware image differences
- image difference metrics - RD - rate distortion
  - butteraugli
    - good detail retention and best color
    - slower than PSNR
    - 8b image
  - SSIM
    - better detail retention, worse color handling
    - 支持 8b, 10b, 16b
  - PSNR
  - PSNRHVS-M
  - MAE
  - FUZZ
  - NCC
  - SSIMULACRA
- [AVIF]
  - AV1 的图片格式
- WebP is superior below quality 70
- JPEG is often better than WebP at quality 90 and above
- psycho-visual quality - 心理视觉质量
- YUV/RGB 4:4:4/4:2:2 - [Chroma subsampling](https://en.wikipedia.org/wiki/Chroma_subsampling)
  - nearly always 4:4:4 originally
  - 4:4:4/4:2:2, RGB and lossless isn't supported by main profile HW decoders
  - no image editor works in 4:2:0
  - JPEG compression, 4:2:0 can be useful
  - modern codecs 4:2:0 is not really useful anymore from the compression point of view
  - https://twitter.com/kornelski/status/1328786564416200709
  - https://netflixtechblog.com/avif-for-next-generation-image-coding-b1d75675fe4
- compression ratio = uncompressed size / compressed size
- [Lossless Image Compression in O(n) Time](https://phoboslab.org/log/2021/11/qoi-fast-lossless-image-compression)
  - [HN](https://news.ycombinator.com/item?id=29328750)
- 参考
  - https://www.lossless-benchmarks.com/
  - https://github.com/WangXuan95/Image-Compression-Benchmark

```bash
# squoosh 可通过命令行使用
npx @squoosh/cli --wp2 '{"effort":5,"quality":100,"alpha_quality":95,"pass":1,"sns":50,"uv_mode":3,"csp_type":0,"error_diffusion":0,"use_random_matrix":false}'
```

---

**Metrics**

- [How to compare images fairly](https://kornel.ski/en/faircomparison)
- https://ece.uwaterloo.ca/~z70wang/research/ssim/
- https://cloudinary.com/labs/cid22/plots
- https://cloudinary.com/blog/jpeg-xl-and-the-pareto-front
- https://almanac.httparchive.org/en/2024/media#format-adoption
  - 2022 -> 2024
    - format: jpeg -20%, webp+34%, svg+36%, avif+386%
  - bpp: webp 1.1, avif 1.2, jpeg 2.0, png 3.9
- https://almanac.httparchive.org/en/2024/media#bits-per-pixel-by-format

```bash
# 使用 ImageMagick 比较图片
#  SSIM (结构相似性指数)  越高越好 (0-1)
magick compare -metric SSIM original.png compressed.jpg diff.png
# 计算 PSNR (峰值信噪比) 越高越好
magick compare -metric PSNR original.png compressed.jpg diff.png

# 心理视觉
# 越低越好, 0-1.0+
butteraugli original.png compressed.jpg

# https://github.com/cloudinary/ssimulacra2
# -inf..100
ssimulacra2 original.png compressed.jpg
```

## JPEG

:::tip

- JPEG 依然很有活力
- JPEG 规范没有再更新，但 Encoder/Decoder 还在进化，支持更要的压缩率

:::

- https://jpeg.org/
- impl/encoder/decoder/实现/编码/解码
  - [mozilla/mozjpeg](https://github.com/mozilla/mozjpeg)
    - patch for libjpeg-turbo
  - [google/jpegli](https://github.com/google/jpegli)
    - BSD-3, C++
    - 参考
      - [gen2brain/jpegli](https://github.com/gen2brain/jpegli)
        - BSD-3, Go
        - wasm, wazero rt
        - Go encoder/decoder for JPEG based on jpegli
      - https://optimize.photos/
  - [google/brunsli](https://github.com/google/brunsli)
    - 用于 Google Photos 节省空间
    - 无损 JPEG 重压 - 被包含到 JPEG-XL
    - lossless JPEG recompression
    - https://brunsli.dev
      - 实测 16 MB -> 14 MB
  - [google/guetzli](https://github.com/google/guetzli)
    - JPEG encoder with denser packing
    - perceptual JPEG encoder
    - https://en.wikipedia.org/wiki/Guetzli
  - [google/knusperli](https://github.com/google/knusperli)
    - Apache-2.0, C++
    - deblocking JPEG decoder
  - [libjpeg-turbo/libjpeg-turbo](https://github.com/libjpeg-turbo/libjpeg-turbo)
    - BSD-3, C
    - SIMD 加速
- ~~[google/pik](https://github.com/google/pik)~~
  - MIT, C++
  - JPEG variant
- [danielgtaylor/jpeg-archive](https://github.com/danielgtaylor/jpeg-archive)
  - archiving JPEGs for long term storage
- https://cloudinary.com/blog/time_for_next_gen_codecs_to_dethrone_jpeg
- [dropbox/lepton](https://github.com/dropbox/lepton)

## JPEG-XL

- [libjxl/libjxl](https://github.com/libjxl/libjxl)
  - BSD-3, C++

## EBook

:::tip

- 书籍推荐 epub

:::

- cb? - Comic Book Archive file - 漫画
  - r - RAR
  - z - ZIP
  - 7 - 7z
  - t - tar
  - a - ACE
- .chm - Compiled HTML
- .djvu
  - scanned documents
- Kindle - .azw; .azw3 or .kf8; .kfx
- Mobipocket - .prc, .mobi

---

- [Retirement of Amazon MOBI eBook file format](https://www.microsoftpressstore.com/promotions/142421)
  - [HN](https://news.ycombinator.com/item?id=32421350)
- [janeczku/calibre-web](https://github.com/janeczku/calibre-web)
- [Comparison of e-book formats](https://en.wikipedia.org/wiki/Comparison_of_e-book_formats)

## Playlist

- [m3u8]

[m3u8]: ./format/m3u8.md

## Metadata

- [nfo]

# Misc

## Tools

- [nanozuki/dantalian](https://github.com/nanozuki/dantalian)
- [nilaoda/N_m3u8DL-CLI](https://github.com/nilaoda/N_m3u8DL-CLI)
- [yuanqing/vdx](https://github.com/yuanqing/vdx)
- [MiSTer-devel/Presets_MiSTer](https://github.com/MiSTer-devel/Presets_MiSTer)
- [exiftool](https://exiftool.org/exiftool_pod.html)
  - 不能 write mkv
- mkvtoolnix
  - https://mkvtoolnix.download/doc/mkvpropedit.html
- mediainfo

```bash
exiftool -ext mp4 -Title= /path/to/files/

# mkvtoolnix
mkvpropedit -l # 属性列表

mkvinfo input.mkv
mkvpropedit input.mkv --tags all:                   # 移除所有 tag
mkvpropedit input.mkv -d title                      # 删除 title
mkvpropedit input.mkv --edit track:v1 --delete name # 删除 track:v1 的名字

for i in *.mkv; do mkvpropedit $i -d title; done
for i in *.mkv; do mkvpropedit $i --edit track:v1 --delete name; done
```

## Protocol

- DLNA
- UPnP
- HLS
- Streaming MP3

## Online

- https://bigjpg.com/
  - 图片放大
- https://jpghd.com/
  - 黑白照片上色
- https://remover.zmo.ai/
  - 去水印

## ML

- [AaronFeng753/Waifu2x-Extension-GUI](https://github.com/AaronFeng753/Waifu2x-Extension-GUI)
  - 图片放大

## Awesome

- [CoderLine/alphaTab](https://github.com/CoderLine/alphaTab)
  - MPL-2.0, TS
  - cross platform music notation and guitar tablature rendering
