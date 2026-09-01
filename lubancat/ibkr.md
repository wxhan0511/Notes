这是一份为您量身定制的保姆级教程 Markdown 文档。里面整合了全新设备从零开始配置的所有步骤，并且将我们之前遇到的所有坑（路径错误、端口漂移、VNC密码目录缺失、进程残留等）都做了详细的避坑说明。

您可以直接复制以下所有内容，保存为 `IBKR_Setup_Guide.md` 或直接在终端中使用 `nano` 查阅：

```markdown
# 鲁班猫 (ARM64 Linux) IB Gateway 与 Python API 纯手动配置指南

本文档详细记录了在全新鲁班猫（或任何 ARM64 Linux 设备）上配置 IB Gateway 环境的完整流程。本方案**不使用 IBC**，完全依赖虚拟显示器和 VNC 进行手动登录。

## 准备工作：下载所需文件

在您的**本地电脑**上，前往以下官方地址下载最新版 IB Gateway 安装包：
- 下载地址: https://www.interactivebrokers.com/en/trading/ibgateway-latest.php?p=stable
- 请选择 **Linux (ARM64)** 版本。下载后文件名通常类似于 `ibgateway-stable-standalone-linux-aarch64-v10.45.sh`。

使用 U盘拷贝或通过 `scp` 命令将该文件上传到鲁班猫的 `~/` (家目录) 下。
- API 文档参考: https://interactivebrokers.github.io/#

---

## 第一步：安装系统依赖

在鲁班猫终端执行以下命令，更新系统并安装 Java、虚拟显示器、VNC 及 Python 环境所需的依赖：

```bash
sudo apt update
sudo apt install -y xvfb openbox x11vnc openjdk-17-jre openjfx python3-venv
```

*注意：IB Gateway 依赖 JavaFX，必须安装 `openjfx`，否则启动会报缺少模块的错误。*

## 第二步：安装 IB Gateway

确保你已将第一步下载的 `.sh` 安装包上传到了鲁班猫的家目录 `~`。赋予其执行权限并静默安装：

```bash
cd ~
chmod +x ibgateway-stable-standalone-linux-aarch64-*.sh
./ibgateway-stable-standalone-linux-aarch64-*.sh -q -dir ~/ibgateway
```

*解释：`-q` 表示静默安装，`-dir ~/ibgateway` 指定安装目录。安装完成后，文件会存放在 `~/ibgateway/` 目录下。*

## 第三步：配置 VNC 密码

> **⚠️ 避坑指南 1：** 直接运行 `x11vnc -storepasswd` 会报错 `storepasswd: No such file or directory`，因为系统默认不存在 `.vnc` 目录。必须先手动创建！

执行以下命令创建目录并设置 VNC 密码（本文以 `123456` 为例）：

```bash
mkdir -p ~/.vnc
x11vnc -storepasswd 123456 ~/.vnc/passwd
```

*看到 `stored passwd in file: /home/cat/.vnc/passwd` 说明密码设置成功。*

## 第四步：创建启动脚本

我们使用 `nano` 文本编辑器创建两个必要的启动脚本。

### 1. 创建虚拟显示启动脚本

```bash
nano ~/start_display.sh
```

在 nano 编辑器中，清空原有内容，复制粘贴以下代码：

```bash
#!/bin/bash
Xvfb :1 -screen 0 1920x1080x24 &
sleep 1
DISPLAY=:1 openbox &
sleep 1
x11vnc -display :1 -rfbauth ~/.vnc/passwd -rfbport 5901 -forever -bg &
echo "虚拟显示器与 VNC 启动完成！"
```

按 `Ctrl + O` 保存，回车确认，按 `Ctrl + X` 退出。

> **⚠️ 避坑指南 2：** `x11vnc` 默认会自动探测端口。如果系统中有残留进程，它可能会把 VNC 监听端口漂移到 5900 或 5903，导致 VNC Viewer 连不上或输错端口。脚本中必须加入 `-rfbport 5901` **强制固定端口**！

### 2. 创建 Gateway 启动脚本

```bash
nano ~/start_gateway.sh
```

在 nano 编辑器中，复制粘贴以下代码：

```bash
#!/bin/bash
~/ibgateway/ibgateway
```

按 `Ctrl + O` 保存，回车确认，按 `Ctrl + X` 退出。

> **⚠️ 避坑指南 3：** IB Gateway 的启动可执行文件直接位于安装目录下，路径是 `~/ibgateway/ibgateway`，而**不是** `~/ibgateway/bin/ibgateway`。写成 bin 目录会报 `没有那个文件或目录`！

### 3. 赋予脚本执行权限

```bash
chmod +x ~/start_display.sh ~/start_gateway.sh
```

## 第五步：日常启动与手动登录流程

每次重启鲁班猫后，请严格按照以下顺序操作：

### 1. 清理可能存在的残留锁文件
>
> **⚠️ 避坑指南 4：** 如果上一次非正常退出，终端会报 `Server is already active for display 1`。每次启动前运行一次清理命令最安全。

```bash
killall -9 java Xvfb openbox x11vnc 2>/dev/null
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
```

### 2. 启动虚拟显示和 VNC 服务

```bash
~/start_display.sh
```

*(如果输出 `Openbox-Message: 无法找到有效的菜单文件`，这是正常的提示，不影响 IB Gateway 运行，直接忽略即可。)*

### 3. 后台启动 IB Gateway

```bash
 # 1. 将当前终端的显示环境指向刚才启动的虚拟显示器
export DISPLAY=:1

# 2. 再次后台启动 gateway
nohup ~/start_gateway.sh > gateway.log 2>&1 &

# 3. 等待几秒后，检查是否还在运行（如果没有立即提示 Exit 就说明启动成功了）
jobs
```

### 4. 通过 VNC Viewer 手动登录

1. 在您的电脑或手机上打开 VNC Viewer 软件。
2. 连接地址输入：`鲁班猫的IP地址:5901` (例如 `192.168.1.100:5901`)
3. 输入密码：`123456`
4. 在弹出的图形界面中，输入您的 IB 账号、密码。
5. **登录类型**选择 `Paper Trading` (模拟盘)。
6. 点击 `Log In`。
7. **立刻打开手机上的 IBKR APP**，在弹出的二步验证请求中点击**允许**。

> **⚠️ 避坑指南 5：** 如果不通过手机 APP 批准 2FA，Gateway 会卡在登录界面，此时 API 端口 (4002) 不会开启，Python 程序连接会报 `[Errno 111] Connect call failed ('127.0.0.1', 4002)` 错误。

## 第六步：配置 Python API 环境并测试

### 1. 创建 Python 虚拟环境并安装依赖

推荐使用开源的 `ib_insync` 库，比官方原生库更好用：

```bash
cd ~
python3 -m venv ibapi_env
source ibapi_env/bin/activate
pip install ib_insync
```

### 2. 编写测试脚本

```bash
nano ~/test_ib.py
```

复制粘贴以下测试代码：

```python
from ib_insync import *

# 创建连接对象
ib = IB()

# 尝试连接本地 4002 端口，设置 ClientId 为 1
try:
    ib.connect('127.0.0.1', 4002, clientId=1)
    print("✅ 成功连接到 IB Gateway API！")

    # 获取账户信息
    account_summary = ib.accountSummary()
    print("账户信息获取成功：")
    for item in account_summary:
        print(f"{item.tag}: {item.value}")

    # 断开连接
    ib.disconnect()
except Exception as e:
    print(f"❌ 连接失败，请检查 Gateway 是否已成功登录: {e}")
```

按 `Ctrl + O` 保存，回车确认，按 `Ctrl + X` 退出。

### 3. 运行测试

确保 VNC 中已经成功登录进入 IB Gateway 主界面后，运行测试脚本：

```bash
python ~/test_ib.py
```

如果看到 `✅ 成功连接到 IB Gateway API！` 及相关账户信息输出，说明全部配置完成！

```
