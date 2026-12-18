# cmd

MIPI RST信号高低高
高电平（初始）→ 拉低（复位脉冲）→ 重新拉高（释放复位）

**HS 通常是约 ±200 mV 的差分信号,对地低电平是100,对地高是300；LP 通常是约 0/1.2 V 的单端电平**



## mipi信号

### 1)Control Mode（控制模式，模式切换握手）

 **D-PHY 物理层的控制信号**
LP-00：Bridge（桥接态），多个控制序列中使用的桥接状态。
LP-01：HS-Request，从 Stop 出发进入 HS 时，表示 HS 请求
LP-10：LP-Request，从 Stop 出发发起 LP 控制请求，后续可进入 Escape 或 BTA。
LP-11：Stop，空闲停止态，总线待机。

### 2)进入Escape Mode准备执行低功耗操作，例如 LPDT 发命令


LP-00：Space（间隔位），比特间隔。
LP-01：Mark-0，发送逻辑 0。
LP-10：Mark-1，发送逻辑 1。
LP-11：若低功耗接收器识别到 LP-11 编码，通道对立刻切回控制模式下的 LP-11 空闲停止态



要发低速命令：进入 Escape 逃逸模式，用 LP-01/LP-10 来发送 1/0 比特

进入逃逸模式（Escape Mode）完整状态时序
总线初始处于空闲停止态：LP-11（Control Mode 停止态）
完整切换序列：
LP-11 → LP-10(LP请求) → LP-00 → LP-01(Escape 入口) → LP-00
完成这一串电平跳转后，正式进入Escape 逃逸模式

| **Entry Escape** | 进入 Escape（转义）模式 | 发送 LP 命令、进入超低功耗等；具体用途要看后续编码 |
| ---------------- | ----------------------- | -------------------------------------------------- |

![](images/6b5afe7fea4b806c7817651936a8b5166ed19003.png)

例:dsi.write_command(0x29, {0xFF, 0x55, 0xAA, 0x66})

LP-11 空闲
    ↓
Entry Escape           进入 Escape 模式
    ↓
CODE 0x87：LPDT        告诉接收端：接下来传输低功耗数据
    ↓
DSI 包头
    ├─ Data Type：0x29，Generic Long Write
    ├─ Word Count：4 字节
    └─ ECC：包头校验
    ↓
数据：FF 55 AA 66
    ↓
CRC：数据校验
    ↓
结束 Escape 传输，返回 LP-11

![](images/e1ee58b1bea1b183f5da7e18b90fedd8003c1ac6.png)

### 3)准备发高速发数据

LP-11 (空闲)→ LP-01（HS 请求）→ LP-00（桥接）→ 切入 HS 模式，用 HS-0/HS-1 差分传输像素数据流

![](images/c57d65284904fcda8629f16cedb7618531d214bc.png)
图像传完：

### 4)从高速回到空闲停止态

HS → LP-00 → LP-11

**`enter_lp11()` 的目标是“回到并保持双高空闲**

![](images/47d01db2cb2b4c1931af2e01cb2c2d9f7af29fd7.png)

在高速发图模式,进高速退高速循环,中间是发数据的时间抓不到

逻辑分析仪抓到的高速送图的频率(行频),    以及 帧率![](images/be49d9272a871c80f8bfe3c8a6fabb5cca8ac845.png)

```text
每发一行进入一次 HS，这个周期通常接近行周期
PCLK（Pixel Clock，像素时钟）表示每秒多少个像素时钟周期，单位是
Hz.

Htotal = 720 + 4 + 50 + 152 = 926

行周期 = Htotal ÷ Pixel Clock
       = 926 ÷ 120 MHz
       ≈ 7.717 μs

行频 ≈ 129.59 kHz

完整帧率则为：

Vtotal = 1600 + 2 + 16 + 48 = 1666

FPS = 120000000 ÷ 926 ÷ 1666
    ≈ 77.79 Hz
帧率决定整帧重复周期
```

### 5)BTA 入口：准备把数据线交给对方

**BTA 与 Escape 是不同入口，不需要先进入 Escape 才能进入 BTA**



LP-11 → LP-10 → LP-00 → LP-10 → LP-00
  │        │             BTA 入口
 空闲    LP请求
                                      ↓
                              释放、接管线路
                                      ↓
                               屏幕返回数据

例:dsi.read_command(0x06, 0x04, 3, 1)

## 举例

### 点屏脚本序列

power_off()
    └─ pause_stream()
        └─ enter_lp11()：请求空闲
                ↓
breakpoint()：等待你继续
                ↓
config_timing()
    ├─ DRM off：关闭 Host
    ├─ 配置时序、DSC 开关、Lane Rate
    ├─ DRM on：重新开启 Host
    └─ .66 的实现末尾再次请求 LP-11
                ↓
enter_lp11()：再次请求空闲
                ↓
配置电源、上电、屏幕 Reset
                ↓
Init_code()
    └─ 多条初始化写命令，默认 LP 发送
                ↓
read_id_status()
    └─ 请求以 HS 发读请求
       → LP BTA
       → 屏以 LP 返回响应
                ↓
resume_stream()
    └─ 恢复持续视频像素流

初始状态空闲总线待机：保持 LP-11（Stop）



### 时序

**开头这段 `11 → 00 → 11`，与 `config_timing()` 关闭、重配、重新开启 DSI Host 有关**

![](images/bb0ca9929e495bf899612154ca1f5c64c698c6ad.png)

A1-A2为LP命令,后面是高速送图

![](images/ab0ddb7cfbe3d0947a3d4d4db50db789e2b7443b.png)

![alt text](pics/entry_escape.png)


### LP命令包结构和含义

你截图这一组，解码的是一条 **通过 LPDT 发送的 DSI 通用长写包（Generic Long Write）**，对应代码：

```lua
dsi.write_command(0x29, {0xFF, 0x55, 0xAA, 0x66})
```

1. 截图中每个字段的含义和类型

| 字段     | 截图值      | 类型 / 长度                   | 含义                                                                     |
| -------- | ----------- | ----------------------------- | ------------------------------------------------------------------------ |
| **Code** | `0x87 LPDT` | D-PHY Escape 命令，8 bit      | 选择低功耗数据传输。它在 DSI 包之外，不属于屏幕命令数据                  |
| **DI**   | `0x29`      | Data Identifier，8 bit        | 数据标识符，包含 **VC＋DT**                                              |
| **VC**   | `0x00`      | Virtual Channel，2 bit        | 虚拟通道编号。这里是通道 0                                               |
| **DT**   | `0x29`      | Data Type，6 bit              | 包类型。这里是 **Generic Long Write，通用长写包**                        |
| **Dsc**  | `Generi…`   | 解码器生成的文字说明          | Description，即包类型描述。**不是 DSC 图像压缩字段，也不占线上的字节**   |
| **WC**   | `0x0004`    | Word Count，16 bit 无符号整数 | 长包有效数据长度，这里为 **4 字节**，不是 4 个 16-bit word               |
| **ECC**  | `0x3F`      | 包头校验字段，占 1 字节       | 用于保护包头前三个字节；经典 DSI 包头 ECC 使用其中 6 个校验位            |
| **Data** | `0xFF`      | 有效载荷，第 1 字节           | 你传入的数据                                                             |
| **Data** | `0x55`      | 有效载荷，第 2 字节           | 你传入的数据                                                             |
| **Data** | `0xAA`      | 有效载荷，第 3 字节           | 你传入的数据                                                             |
| **Data** | `0x66`      | 有效载荷，第 4 字节           | 你传入的数据                                                             |
| **CRC**  | `0x2812`    | 有效载荷校验，16 bit          | 对这 4 字节数据计算的 CRC-16；截图显示其值，不应仅凭显示值就认定校验通过 |

DI、VC、DT 的关系

**DI、VC、DT 不是三个独立传输的字节。** VC 和 DT 是从同一个 DI 字节拆出来的：

```text
DI：一个字节，共 8 bit

bit 7         bit 6  bit 5                         bit 0
┌─────────────────┬───────────────────────────────────┐
│    VC：2 bit    │             DT：6 bit             │
└─────────────────┴───────────────────────────────────┘

DI = (VC << 6) | DT
```

你的数据：

```text
VC = 0
DT = 0x29

DI = (0 << 6) | 0x29
   = 0x29
```

2. 这一包的实际结构

```text
D-PHY 层
┌──────────────────┬────────────────┐
│ Escape 进入序列  │ 0x87：选择 LPDT │
└──────────────────┴────────────────┘
                              ↓
DSI 长包
┌──────────────────────────┬─────────────────┬───────────────┐
│        包头 4 字节       │ 有效数据 4 字节 │ CRC 2 字节    │
├──────┬───────────┬───────┼─────────────────┼───────────────┤
│ DI   │ WC        │ ECC   │ FF 55 AA 66     │ 0x2812        │
│ 29   │ 04 00     │ 3F    │                 │               │
└──────┴───────────┴───────┴─────────────────┴───────────────┘
```

- **WC 不包括包头和 CRC。**
- 这条 DSI 长包共：`4 + 4 + 2 = 10 字节`。
- `0x87` 和物理层进入/退出序列不算在这 10 字节里。
- 截图底部再次出现 `Code:0x87 LPDT`，表示分析仪识别到了**下一次 LPDT 进入命令**。

3. 你工程里常见的 DT 包类型

`dsi.write_command()` 的第一个参数就是这里的 **DT 数据类型**，不是直接等同于屏幕寄存器地址。

主机向屏发送

| DT 值  | 类型名称                       | 短包 / 长包 | 用途                          |
| ------ | ------------------------------ | ----------- | ----------------------------- |
| `0x03` | Generic Short Write，0 参数    | 短包        | 通用短写，无参数              |
| `0x13` | Generic Short Write，1 参数    | 短包        | 通用短写，1 字节参数          |
| `0x23` | Generic Short Write，2 参数    | 短包        | 通用短写，2 字节参数          |
| `0x29` | Generic Long Write             | 长包        | 通用长写，长度由 WC 指定      |
| `0x05` | DCS Short Write，0 参数        | 短包        | 一个 DCS 命令字节，无额外参数 |
| `0x15` | DCS Short Write，1 参数        | 短包        | 一个 DCS 命令字节＋一个参数   |
| `0x39` | DCS Long Write                 | 长包        | DCS 命令及其数据              |
| `0x04` | Generic Read，0 参数           | 短包        | 通用读请求，无参数            |
| `0x14` | Generic Read，1 参数           | 短包        | 通用读请求，1 参数            |
| `0x24` | Generic Read，2 参数           | 短包        | 通用读请求，2 参数            |
| `0x06` | DCS Read                       | 短包        | 读取指定 DCS 命令             |
| `0x37` | Set Maximum Return Packet Size | 短包        | 设置允许的最大返回包长度      |

屏向主机返回

| DT 值  | 类型名称                             | 用途              |
| ------ | ------------------------------------ | ----------------- |
| `0x02` | Acknowledge and Error Report         | 应答及错误报告    |
| `0x11` | Generic Short Read Response，1 byte  | 通用读返回 1 字节 |
| `0x12` | Generic Short Read Response，2 bytes | 通用读返回 2 字节 |
| `0x1A` | Generic Long Read Response           | 通用读长返回包    |
| `0x21` | DCS Short Read Response，1 byte      | DCS 读返回 1 字节 |
| `0x22` | DCS Short Read Response，2 bytes     | DCS 读返回 2 字节 |
| `0x1C` | DCS Long Read Response               | DCS 读长返回包    |

**短包和长包的包头解释不同：**

```text
长包：DI + WC低字节 + WC高字节 + ECC → Payload → CRC
短包：DI + Data0    + Data1    + ECC
```

短包没有独立的 Payload 和 Payload CRC。

4. 对你的代码特别重要的一点

你有：

```lua
dsi.write_command(0x03, {0x11})
```

按照标准 DT 定义：

- `0x03` 是 **Generic Short Write，0 参数**。
- DCS 的 Sleep Out 命令 `0x11`，通常用 **DT `0x05`** 发送：

```lua
dsi.write_command(0x05, {0x11})
```

所以，**不能把 `0x03` 当作标准的“DCS 无参数短写类型”**。你现有代码能否正确发送，需要结合自定义内核是否做了类型转换、实际抓到的包以及屏的兼容行为确认。

同理，下面两个 `0x29` 所处位置不同，含义也不同：

```lua
dsi.write_command(0x29, {0xFF, 0x55, 0xAA, 0x66})
--                ↑ DT：Generic Long Write

dsi.write_command(0x05, {0x29})
--                       ↑ DCS 命令：Display On
```

**最核心的区别：`Code 0x87` 选择物理层 LPDT；`DT 0x29` 选择 DSI 包类型；`Data FF 55 AA 66` 才是这一包实际携带的数据。**
