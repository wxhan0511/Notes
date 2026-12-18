参考YYG点屏代码_261010.md

## Slice 可以怎样划分

**DSC 的 slice 是把一帧图像按固定宽高划分成矩形块，每个 slice 可以独立编解码。** 需要区分 **DSC 标准允许的划分**和 **RK3588、屏幕实际支持的划分**。

1. Slice 可以怎样划分

通过 PPS 中的两个参数定义：

```text
slice_width   
每个 slice 的宽度，单位：像素
slice_height  
每个 slice 的高度，单位：行
```

Rockchip 指南 **第 11.1 节，PDF 第 19 页**明确强调：

> 单位为 slice/line。

即**一条图像扫描行横跨多少个 slice**。

指南写的是：

> DSC 可支持的slice/line数有 1、2、4、8 个，甚至更多

## 压缩比

- 压缩前：RGB888，**24 bit/像素**
- 压缩后：PPS 指定 **8 bit/像素**
- 压缩比：**24 ÷ 8 = 3**

1080×2400的图开VESA

- 压缩前：RGB888，**24 bit/像素**
- 压缩后：PPS 指定 **8 bit/像素**
- 压缩比：**24 ÷ 8 = 3**

所以在**分辨率、刷新率和 lane 数相同**的情况下，压缩后的像素数据带宽是原来的 **1/3**：

```lua
timing.calc_lane_rate() / 3
```

## SOC DSC

1220*2712 的图开VESA

1220对应slice_w = 610, slice_h = 12,正常点可以,RGB888,3字节一个像素

开vesa 3倍压缩后,PPS 指定 8 bit/像素

用RGB888,1字节一个像素,1220不能整除3无法实现

1. RGB888 输入与 MIPI 输出不是同一种数据

不开 DSC：

```text
RGB888 framebuffer      
↓
每像素发送 R、G、B，共 3 字节        
↓
屏幕接收 RGB888
```

开启 DSC：

```text
RGB888 framebuffer        
↓
SoC DSC 编码器        
↓
DSC 压缩码流        
↓
DSI 压缩像素流传输        
↓
屏幕 DSC 解码器        
↓
恢复 RGB 像素用于显示
```

DSI 传输也不要求所有负载都能被 3 整除

标准 DSI 为压缩像素流定义了专用数据类型：

| 传输内容                  | DSI Data Type |
| ------------------------- | ------------- |
| 普通 Packed RGB888 像素流 | `0x3E`        |
| Compressed Pixel Stream   | 0x0B          |

DSI 长包使用 **Word Count 表示负载字节数**。这里的 Word Count 不是“三字节 RGB 像素数量”。

所以 DSC 压缩数据的传输，不受普通 RGB888 的三字节像素分组方式约束。具体把多少个 chunk 放进一个包，由控制器配置和实现决定。

这是正常 DSC 链路的协议机制

## 自由帧率切换

5.0能做到自由帧率切换吗，通过插VFP实现
