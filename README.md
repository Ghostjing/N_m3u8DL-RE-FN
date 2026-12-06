# m3u8 下载器 for 飞牛 fnOS

飞牛 fnOS 的流媒体下载工具。把手机或电脑上获取的 `.m3u8`、`.mpd` 等流媒体链接粘贴到下载器，由 NAS 在后台下载。新任务默认封装为 MP4。

本仓库 fork 自 [Youngxj/N_m3u8DL-RE-FN](https://github.com/Youngxj/N_m3u8DL-RE-FN)。原项目完成了飞牛应用打包、Web 管理界面、实时任务进度和可视化参数配置，下载由 [nilaoda/N_m3u8DL-RE](https://github.com/nilaoda/N_m3u8DL-RE) 引擎负责。

## 本分支的改动

- **手机操作**。把链接、保存位置、输出格式和下载按钮放到同一个表单。飞牛 App 支持浏览 NAS 目录。任务完成后，可从任务卡片或「已下载文件」页面打开成品和所在目录。
- **常用目录**。记住上次成功提交任务时使用的输出目录。开始下载前检查目标目录是否可用、应用是否有写权限。
- **默认 MP4**。可改选 MKV 或不混流。MP4 封装依赖 NAS 上的 FFmpeg 和源音视频格式。
- **换链接重试**。链接过期时，可以用新链接重试，继续使用原来的文件名、输出目录和格式。
- **文件操作**。下载和删除限于应用记录的成品。任务提交走 POST，流媒体链接和自定义请求头通过请求正文传递。

<img src="preview-mobile.png" width="390" alt="手机版的新建任务和已下载文件界面">

## 安装

安装包可在电脑上从源码构建。需要 Node.js 18 或更新版本，构建脚本会从引擎的官方 Releases 下载 Linux 二进制。成品支持 x86_64 和 ARM64。

```bash
git clone https://github.com/Ghostjing/N_m3u8DL-RE-FN.git
cd N_m3u8DL-RE-FN
node build-fpk.mjs --version v0.6.0-beta --build 29
```

在飞牛网页端进入「应用中心 → 手动安装」，选择 `dist/m3u8_down_0.6.0-beta.29_all.fpk`。安装后，从飞牛网页桌面或手机飞牛 App 打开「m3u8下载器」。

安装也会提供 `N_m3u8DL-RE` 命令，方便通过 SSH 调用。参数见[命令行用法](m3u8_down/app/USAGE.md)。

## 使用

1. 在「流媒体链接」粘贴媒体地址。普通视频播放页需要先在浏览器中取得媒体链接。
2. 保留默认共享目录，或选择有写入权限的 NAS 目录。按需填写文件名和调整输出格式。
3. 点击「开始下载」。可以关闭页面，任务会在 NAS 上继续运行。
4. 在「已下载文件」查看成品。使用默认目录时，也可在飞牛「文件管理 → 应用文件」里找到下载器的共享目录。一个任务生成多个文件时，可到「已下载文件」逐个打开。

### 常见问题

- **手机下载页面能打开，但目录选择器打不开。** 检查 fnOS、飞牛 App 版本和目录授权。可以手动填写应用有写权限的绝对路径，例如 `/vol3/Videos`，或使用默认共享目录。
- **任务完成后无法打开文件或目录。** 系统打开接口要求 fnOS 1.2.0401 或更新版本。手机还需要飞牛 App 1.34.0 或更新版本。飞牛无法打开时，下载器会显示 NAS 路径，可复制到文件管理器，或在「已下载文件」使用「下载」。[飞牛开发者文档](https://developer.fnnas.com/api/page/routing)
- **提示 HTTP 403，或链接已失效。** 回原网页重新获取链接，然后对失败任务使用「换链接重试」。若源站要求 `Referer`，可在「高级配置 → 自定义请求头」中填写。
- **成品没有封装成 MP4。** 确认任务选了 MP4、NAS 上可用 FFmpeg，并查看任务报错。MP4 封装还取决于源音视频格式。

## 上游与许可

- [Youngxj/N_m3u8DL-RE-FN](https://github.com/Youngxj/N_m3u8DL-RE-FN) 由 Youngxj 开发。本分支保留原项目的提交历史与署名。
- [N_m3u8DL-RE](https://github.com/nilaoda/N_m3u8DL-RE) 由 nilaoda 及贡献者开发，采用 MIT 许可证。引擎的[版权声明和许可证全文](m3u8_down/app/LICENSE)随安装包保留。
- Web 界面使用 [Bootstrap 5.3.3](https://github.com/twbs/bootstrap/tree/v5.3.3) 和飞牛 [`@trimjs/web-app` SDK](https://www.npmjs.com/package/@trimjs/web-app)。Bootstrap 的 [MIT 许可证](m3u8_down/app/www/vendor/bootstrap.LICENSE)随安装包保留。

上游飞牛应用仓库未单独声明封装代码的许可证。引擎与 Bootstrap 的 MIT 许可证适用于各自组件。
