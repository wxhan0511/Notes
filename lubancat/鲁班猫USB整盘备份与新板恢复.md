# 鲁班猫通过 USB 导出 eMMC 镜像并烧录新板

适用场景：将已经配置好程序、Python 环境、驱动及服务的鲁班猫复制到同型号新板，不使用 SD 卡。

本次采用 **U-Boot UMS + Windows HDD Raw Copy Tool**，不是 RKDevTool 的“导出镜像”功能。

```text
母板 eMMC → U-Boot UMS → 电脑 RAW 镜像文件
电脑 RAW 镜像文件 → 新板 U-Boot UMS → 新板 eMMC
```

## 一、准备条件

- 母板和新板型号、硬件版本兼容。本次母板为 LubanCat-5 V2 / RK3588。
- 新板 eMMC 实际容量不小于源镜像，不能只比较标称容量。
- 两块板的 U-Boot 均支持 `ums`，且能正常初始化 OTG USB。
- Windows 电脑、调试串口、可靠的 USB 数据线、稳定电源。
- 电脑预留至少 40GB 用于一份镜像；同时保留完整读回文件，建议预留 70GB 以上。
- 保存镜像的电脑分区使用 NTFS 等支持大文件的文件系统，不能使用 FAT32。

本次母板 eMMC 容量：

```text
31,474,057,216 字节，约 29.31GiB
总扇区数：0x03AA0000（每扇区 512 字节）
```

> 恢复操作会覆盖新板 eMMC 的全部数据。恢复时断开母板，只连接新板。

## 二、安装电脑端工具

下载 HDD Raw Copy Tool：

https://hddguru.com/software/HDD-Raw-Copy-Tool/

可使用 Portable 免安装版。右键程序，选择“以管理员身份运行”。不要误用 HDD Low Level Format Tool。

本流程选择 **RAW `.img`**，不选择 `.imgc` 或 `.imgcv2` 容器格式。

## 三、先确认母板是正确的系统

在母板 Linux 中检查：

```bash
uname -r
findmnt -no SOURCE,FSTYPE /
findmnt /boot
ls -ld /home/cat/gcv5_service
systemctl is-enabled gcv5.service
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS
```

确认程序、根文件系统及 boot 位于准备备份的 eMMC。如果程序放在其他 SSD、SD 卡或 U 盘上，本次 eMMC 镜像不会包含那些存储的数据。

## 四、母板进入 U-Boot

1. 连接板子的 DEBUG 调试串口，使用对应板型规定的串口参数。

2. 在 Linux 中正常重启：

   ```bash
   sudo reboot
   ```

3. 串口出现 `U-Boot` 日志后，在以下提示阶段按 `Ctrl+C`：

   ```text
   Hit key to stop autoboot('CTRL+C'):
   ```

4. 成功后出现：

   ```text
   =>
   ```

注意：`cat@lubancat:~$` 是 Linux 提示符，在 Linux 中按 Ctrl+C 不会返回 U-Boot。SSH 不能打断 U-Boot，需要调试串口。

## 五、将母板 eMMC 暴露成 USB 磁盘

在 U-Boot 中执行，不加 `sudo`：

```text
help ums
mmc list
```

本次检查结果为支持 UMS，且 `mmc 0` 是 eMMC。确认后连接电脑与板子的 OTG/下载接口，执行：

```text
ums 0 mmc 0
```

- 第一个 `0`：USB 控制器编号。
- `mmc 0`：整块 eMMC。
- 不要使用 `mmc 0:3`，那只暴露某个分区。
- 命令持续运行、不返回提示符是正常现象。
- 读取期间不要按 Ctrl+C、断电或拔 USB。

如果提示 USB 初始化失败，不能继续备份。若新板不支持 UMS，需要另行准备匹配的启动环境，不能直接照此操作。

## 六、Windows 确认 UMS 磁盘

关闭 RKDevTool，在 PowerShell 中执行：

```powershell
Get-Disk | Select-Object Number,FriendlyName,BusType,Size,OperationalStatus,PartitionStyle
```

本次曾识别为：

```text
Number:            2
FriendlyName:      Linux UMS disk 0
BusType:           USB
Size:              31474057216
OperationalStatus: Online
PartitionStyle:    GPT
```

磁盘编号会变化，每次重新连接都要核对。Linux 分区没有 Windows 盘符，“此电脑”看不到它是正常现象。

查看磁盘管理：`Win + R`，输入 `diskmgmt.msc`。

> Windows 提示“初始化磁盘”“格式化”“扫描并修复”时，一律取消。UMS 不保证硬件只读，此时电脑访问的就是母板实际 eMMC。

## 七、导出母板完整镜像

以管理员身份运行 HDD Raw Copy Tool，选择：

| 项目          | 设置                              |
| ------------- | --------------------------------- |
| Source / 源   | 母板 `Linux UMS disk 0`，核对容量 |
| Target / 目标 | FILE / 镜像文件                   |
| 文件格式      | RAW `.img`                        |
| 保存路径示例  | `D:\固件\鲁班猫\mother-emmc.img`  |

确认方向：

```text
母板物理磁盘 → 电脑镜像文件
```

点击开始，等待完成。不要选择电脑的 WD SSD、TOSHIBA 硬盘等本地磁盘作为错误目标。

检查日志是否有 `Read error`、`Bad sector`、`Skipped sector` 或其他 I/O 错误。工具可能跳过坏扇区后继续，因此进度 100% 不等于镜像无错误。

## 八、验证镜像

### 1. 检查大小

```powershell
(Get-Item "D:\Lubancat_Backup\mother-emmc.img").Length
```

本次完整母板镜像预期：

```text
31474057216
```

### 2. 检查 rootfs 文件系统标识

本次分区布局：

| 分区   | 起始 LBA  | 大小         |
| ------ | ---------:| ------------:|
| uboot  | `0x4000`  | 8MiB         |
| boot   | `0x8000`  | 128MiB       |
| rootfs | `0x48000` | 其余主要空间 |

以下检查仅适用于上述布局的完整 RAW 磁盘镜像。其他分区布局必须先重新解析 GPT。

```powershell
$path = "D:\Lubancat_Backup\mother-emmc.img"
$f = [System.IO.File]::OpenRead($path)
try {
    $offset = [long]0x48000 * 512 + 1024 + 56
    if ($f.Length -lt ($offset + 2)) { throw "文件过小" }
    [void]$f.Seek($offset, [System.IO.SeekOrigin]::Begin)
    $a = $f.ReadByte()
    $b = $f.ReadByte()
    "rootfs 标识：{0:X2} {1:X2}" -f $a, $b
}
finally {
    $f.Dispose()
}
```

正常 ext 文件系统标识为 `53 EF`。如果是 `CC CC` 或其他异常值，先停止恢复并排查。

`53 EF` 只是初步检查，不代表整个文件系统完整。还应只读检查镜像中的：

```text
/home/cat/gcv5_service/
/home/cat/gcv5_service/venv/
/etc/systemd/system/gcv5.service
/etc/systemd/system/multi-user.target.wants/gcv5.service
boot 分区的内核、boot.scr、设备树及 uEnv 配置
```

### 3. 保存 SHA256

```powershell
Get-FileHash "D:\Lubancat_Backup\mother-emmc.img" -Algorithm SHA256
```

记录结果。单次计算哈希只提供文件指纹，不证明与源盘完全一致；需要重复读取或恢复后读回对比。

## 九、退出母板 UMS

1. 确认备份完成，关闭工具。

2. Windows 安全弹出该 USB 存储（如果提供该选项）。

3. 串口按 Ctrl+C，返回 `=>`。

4. 如需正常启动母板：

   ```text
   reset
   ```

5. 恢复新板前，断开母板 USB。

## 十、烧录新板

### 1. 新板进入 UMS

通过调试串口进入新板 U-Boot：

```text
help ums
mmc list
```

确认新板支持 UMS，且 `mmc 0` 确为目标 eMMC 后：

```text
ums 0 mmc 0
```

在 Windows 用 `Get-Disk` 再次确认目标磁盘名称、编号及容量。目标实际容量必须不小于源镜像。

### 2. HDD Raw Copy Tool 反向写入

以管理员身份运行工具：

| 项目          | 设置                            |
| ------------- | ------------------------------- |
| Source / 源   | FILE，选择验证过的母板 RAW 镜像 |
| Target / 目标 | **新板** `Linux UMS disk 0`     |

确认方向：

```text
电脑镜像文件 → 新板整块 eMMC
```

点击开始，确认覆盖目标。等待完成并检查日志，无错误后再继续。

这一步不需要填写分区地址，也不需要再补烧 `extboot`。不是将 RAW 文件放入 RKDevTool 的“升级固件”页面。

## 十一、启动前读回校验

保持新板处于 UMS，不要先启动 Linux，以免启动过程改变磁盘内容。

再次使用工具，以新板磁盘为源，读取到另一个文件：

```text
D:\Lubancat_Backup\newboard-readback.img
```

目标容量与母板相同时，对比：

```powershell
Get-FileHash "D:\Lubancat_Backup\mother-emmc.img" -Algorithm SHA256
Get-FileHash "D:\Lubancat_Backup\newboard-readback.img" -Algorithm SHA256
```

哈希一致表示两份文件内容一致。若不一致，定位差异，不要忽略。

如果目标容量更大，整盘读回文件也会更大，必须只比较与源镜像等长的前部范围，不能直接比较两份全文件哈希。新盘额外空间利用、备份 GPT 位置调整及根分区扩容应在原始数据校验后另行处理。

## 十二、新板启动与配置验收

关闭工具、安全弹出设备，串口 Ctrl+C 退出 UMS，然后：

```text
reset
```

首次启动时避免与母板使用相同静态 IP 接入同一网络。克隆也会复制主机名、machine-id、SSH 主机密钥、GCV5 设备 ID 和应用密钥，需要按部署要求给新板配置独立身份。

进入 Linux 后检查：

```bash
uname -r
findmnt /
findmnt /boot
ls /home/cat/gcv5_service
systemctl is-enabled gcv5.service
systemctl status gcv5.service --no-pager
journalctl -u gcv5.service -b --no-pager
```

根据启用的功能验证显示、SPI、GPIO、CDC 和网页访问。最后做一次正常关机再上电测试，确认无需手工命令即可运行。

## 十三、本次镜像检查记录

已检查文件：

```text
D:\Packages\222222222222222222.img
```

已确认：

- 文件大小为 31,474,057,216 字节。
- GPT 分区表项 CRC 通过。
- boot、rootfs 均有正常 ext 文件系统标识。
- 存在 GCV5 程序、`.env`、venv、Lua 脚本和数据库文件。
- 存在 GCV5 service 和自启动项。
- boot 包含 `Image-5.10.209-rk3588`。
- `boot.scr` 头部 CRC 和数据 CRC 均通过。

仍需注意：

- 这不是完整文件系统检查，也尚未完成新板实机验收。
- 设备树链接存在，但目标文件内容尚未完整验证。
- `gcv5.service` 末尾仍有误写的独立 `EOF` 行，应删除该行。
- 默认启动目标为 `graphical.target`。若使用文档要求的纯 framebuffer 方案，应在新板按需执行 `sudo systemctl set-default multi-user.target`，下次启动生效。
- 项目目录中没有此前单独集成的 `GTB/` 模块；需要 GTB 功能时必须另行部署。
- 修正 service 后执行 `sudo systemctl daemon-reload`；重启服务会中断硬件任务，应在允许时操作。

## 十四、备份范围

本流程备份 eMMC 用户区，包含分区表、boot、rootfs、程序、库、文件权限、链接及用户区中已有启动数据。

不包含独立 eMMC boot0/boot1、RPMB、SPI Flash、OTP/eFuse 或其他外接存储。若启动依赖这些区域，需要单独确认。

镜像包含账号、密钥、令牌和业务数据，应妥善保存。

## 常见问题

| 现象                        | 处理                                         |
| --------------------------- | -------------------------------------------- |
| “此电脑”没有新盘符          | 用 Get-Disk 查看；Linux 分区没有盘符是正常的 |
| `Get-Disk` 没有 UMS 磁盘    | 检查 OTG 数据线、供电及 U-Boot UMS 输出      |
| 读取物理盘提示权限不足      | 以管理员身份运行工具                         |
| 镜像大小正确但 rootfs 是 CC | 不能用于恢复；检查读出链路与源设备           |
| 新板没有 U-Boot 或 ums 命令 | 不能直接使用本教程，需要另行准备兼容启动环境 |
| 文件系统正常但没有 GCV5     | 检查是否备份错板或错存储                     |
| 烧录后缺 DTB 或脚本格式错误 | 检查源镜像文件内容及新板读回结果，不盲目补烧 |
