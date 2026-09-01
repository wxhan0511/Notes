# DSC点屏

典型链路
App / Surface
      ↓
GPU / Display Engine
      ↓
Framebuffer
1220 × 2712
RGB888 / RGB565 / RGBA8888
      ↓
┌──────────────────────┐
│ Display Controller   │
│ / DPU / DRM          │
│                      │
│ CSC / Scaling        │
│ Pixel Format         │
│ DSC Encoder          │  ← 这里才做 DSC
└──────────────────────┘
      ↓
DSC bitstream
      ↓
MIPI DSI Host
      ↓
MIPI D-PHY
      ↓
Panel
      ↓
DSC Decoder
      ↓
Panel内部TCON/显示逻辑
      ↓
1220 × 2712

---------5.0点dsc----------------------------------------------------------------------
典型链路
App / Surface
      ↓
GPU / Display Engine
      ↓
┌──────────────────────┐
│ Display Controller   │
│ / DPU / DRM          │
│                      │
│ CSC / Scaling        │
│ Pixel Format         │
│ DSC Encoder          │  ← 这里才做 DSC
└──────────────────────┘
      ↓
这里直接输入是dsc图,去文件头,从这开始
Framebuffer
1220 × 2712
RGB888 / RGB565 / RGBA8888
      ↓
DSC bitstream
      ↓
MIPI DSI Host
      ↓
MIPI D-PHY
      ↓
Panel
      ↓
DSC Decoder
      ↓
Panel内部TCON/显示逻辑
      ↓
1220 × 2712

###

1、main_7278_vesa.lua 示例的 1080*2408 分辨率的 VESA dsc 送图，开启 VESA888 后，主机一行应该送 1080byte 数据，
设定是不是 H=360，V=2408,  (1080/3,3倍压缩)
开启 VESA101010 后，主机一行应该送 1080*10/8 = 1350byte 数据
设定是 H=450，V=2408 (1350/3)
2、但是我的情况不太一样，我这边 VESA 开启后，主机一行应该送 1220byte 数据，这里是不能被 3 整除的，而且此时一行有不能多送或者少送数据，所以如果还是按照 /3 的来设定 H_active 的话，我这边的需求还是无法满足的

## 实验

当前360(1080/3)×2648能点亮,RGB888

270用RGB666点
