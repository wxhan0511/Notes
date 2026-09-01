# KEITHLEY_sourcemeter

使用 Python 控制该设备的具体实现方式如下：

使用 PyVISA 库（适用于 NI 等标准 VISA 适配器）：
如果您使用的是 NI GPIB-USB-HS 适配器，可以通过安装 PyVISA 库及对应的 NI-VISA 驱动来实现。建立连接后，使用标准的 SCPI（可编程仪器标准命令）指令即可对源表进行配置、输出控制（如施加电压/电流）以及读取测量数据。

使用专用 Python 模块（适用于 Prologix 等适配器）：
如果您使用的是 Prologix GPIB-USB 适配器，可以使用专门的开源 Python 模块（如 prologixGPIBUSB）。该模块封装了底层的串口通信协议，能够直接管理 USB 到 GPIB 的转换，进而向 Keithley 2400 发送控制指令。

第一步：安装 NI 官方驱动（核心关键）
您需要在计算机上安装 NI-VISA 和 NI-488.2 驱动：

搜索并下载 NI-VISA 运行时（版本 19.5 或以上）。
搜索并下载 NI-488.2 驱动（这是专门控制 NI GPIB 硬件的底层驱动）。
依次安装这两个软件，安装完成后务必重启电脑
