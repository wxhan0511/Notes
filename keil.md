boot 0x08000000

app 0x08100000

app链接分区长度0x00080000  512KB

工程使用Project/MDK-ARM/gc4.0_bl.sct文件

hex路径 Project/MDK-ARM/objects/output.hex

结束地址0x0813EA9F

keil下载时output.axf



程序下进去不一致,估计就是没boot,0地址就是app
