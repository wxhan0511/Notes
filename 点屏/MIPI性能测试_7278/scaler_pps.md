惠科是支持vesa的,BOE不支持

在 `.53` 上核对了截图里的三个脚本。**要找 scaler 配置，看你选中的 `7278_hk_vesa_1080×2408.lua` 第 371～397 行**，搜索 `Sclar down` 就能定位（脚本里少写了一个 `e`）。

```
SSD_SEND(0x01,0xFF,0x29);  -- 第371行：选择寄存器页 0x29
SSD_SEND(0x01,0x01,0xEC);  -- 第372行：该页的 scaler control 写入 0xEC
```

- **使用 scaler：** `7278_hk_vesa_1080×2408.lua` 执行整段配置，对应 **1080×2408 输入 → 720×1600 面板**。第 371 行只是选页，不是开关。
- **旁路 scaler：** `7278_hk_native_switch_720x1600.lua` 第 **388～417** 行用 `--[=[ ... ]=]` 把同一段配置注释掉。它依赖**面板完整复位后默认旁路**，没有单独发一条“关闭 scaler”的命令。
- **查控制寄存器：** `7278_hk_native_switch_diag.lua` 第 **1149** 行用 `dump(0x01, 1, "29:01 scaler control")` 回读 **`0x29` 页的 `0x01` 寄存器**。

PPS code



 if cfg.use_vesa then
    SSD_SEND(0x01,0xFF,0x29);
    SSD_SEND(0x01,0x47,0x00);
    SSD_SEND(0x01,0xD9,0x03);
    SSD_SEND(0x01,0xDA,0x1E);
    SSD_SEND(0x01,0xDB,0x00);
    SSD_SEND(0x01,0xDC,0x00);
    SSD_SEND(0x01,0xDD,0x78);
    SSD_SEND(0x01,0xFF,0x29);
    SSD_SEND(0x01,0xD0,0x01);
    for block = 0, 5 do
        local payload = {0xD1 + block}
        for i = 1, 16 do payload[#payload + 1] = cfg.dsc.pps[block * 16 + i] end
        dsi.write_command(0x39, payload)
    end
    end![](images/8c520d41ff64a4e8c1e9d52e4dd897d1da2ec3ad.png)
