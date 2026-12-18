## 鲁班猫版本

背面右下角

![alt text](lubancat/image-1.png)
![alt text](lubancat/image-2.png)
![alt text](lubancat/image-3.png)

## 登录

用户 --- 用户名 -- 密码
超级用户 - root -- root
普通用户 - cat -- temppwd

## 硬件参数和硬件示意图

【野火电子】鲁班猫系列产品选型手册20250208.pdf

## 系统Debian

乌班图和德边
Debian 的底线： “如果它不自由、不稳固，它就不属于 Debian。”
Ubuntu 的底线： “如果用户用不起来，那这个系统就没有意义。”

## RK3588

RK3588 采用 8nm 制程工艺，性能强劲且功耗低：

‌CPU‌：8 核设计（4 个 Cortex-A76 @ 2.4GHz + 4 个 Cortex-A55 @ 1.8GHz），多任务处理流畅。‌‌
‌GPU‌：Mali-G610 MC4，支持 8K 视频解码和 3D 图形渲染（如 OpenGL ES 3.2/Vulkan 1.2）。‌‌
‌NPU‌(Neural Processing Unit)：6 TOPS 算力，可加速 AI 模型（如人脸识别），支持 INT4/INT8/FP16 混合运算。‌‌
‌视频能力‌：
解码：8K@60fps（H.265/VP9）、4K@60fps（AV1）。
编码：8K@30fps（H.264/H.265）

## 外设控制

### IO配置

#### pin定义

![alt text](pics/pin_def.png)
rk3588具有5个GPIO控制器，每个控制器可以控制32(A=0,B=1,C=2,D=3,8个索引号)个IO

Rockchip Pin按照 控制器(bank)+端口(port)+索引序号(pin) 组成。
GPIO1_C4表达的意思为第1组控制器，端口号为C，索引号为4。该引脚编号的计算公式为32 x 1 + 2 x 8 + 4 = 52

GPIO(line) (port)
编号是 控制器×32+端口×8+num,如
代码里
self.io_bus = GpioDriver("0") ## io控制器0
elf.ready_line_num = 16 ## 该控制器上的第16个引脚
self.io_bus.request_input(self.ready_line_num, consumer="meter_ready")
就是GPIO0_C0

物理引脚就是实际的物理pin序

### IO操作

eg
pin7为32×0+0×8+7 GPIO0_A7

以下所有操作均需要打开管理者权限使用 #使能引脚GPIO1_C4
echo 7 > /sys/class/gpio/export

#### 设置引脚为输入模式

echo in > /sys/class/gpio/gpio7/direction #读取引脚的值
cat /sys/class/gpio/gpio7/value

#### 设置引脚为输出模式

echo out > /sys/class/gpio/gpio52/direction #设置引脚为低电平
echo 0 > /sys/class/gpio/gpio52/value #设置引脚为高电平
echo 1 > /sys/class/gpio/gpio52/value

#### 复位引脚

echo 52 > /sys/class/gpio/unexport

#### 查看所有已配置的 PIN 状态

sudo cat /sys/kernel/debug/pinctrl/pinctrl-rockchip-pinctrl/pinmux-pins

#### IO电平

sudo gpioset --mode=wait gpiochip1 4=0

### spi

vi /boot/uEnv/board.txt
将带有 xxx-spix-mx-overlay.dtbo 的两行的注释符号去掉
xxx-spix-mx-overlay.dtbo是使用了硬件cs片选
xxx-spix-mx-gpio-cs-overlay.dtbo是使用了GPIO模拟片选
ls /dev/spi\*
SPI_0对应的设备文件是spidev0.0和spidev0.1
spidev0.0和spidev0.1的区别在于片选信号的不同，spidev0.0使用CS0 , spidev0.1使用CS1
如果是直接拔电源的方式重启，会有可能出现文件没能做出修改 （原因：文件未能及时从内存同步到存储设备中，解决方法，在终端上输入 “sync” 再拔电关机）

## 工程软件架构

用户：在网页 dashboard.html 点按钮。
前端：发送 POST 请求到 routes.py 的 /run_lua。
引擎：lua_engine.py 创建一个新线程和新 Lua 虚拟机。
注入：引擎把 hal_power.py 里的 power 实例用 LockedHalProxy 包装后，塞给 Lua 全局变量 g.power。
运行：lua.execute(code) 开始运行你的 Lua 脚本。
中转：Lua 调 power:set_xxx -> 触发 LockedHalProxy -> 拿到互斥锁 -> 调 hal_power.py。
落地：你的 hal_power.py 通过 SpiDriver 向 SPI 线路发送物理电信号。

## 日志

logger.error(f"HAL initialization failed: {e}") # <--- 你的报错日志就是这里打印的





## TOKEN

| SSH 登录 `cat@192.168.10.52`         | **不需要**，使用 SSH 密码或密钥                                        |
| ------------------------------------ | ---------------------------------------------------------------------- |
| 浏览器登录 GCV5 管理页面             | **不需要**，输入 GCV5 的用户名和密码                                   |
| 网页登录后的操作                     | 网页自动携带登录返回的 JWT，无需手动输入 admin token                   |
| 上位机、Python 脚本通过 TCP 连接设备 | **需要有效 token**，可以使用 admin token，也可以使用网页登录返回的 JWT |
| 调用受登录保护的 HTTP API            | 当前实现要求 **登录 JWT**，不能直接用配置中的 admin token 替代         |

1. TCP 客户端：这是 admin token 的主要使用场景

服务文档规定，TCP 默认端口为 **9001**，**每条 JSON 请求都必须携带 `token`**。

例如：

```
{  "command": "lua.pause_status",  "params": {},  "token": "<你的 admin token>",  "request_id": "<本次请求的唯一 ID>"}
```

服务端的判断逻辑是：

```
收到 TCP 请求    │    ├─ token 匹配配置的 ADMIN_TOKEN → 以 admin 身份执行    │    ├─ token 是有效的登录 JWT → 按 JWT 中的角色执行    │    └─ 缺失或无效 → 认证失败，返回 401
```
