![](images/fd11c4eeeda0cbf8098eecdf0ff75012c72f9085.jpg)

![](images/0b7e629b5082105113b5a97e6ac089fc56427881.jpg)

"lua_scripts/images/8.bmp"local USE_VESA = false

dsi = HalMipiDsiControl()
dsi.open_device()

-- Hardware Configuration
clk = USE_VESA and 420000 or 167000
h_active = 1080
v_active = 2400
h_sync = 4
h_bp = 36
h_fp = 8
v_sync = 2
v_bp = 14
v_fp = 48

flags = 2561
pixel_format = 0
lanes = 4

--local DSC_PPS = {0x11,0x00,0x00,0x89,0x30,0x80,0x0A,0x98,0x04,0xC4,0x00,0x08,0x02,0x62,0x02,0x62,0x02,0x00,0x02,0x32,0x00,0x20,0x00,0xC6,0x00,0x08,0x00,0x0C,0x0D,0xB7,0x0B,0x10,0x18,0x00,0x10,0xD0,0x03,0x0C,0x20,0x00,0x06,0x0B,0x0B,0x33,0x0E,0x1C,0x2A,0x38,0x46,0x54,0x62,0x69,0x70,0x77,0x79,0x7B,0x7D,0x7E,0x01,0x02,0x01,0x00,0x09,0x40,0x09,0xBE,0x19,0xFC,0x19,0xFA,0x19,0xF8,0x1A,0x38,0x1A,0x78,0x1A,0xB6,0x2A,0xB6,0x2A,0xF4,0x2A,0xF4,0x4B,0x34,0x63,0x74,0x00,0x00,0x00,0x00,0x00,0x00}
local DSC_PPS = {0x12,0x00,0x00,0xAC,0x30,0x80,0x0A,0x98,0x04,0xC4,0x00,0x0C,0x02,0x62,0x02,0x62,0x02,0x00,0x02,0x32,0x00,0x20,0x01,0x31,0x00,0x08,0x00,0x0C,0x08,0xBB,0x07,0x7B,0x18,0x00,0x10,0xF0,0x07,0x10,0x20,0x00,0x06,0x0F,0x0F,0x33,0x0E,0x1C,0x2A,0x38,0x46,0x54,0x62,0x69,0x70,0x77,0x79,0x7B,0x7D,0x7E,0x02,0x02,0x22,0x00,0x2A,0x40,0x2A,0xBE,0x3A,0xFC,0x3A,0xFA,0x3A,0xF8,0x3B,0x38,0x3B,0x78,0x3B,0xB6,0x4B,0xB6,0x4B,0xF4,0x4B,0xF4,0x6C,0x34,0x84,0x74,0x00,0x00,0x00,0x00,0x00,0x00}
local function verify_host_pps()
    local text = assert(dsi.get_pps_hex(), "Cannot read host PPS")
    local actual = {}
    for byte in string.gmatch(text, "%x%x") do
        actual[#actual + 1] = tonumber(byte, 16)
    end
    assert(#actual == 128, "Host PPS readback must contain 128 bytes")
    for i = 1, 128 do
        assert(actual[i] == (DSC_PPS[i] or 0),
        "Host PPS mismatch at byte " .. (i - 1))
    end
end

local function send_panel_pps()
    local command = {0x70}
    for i = 1, #DSC_PPS do command[#command + 1] = DSC_PPS[i] end
    assert(dsi.write_command(0x29, command), "Panel PPS write failed")
end

function config_timing()
    local timing = DisplayTiming(clk, h_active, v_active, h_sync, h_bp, h_fp,
                                 v_sync, v_bp, v_fp, flags, pixel_format, lanes)
    if USE_VESA then
        -- VESA: 420 MHz pixel clock, 876 Mbps per lane.
        assert(dsi.configure_display(timing, 1, 876000, DSC_PPS), "DSC configuration failed")
        verify_host_pps()
    else
        assert(dsi.configure_display(timing, 0, timing.calc_lane_rate()),
               "RGB configuration failed")
    end
end

function Init_code()
 --		CMD1

    dsi.write_command(0x29,{0xF0,0xaa,0x10})
    dsi.write_command(0x29,{0xF0,0xAA,0x12})
    
    dsi.write_command(0x29,{0xC7,0x00,0x78,0x43,0x5A,0x33,0x33}) --VDDI=08，AVDD=02，ELVDD=01
    dsi.write_command(0x29,{0xF7,0x10,0x10})
    dsi.write_command(0x29,{0x03,0x00})
    dsi.write_command(0x29,{0x35,0x00})
    dsi.write_command(0x29,{0x53,0x20})
    dsi.write_command(0x29,{0x51,0x0F,0xff})
    dsi.write_command(0x29,{0x59,0x01})
    dsi.write_command(0x29,{0x6C,0x00})-- 0= Frame rate-1

end
function power_off()
    print("Set_28_10")
    dsi.pause_stream()
    set_28_10()
    print("Epower off")
    power.set_en(6,0)
    power.set_voltage(7,0)
    power.set_en(7,0)
    delay(10)
    print("reset poff")
    dsi.set_reset(1,1)
    delay(100)
    dsi.set_reset(0,0)
    delay(100)
    print("avdd off")
    power.set_en(2,0)
    delay(10)
    print("dvddp off")
    power.set_en(1,0)
    delay(10)
    print("vci off")
    power.set_en(5,0)
    delay(10)
    print("iovcc off")
    power.set_en(4,0)
    delay(10)
    power.set_en(0,0)
    delay(10)
end
function power_set()
    power.set_voltage(6,USE_VESA and 4620 or 4600) --ELVDD
    power.set_current_limit(6, 1200)
    power.set_voltage(7,USE_VESA and 4650 or 4610) --ELVSS
    power.set_current_limit(7, 1200)
    power.set_voltage(4,1800) --VDD to IOVCC
    power.set_current_limit(4, 200)
    power.set_voltage(5,3000) --AVDD to VCI
    power.set_current_limit(5, 200)
    if USE_VESA then
        power.set_levelshift_voltage(1800) --IO
    else
        power.set_voltage(16,1800) --IO
    end
    power.set_voltage(2,USE_VESA and 7400 or 7500) --28PIN to AVDD
    power.set_current_limit(2, 200)
    power.set_voltage(3,4350) --27PIN to ELVSS
    power.set_current_limit(3, 1200)
    power.set_voltage(1,USE_VESA and 1450 or 1260) --26PIN to DVDDP
    power.set_current_limit(1, 200)
    power.enable_all_lim(1,1,1,1,1,1,1,1)
end
function power_on()
    power.set_en_all(0,0,0,0,1,0,0,0)
    delay(10)
    power.set_en_all(0,0,0,0,1,1,0,0)
    delay(10)
    power.set_en_all(1,1,0,0,1,1,0,0)
    delay(10)
--     Apower_on()
--     Epower_on()
end
function Apower_on()
    power.set_en_all(0,1,1,0,1,1,0,0)
end
function Epower_on()
    --    	power.set_en_all(0,1,1,0,1,1,1,0)
    power.set_en_all(0,1,1,0,1,1,1,1)

end
function Reset()
    print("Reset high")
    dsi.set_reset(1,1)
    delay(100)
    print("Reset low")
    dsi.set_reset(0,0)
    delay(20)
    print("Reset high")
    dsi.set_reset(1,1)
    delay(100)
end
function set_11()
--     Apower_on()
--     Epower_on()
--     delay(100)
    dsi.write_command(0x03,{0x11})
    Apower_on()
    delay(160)
end
function set_29()
    dsi.write_command(0x03,{0x29})
    delay(20)
    Epower_on()
    delay(20)
end
function set_28_10()
    dsi.write_command(0x03,{0x28})
    delay (10)
    dsi.write_command(0x03,{0x10})
    delay (5)
end
function disp_pic()
    --	假设 images 目录下有一张测试图片 (实际使用时请替换为真实路径)
    local test_image = USE_VESA and "8.bmp" or "3.bmp"
    --	调用注入的 gui 对象
    local res = gui.set_image(test_image)
end
function disp_gray255()
    gui.set_color(255, 255, 255)
end
function disp_gray128()
    gui.set_color(128, 128, 128)
end
function disp_gray64()
    gui.set_color(64, 64, 64)
end
function disp_vesa_pic()
    gui.display_bin("0.bin", 1220, 2712)
end
function disp_dsc()
    gui.display_bin("output_image.bin", h_active, v_active)
end
function read_id_status()
	a = dsi.read_command(0x06, 0x04, 3, 1)
	b = dsi.read_command(0x06, 0x0a, 1, 1)
	print(a,b)
end
function test_code()
    print("start timing set")
    config_timing()
    delay(100)
    print("start LP mode")
    dsi.enter_lp11()
    delay(100)
    dsi.set_reset(1,1)
    delay(100)
    print("start power set")
    power_set()
    print("start power on")
    power_on()
    -- 	print("start Epower on")
    --  	Epower_on()
    print("start Reset")
    Reset()
    print("start send init code")
    Init_code()
    print("start 11_Apower")
    read_id_status()
    set_11()
    read_id_status()
    print("start 29_Epower")
    set_29()
    read_id_status()
    if USE_VESA then
        verify_host_pps()
    else
        gui.set_color(255,0,0)
    end
    dsi.resume_stream()
    delay(200)
    print("start display on")
    if USE_VESA then
        print("start display dsc")
        disp_dsc()
        print("display dsc end")
    end
    --disp_gray64()

end

power_off()
breakpoint()
test_code()
breakpoint()
power_off()
