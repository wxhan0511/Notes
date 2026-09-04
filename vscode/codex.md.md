# codex.md

不需要 `winget`。直接下载并安装 Node.js 的 Windows 安装包即可。

1. 打开官方 Node.js 下载页：
   [Node.js 官方下载](https://nodejs.org/en/download/)

2. 选择 **LTS** 版本的：

   ```text
   Windows Installer (.msi) — x64
   ```

3. 双击安装，一路默认即可；确认安装选项里保留：

   ```text
   Add to PATH
   npm package manager
   ```

4. 安装完成后，关闭所有 PowerShell，再新开 PowerShell，执行：

   ```powershell
   node -v
   npm -v
   ```

   两个都有版本号后，再装 Codex CLI：

   ```powershell
   npm install -g @openai/codex
   ```

5. 验证：

   ```powershell
   codex --version
   ```

打开 CC Switch，选择顶部的 Codex 页签
不要选 Claude Code 页签。

点右上角 + 添加 Provider。

在预设列表选择：
Zhipu GLM
不建议第一次就选 Custom。CC Switch 的 Zhipu 预设会自动填好智谱端点和协议。

填入你的智谱 Key 和模型：
API Key：你的智谱 Coding Plan Key
模型：glm-5.2
如果你用的是智谱编程套餐，正确上游地址应是：
<https://open.bigmodel.cn/api/coding/paas/v4>

确认开启：
Needs Local Routing / 需要本地路由：开启
这是关键。智谱是 Chat Completions 接口，而 Codex 默认使用 Responses 协议；CC Switch 开启本地路由后会自动转换请求、流式输出和工具调用。

保存 Provider 后，在该 Zhipu 卡片上点击 启用/Enable。
同时确保 CC Switch 的本地路由服务正在运行，且开启 Codex takeover/接管功能。保持 CC Switch 运行
如果你是智谱开放平台普通 API Key，CC Switch 里应配置为：
Base URL：
<https://open.bigmodel.cn/api/paas/v4>

模型：
glm-5.2

“需要路由”是正常的，不是错误。智谱普通 API 是 `Chat Completions` 格式，Codex 要经 CC Switch 本机代理转换。

在 CC Switch 这样操作：

1. 打开 **设置 / Settings**。
2. 进入 **Routing / 路由**。
3. 展开 **Local Routing / 本地路由**。
4. 打开两个开关：

   ```text
   Routing Master Switch（路由总开关）= 开
   Routing Enabled → Codex = 开
   ```

5. 返回 **Codex** 页面，找到你的 `Zhipu GLM` Provider，点击 **Enable / 启用**。
6. 完全退出 Codex App 后重新打开，再新建一个对话。

成功时 CC Switch 会自动把 Codex 配置指向本机代理：

```text
http://127.0.0.1:15721/v1
```

真正的智谱地址和 API Key 保存在 CC Switch 内，由它转发；不要手动把智谱地址再填到 Codex 的 `config.toml`。

检查三个状态必须都满足：

```text
Zhipu GLM Provider：已启用
Routing Master Switch：已开启
Routing Enabled → Codex：已开启
```

若仍失败，在 CC Switch 的 Codex Provider 编辑页面确认：

```text
Base URL：https://open.bigmodel.cn/api/paas/v4
Upstream Format：Chat Completions（需要路由）
模型：glm-5.2
```

“需要路由”标签正表示该 provider 必须走上述本机转换服务；CC Switch 官方说明的默认本机监听地址就是 `127.0.0.1:15721`。[CC Switch 本地路由指南](https://github.com/farion1231/cc-switch-website/blob/main/public/docs/tutorials/en/codex-deepseek-routing-guide.md)
