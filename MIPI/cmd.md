# cmd

MIPI RST信号高低高
高电平（初始）→ 拉低（复位脉冲）→ 重新拉高（释放复位）

## mipi信号

高速传输过程中，接收端依然在监听 LP 电平，一旦检测到 LP-00，就准备退出 HS 模式

（1）Control Mode（控制模式，模式切换握手）
LP-00：Bridge（桥接态），LP 与 HS 互相切换的过渡状态。
LP-01：HS-Request，发起请求，从 LP 进入高速 HS 传输。
LP-10：LP-Request，保持在低功耗 LP 模式。
LP-11：Stop，空闲停止态，总线待机。
（2）Escape Mode（逃逸模式，低速命令通信）
LP-00：Space（间隔位），比特间隔。
LP-01：Mark-0，发送逻辑 0。
LP-10：Mark-1，发送逻辑 1。
LP-11：若低功耗接收器识别到 LP-11 编码，通道对立刻切回控制模式下的 LP-11 空闲停止态

总线待机：保持 LP-11（Stop）

1)要发图像数据

LP-11 → LP-01（HS 请求）→ LP-00（桥接过渡）→ 切入 HS 模式，用 HS-0/HS-1 差分传输像素数据流
图像传完：

2)HS → LP-00 → LP-11，回到空闲停止态

3)要发低速命令：进入 Escape 逃逸模式，用 LP-01/LP-10 来发送 1/0 比特

进入逃逸模式（Escape Mode）完整状态时序
总线初始处于空闲停止态：LP-11（Control Mode 停止态）
完整切换序列：
LP-11 → LP-10 → LP-00 → LP-01 → LP-00
完成这一串电平跳转后，正式进入Escape 逃逸模式

4）退出 Escape 逃逸模式（发完所有初始化命令后）标准退出跳转：LP00 → LP10 → LP11

### 举例

![alt text](pics/entry_escape.png)
DI 字节 8bit 划分：
Bit7 Bit6 | Bit5 Bit4 Bit3 Bit2 Bit1 Bit0
    VC    |            DT
VC：Virtual Channel 虚拟通道 → DI [7:6]，高 2bit
DT：Data Type 数据类型 → DI [5:0]，低 6bit

![alt text](pics/frame.png)
