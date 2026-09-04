# temp.md

关键是 `/boot/rk-kernel.dtb`：它通常是当前实际加载的设备树链接。先确认它指向哪个文件，再替换对应的 `.dtb`。

```bash
ls -l /boot/rk-kernel.dtb
readlink -f /boot/rk-kernel.dtb
```

例如输出指向：

```text
/boot/dtb/rk3588-lubancat-5.dtb
```

那就说明应替换这个文件。

反编译现有 DTB：

```bash
sudo apt update
sudo apt install -y device-tree-compiler

cd /boot/dtb
sudo dtc -I dtb -O dts -o rk3588-lubancat-5.dts rk3588-lubancat-5.dtb
```

如果要直接修改后编译回 DTB：

```bash
sudo dtc -I dts -O dtb -o rk3588-lubancat-5-new.dtb rk3588-lubancat-5.dts
```

更推荐在内核源码中修改对应的 `.dts`，再用内核构建系统编译，因为源码设备树可能引用 `.dtsi`，单独用 `dtc` 编译不一定能处理所有包含关系：

```bash
cd ~/你的内核源码目录
make ARCH=arm64 rockchip/rk3588-lubancat-5.dtb
```

生成文件一般在：

```text
arch/arm64/boot/dts/rockchip/rk3588-lubancat-5.dtb
```

拿新编译的文件替换前，务必备份当前可启动版本：

```bash
sudo cp -a /boot/dtb/rk3588-lubancat-5.dtb \
  /boot/dtb/rk3588-lubancat-5.dtb.bak

sudo cp ~/你的内核源码目录/arch/arm64/boot/dts/rockchip/rk3588-lubancat-5.dtb \
  /boot/dtb/rk3588-lubancat-5.dtb

sync
sudo reboot
```

注意：

- 替换的文件名必须与 `readlink -f /boot/rk-kernel.dtb` 显示的目标一致；不要只看目录里哪个文件“像是”自己的板子。
- 如果 `/boot/rk-kernel.dtb` 不是软链接，而是实际文件，也建议同时备份并替换它：

```bash
sudo cp -a /boot/rk-kernel.dtb /boot/rk-kernel.dtb.bak
sudo cp 新编译的.dtb /boot/rk-kernel.dtb
```

- 若只是启用 GPIO、UART、I²C 等局部功能，优先考虑 `/boot/dtb/overlay/` 下的 `.dtbo` 覆盖层；它能减少修改主设备树的风险。
- 改错设备树可能会无法启动，因此保留 `.bak`，最好准备串口或一张可恢复的 SD 卡。官方 RK3588 文档也说明主设备树位于 `/boot/dtb`，实际选择由 `/boot/rk-kernel.dtb` 决定，并可通过覆盖层扩展。[鲁班猫设备树说明](https://doc.embedfire.com/linux/rk3588/quick_start/zh/latest/quick_start/device_tree/device_tree.html)
