<div align="center">
  <img src="assets/icon/icon.png" width="160" alt="CatsKit">
  <h1>CatsKit</h1>
  <p>🐱 猫猫车工具 — C.A.T.S. 游戏辅助工具</p>
</div>

<p align="center">
  <img alt="版本" src="https://img.shields.io/github/v/tag/InspiraFinder/CatsKit?style=flat-square">
  <img alt="stars" src="https://img.shields.io/github/stars/InspiraFinder/CatsKit?style=flat-square">
  <img alt="downloads" src="https://img.shields.io/github/downloads/InspiraFinder/CatsKit/total?style=flat-square">
  <img alt="License" src="https://img.shields.io/github/license/InspiraFinder/CatsKit?style=flat-square">
  <img alt="Icon License" src="https://img.shields.io/badge/%E5%9B%BE%E6%A0%87%E8%AE%B8%E5%8F%AF-CC%20BY--NC%204.0-lightgrey?style=flat-square">
  <img alt="Last Commit" src="https://img.shields.io/github/last-commit/InspiraFinder/CatsKit?style=flat-square">
</p>

<p align="center">
  <a href="https://github.com/InspiraFinder/CatsKit/releases/latest/download/app-arm64-v8a-release.apk"><img alt="Android 7.0+" src="https://img.shields.io/badge/Android-7.0%2B-3DDC84?style=flat-square&logo=android&logoColor=white"></a>
  <a href="https://github.com/InspiraFinder/CatsKit/releases/latest"><img alt="iOS 15.5+" src="https://img.shields.io/badge/iOS-15.5%2B-000000?style=flat-square&logo=apple&logoColor=white"></a>
  <a href="https://github.com/InspiraFinder/CatsKit/releases/latest"><img alt="Windows 10+" src="https://img.shields.io/badge/%E2%8A%9E%20Windows-10%2B-0078D6?style=flat-square"></a>
  <a href="https://github.com/InspiraFinder/CatsKit/releases/latest"><img alt="Linux glibc 2.35+" src="https://img.shields.io/badge/Linux-glibc%202.35%2B-FCC624?style=flat-square&logo=linux&logoColor=black"></a>
</p>

---

## 📖 简介

- Meow 🐱 — 基于 Flutter 的跨平台 C.A.T.S. 游戏辅助工具。

## ⬇ 下载

> 卡片里的链接都指向**最新 Release**；Android 可以直接点对应架构下载 APK，
> 其它平台在本页下载对应压缩包即可。

<table>
  <tr>
    <td align="center" width="25%">
      <h3>🤖 Android</h3>
      <a href="https://github.com/InspiraFinder/CatsKit/releases/latest/download/app-arm64-v8a-release.apk"><b>arm64-v8a</b></a> ·
      <a href="https://github.com/InspiraFinder/CatsKit/releases/latest/download/app-armeabi-v7a-release.apk">armeabi-v7a</a> ·
      <a href="https://github.com/InspiraFinder/CatsKit/releases/latest/download/app-x86_64-release.apk">x86_64</a><br>
      <sub>主流手机选 <b>arm64-v8a</b>；老设备选 armeabi-v7a</sub><br>
      <sub>Android 7.0 及以上（API 24）</sub>
    </td>
    <td align="center" width="25%">
      <h3>🍎 iOS</h3>
      <a href="https://github.com/InspiraFinder/CatsKit/releases/latest"><b>下载 IPA</b></a><br>
      <sub>未签名 IPA（<code>CatsKit-ios-*.ipa</code>）</sub><br>
      <sub>TrollStore / SideStore / 轻松签</sub><br>
      <sub>iOS 15.5 及以上 · 见下方安装指南</sub>
    </td>
    <td align="center" width="25%">
      <h3>🪟 Windows</h3>
      <a href="https://github.com/InspiraFinder/CatsKit/releases/latest"><b>下载 ZIP</b></a><br>
      <sub><code>CatsKit-windows-*.zip</code>，解压后运行 <code>catskit.exe</code></sub><br>
      <sub>OCR 识别需先装 Python 依赖</sub><br>
      <sub>Windows 10 / 11（64 位）</sub>
    </td>
    <td align="center" width="25%">
      <h3>🐧 Linux</h3>
      <a href="https://github.com/InspiraFinder/CatsKit/releases/latest"><b>下载 TAR.GZ</b></a><br>
      <sub><code>CatsKit-linux-x64-*.tar.gz</code>，解压后执行 <code>./catskit</code></sub><br>
      <sub>需 GTK3 与 Python（OCR）</sub><br>
      <sub>x86_64 · glibc 2.35 及以上</sub>
    </td>
  </tr>
</table>

## 📖 测试群

- QQ Group: 791499287

## � 自建下载加速节点（可选）

App 内的「检测更新 / 下载更新包」走**线路池 + 多连接分片 + 断点续传**：优先直连，
失败时自动换公益镜像（`gh-proxy.com`、`ghproxy.net` 等）。公益镜像经常整站挂掉或被限流，
所以线路表可以由仓库根目录的 [`routes.json`](routes.json) 远程更新（App 12 小时拉一次，
拉不到就用本地缓存/内置表），**改线路不用发版**。

想更稳可以自建一个 Cloudflare Worker 反代（免费额度每天 10 万次请求，个人下载足够）：

```js
// Cloudflare Worker：把 https://your-domain/<github 原始 URL> 转发到 GitHub
export default {
  async fetch(request) {
    const url = new URL(request.url);
    // 去掉最前面的 "/"，剩下就是原始地址（例如 https://github.com/...）
    const target = decodeURIComponent(url.pathname.slice(1)) + url.search;
    if (!/^https?:\/\//.test(target)) {
      return new Response('usage: https://your-domain/https://github.com/owner/repo/releases/download/...', { status: 400 });
    }
    const resp = await fetch(target, {
      method: request.method,
      headers: request.headers,
      redirect: 'follow',
    });
    // 透传关键头，Range/断点续传才能正常工作
    const headers = new Headers(resp.headers);
    headers.set('Access-Control-Allow-Origin', '*');
    return new Response(resp.body, { status: resp.status, headers });
  },
};
```

部署后把地址填进 App「设置 → 下载线路 → 自定义镜像」即可（前缀形式：`https://your-domain/`）。
设置页还能对每条线路**并发测速**并固定使用某条；下载过程中若某条线路变慢/超时，会自动断开重连或换线。

## �📦 未签名应用安装指南

> iOS 版为**未签名 IPA**（`CatsKit-ios-*.ipa`），无法直接安装到未越狱设备。以下为手机端安装方法，按 iOS 版本选择合适方案即可。

### 方法速查表

| 方法 | 是否需电脑 | 是否需 Apple ID | 有效期 | 支持 iOS | 难度 |
|------|--------|-------------|--------|---------|------|
| **TrollStore**（巨魔商店） | 否 | 否 | ⭐ 永久 | 14.0 - 16.6.1 / 17.0 | 中等 |
| **SideStore** | ⚠️ 首次需要 | ✅ 免费 | 7 天（可自动续签） | 14.0 - 18.4+ | 中等 |
| **轻松签 / 全能签** | 否 | ✅ 免费 | 7 天 | 13.0+ | 简单 |
| **Scarlet**（猩红商店） | 否 | 否 | 不稳定（企业证书） | 较广 | 非常简单 |
| **越狱 + AppSync** | 否 | 否 | ⭐ 永久 | 取决于越狱工具 | 较难 |

### 🎯 推荐方案（按 iOS 版本）

- **iOS 14.0 - 16.6.1 / 17.0** → **TrollStore**（永久安装，最佳体验）
- **iOS 16.7.x / 17.0.1+** → **SideStore** 或 **轻松签**
- **iOS 18.x** → **SideStore**（配合 VPN 自动续签）
- **已越狱** → **AppSync + Filza**（最自由）

### 方法说明

**TrollStore（巨魔商店）— 强烈推荐（若版本支持）**
- 利用 CoreTrust 漏洞永久安装未签名 IPA，无需 Apple ID、无需证书、无需越狱
- 安装 IPA：在「文件」App 中点击 IPA → 共享 → TrollStore，自动安装
- ⚠️ 仅支持 iOS 14.0-16.6.1 和 17.0；建议安装 OTADisabler 屏蔽系统更新，防止漏洞被修复

**SideStore — 适合长期使用**
- AltStore 分支，首次设置需电脑（AltServer + JitterbugPair），之后可完全手机端操作
- 通过 WireGuard VPN 自动续签（每 7 天），也可用快捷指令每天自动刷新
- ⚠️ 免费 Apple ID 同时活跃的签名应用数量有限

**轻松签 / 全能签 — 纯手机端**
- 无需电脑，在手机上登录 Apple ID 直接签名安装
- ⚠️ 需从在线安装链接下载描述文件并信任，有一定风险；到期（7 天）后需重新签名

**Scarlet（猩红商店）— 临时使用**
- 共享企业证书，Safari 直接安装，无需 Apple ID
- ⚠️ 企业证书极不稳定，可能被苹果随时吊销，掉签后所有应用同时失效，仅适合临时使用

**越狱 + AppSync — 最自由**
- 安装 AppSync Unified 后可全局绕过签名验证，用 Filza 直接安装 IPA
- ⚠️ 越狱有风险，可能导致设备不稳定或失去保修，银行/支付类 App 可能拒绝运行

### ⚠️ 注意事项 / 安全提示

- 免费 Apple ID 自签的 IPA **有效期 7 天**，到期后需重新签名；TrollStore 除外（永久）
- 首次打开提示「未受信任的开发者」时，到 **设置 → 通用 → VPN 与设备管理** 信任对应描述文件
- **仅从可信来源下载 IPA**，避免安装来路不明的应用
- **不要将 Apple ID 密码分享给任何第三方签名工具**
- Windows 版：解压 `CatsKit-windows-*.zip` 后运行 `catskit.exe`（OCR 识别需先安装 Python 及依赖）

## 💖 鸣谢

- 感谢 [SAK-20744/Navimoe](https://github.com/SAK-20744/Navimoe) 项目的数据参考与算法支持。
- 感谢 "威廉博士" 国际服限定部件的图片。
- 感谢 "防防猫"、"梦游尘世间"、"MAKI"、"Pantolone"、"jcbx5"、"纸鸽" 提供的国服数据。
- 感谢 "三体老鸽子", "木小七" 对本项目的贡献。
- 感谢各位反馈者对本项目的支持。

## 📖 开发及贡献

### 如果想贡献自己的想法和建议，不参与开发：
- 请加入测试群

### 如果想参与开发：
- 需要了解git的基本操作，知道如何提交代码，如何创建及合并分支
- 开发主分支：develop，禁止直接推送或合并到 main 分支
- 请加入测试群

## 📜 许可协议

本项目采用**代码与素材分开授权**的方式：

| 内容 | 许可协议 | 说明 |
|------|---------|------|
| 程序源代码（`lib/`、`android/`、`ios/`、`linux/`、`windows/` 等） | **GPL-3.0** | 见仓库根目录的 [`LICENSE`](LICENSE) |
| 图标素材（`assets/icon/`） | **CC BY-NC 4.0** | 见 [`assets/icon/LICENSE`](assets/icon/LICENSE) |
| 游戏内素材图片（`assets/images/`、`assets/images_cn/`、`assets/cats_icons/`、`assets/guide/`） | 版权归原权利方所有 | 见下方说明 |

### 图标素材（`assets/icon/`）

图标图片文件（`icon.png`、`icon_source.jpg`，以及由它们生成或衍生的各平台应用图标）采用
[**Creative Commons Attribution-NonCommercial 4.0 International**](https://creativecommons.org/licenses/by-nc/4.0/deed.zh-hans)
（署名—非商业性使用 4.0 国际，**CC BY-NC 4.0**）协议单独授权：

- ✅ 可自由共享、修改、二次创作
- ⚠️ 必须**署名**，建议写法：「CatsKit 图标 © InspiraFinder，采用 CC BY-NC 4.0 协议授权」，并附项目地址
- ❌ **禁止商用** —— 不得将本素材用于任何商业目的，本项目**不提供商业授权**
- ℹ️ 图标素材作为独立内容，不受 GPL-3.0 的传染性约束

> 完整条款见 [`assets/icon/LICENSE`](assets/icon/LICENSE)，或访问
> [CC BY-NC 4.0 法律文本](https://creativecommons.org/licenses/by-nc/4.0/legalcode.zh-hans)。

### 游戏内素材图片（版权归原权利方）

项目中的游戏内素材图片（如 `assets/images/`、`assets/images_cn/`、`assets/cats_icons/`、`assets/guide/` 下的图片）
来自游戏 **《C.A.T.S.: Crash Arena Turbo Stars》**，**不属于本项目授权范围**，版权归原权利方所有：

| 主体 | 角色 |
|------|------|
| **ZeptoLab** | 游戏开发 |
| **Nazara Technologies Limited** | 游戏发行与运营（2025 年起） |
| **北京星游无限科技有限公司** | 中国大陆地区代理（2024 年起） |

这些图片仅用于学习、交流与非商业性展示，本项目不对其主张任何权利；如有侵权请联系删除。