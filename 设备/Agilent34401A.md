# Agilent34401A

## windows

安装ni-visa_26.5_online.exe
重启
打开NI MAX,右键 NI GPIOB-USB-HS "GPIOB0"
显示GPIB 地址
dmm = Agilent34401A('GPIB0::21::INSTR')

## debian

### 库编译

cat /etc/apt/sources.list

sudo tee /etc/apt/sources.list <<EOF
deb <http://deb.debian.org/debian/> bookworm main contrib non-free non-free-firmware
deb <http://deb.debian.org/debian-security/> bookworm-security main contrib non-free non-free-firmware
deb <http://deb.debian.org/debian/> bookworm-updates main contrib non-free non-free-firmware
EOF

sudo apt update
sudo apt install linux-gpib libgpib-dev python3-gpib
Debian -- 在 bullseye 中的 libgpiod-dev 软件包详细信息

### 源码编译

安装编译必要的依赖

sudo apt install build-essential autoconf automake libtool flex bison

下载源码包（以 4.3.6 版本为例）

wget <https://sourceforge.net/projects/linux-gpib/files/linux-gpib%20for%203.x.x%20and%202.6.x%20kernels/4.3.6/linux-gpib-4.3.6.tar.gz>
tar -zxvf linux-gpib-4.3.6.tar.gz
cd linux-gpib-4.3.6

配置并指定你系统的内核头文件路径进行编译

./configure --with-linuxdir=/usr/src/linux-headers-5.10.209-rk3588
make
sudo make install
