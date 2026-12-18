dsi = HalMipiDsiControl()
dsi.open_device()

-- Hardware Configuration
clk = 92000
h_active = 720
v_active = 1600
h_sync = 4
h_bp = 36
h_fp = 28
v_sync = 2
v_bp = 253
v_fp = 10
flags = 2561
pixel_format = 0
lanes = 4
mipi_protocol = "MIPI_DPHY_Video"

function config_timing()
	dsi.video_stop()
    print("config", clk, h_active, v_active, h_sync, h_bp, h_fp, v_sync, v_bp, v_fp, flags, pixel_format, lanes)
    timing = DisplayTiming(clk, h_active, v_active, h_sync, h_bp, h_fp, v_sync, v_bp, v_fp, flags, pixel_format, lanes)
    dsi.set_timing(timing)
    delay(100)
    dsi.video_start()
    delay(100)
    dsi.enter_lp11()
end

function power_off()
	power.set_en(0,0)
	power.set_en(1,0)
	power.set_en(2,0)
	power.set_en(3,0)
	power.set_en(4,0)
	power.set_en(5,0)
	power.set_en(6,0)
	power.set_en(7,0)
	delay(100)
end

function power_on()
	--power.set_en_all(0,0,0,0,0,0,0,0)
	config_timing()
	dsi.enter_lp11()
	dsi.set_reset(1,1)
	delay(1000)
	--[[
	power.select_lim_gear(0,1)
	power.set_current_limit(0,200)
	power.select_lim_gear(1,1)
	power.set_current_limit(1,200)
	power.select_lim_gear(2,1)
	power.set_current_limit(2,200)
	power.select_lim_gear(3,1)
	power.set_current_limit(3,200)
	power.select_lim_gear(4,1)
	power.set_current_limit(4,800)
	power.select_lim_gear(5,1)
	power.set_current_limit(5,800)
	power.select_lim_gear(6,1)
	power.set_current_limit(6,800)
	power.select_lim_gear(7,1)
	power.set_current_limit(7,800)
	--]]
	power.set_voltage(2,6000)
	power.set_voltage(3,6000)
	power.set_voltage(5,1800)
	power.set_voltage(1,1800)
	power.set_voltage(6,6000)
	power.set_voltage(7,6000)
	delay(50)
	
	power.set_en(1,1)--iovcc on
	power.set_en(5,1)--
	delay(10);
	power.set_en(2,1)--vsp on
	power.set_en(6,1)--
	delay(10)
	power.set_en(3,1)--vsn on
	power.set_en(7,1)--
	
	delay(100)
	dsi.set_reset(1,0)
	delay(100)
	dsi.set_reset(1,1)
	delay(100)
	
	--初始化code开始位置
	    --Tips:    SSD_LANE([0], [1])
    --        [0]    Lane Select:    1 - 1 Lane
    --                        2 - 2 Lane
    --                        3 - 3 Lane
    --                        4 - 4 Lane
    --        [1]    Lane Speed:    0 - Auto setting (Only for Non-burst mode)
    --                        x - User setting (Mbps per lane)

    --[[************************************************--]]        
    --LCDD (Peripheral) Setting        
     --[[************************************************--]]    


dsi.write_command(0x39,{0xFF, 0x55, 0xAA, 0x66})--CMD lockDisable
--*********Reload OFF******************--
dsi.write_command(0x39,{0xFF, 0x10})--CMD1
dsi.write_command(0x39,{0xFB, 0x00})--
dsi.write_command(0x39,{0xFF, 0x20})--CMD2P0
dsi.write_command(0x39,{0xFB, 0x00})--D0:RELOAD_CMD2P0(B0:0})
dsi.write_command(0x39,{0xFF, 0x21})--CMD2P1
dsi.write_command(0x39,{0xFB, 0x00})--D0:RELOAD_CMD2P1(B0:0})
dsi.write_command(0x39,{0xFF, 0x22})--CMD2P2
dsi.write_command(0x39,{0xFB, 0x00})--D0:RELOAD_CMD2P2(B0:0})
dsi.write_command(0x39,{0xFF, 0x23})--CMD2P3  
dsi.write_command(0x39,{0xFB, 0x00})--D0:RELOAD_CMD2P3(B0:0})
dsi.write_command(0x39,{0xFF, 0x24})--CMD2P4
dsi.write_command(0x39,{0xFB, 0x00})--D0:RELOAD_CMD2P4(B0:0})
dsi.write_command(0x39,{0xFF, 0x25})--CMD2P5
dsi.write_command(0x39,{0xFB, 0x00})--D0:RELOAD_CMD2P5(B0:0})
dsi.write_command(0x39,{0xFF, 0x27})--CMD2P7
dsi.write_command(0x39,{0xFB, 0x00})--D0:RELOAD_CMD2P7(B0:0})
dsi.write_command(0x39,{0xFF, 0x26})--CMD2P6
dsi.write_command(0x39,{0xFB, 0x00})--D0:RELOAD_CMD2P6(B0:0})
dsi.write_command(0x39,{0xFF, 0x28})--CMD2P8
dsi.write_command(0x39,{0xFB, 0x00})--D0:RELOAD_CMD2P8(B0:0})
dsi.write_command(0x39,{0xFF, 0x29})--CMD2P9
dsi.write_command(0x39,{0xFB, 0x00})--D0:RELOAD_CMD2P9(B0:0})
dsi.write_command(0x39,{0xFF, 0xA3})--CMD3PA
dsi.write_command(0x39,{0xFB, 0x00})--D0:RELOAD_CMD3PA(B0:0})
dsi.write_command(0x39,{0xFF, 0xB3})--CMD3PB
dsi.write_command(0x39,{0xFB, 0x00})--D0:RELOAD_CMD3PB(B0:0})

--*********Pon and Poff******************--
dsi.write_command(0x39,{0xFF, 0x22})--CMD2P2
dsi.write_command(0x39,{0x0B, 0x56})--D0:PON_SP_F4(B7:6})D0:PON_SP_F3(B5:4})D0:PON_SP_F2(B3:2})D0:PON_SP_F1(B1:0})
dsi.write_command(0x39,{0x0C, 0x01})--D0:PON_SP_F5(B1:0})
dsi.write_command(0x39,{0x0D, 0x22})--D0:POFF_SP_F2(B5:4})D0:POFF_SP_F1(B1:0})

dsi.write_command(0x39,{0xFF, 0x28})--CMD2P8
dsi.write_command(0x39,{0xE2, 0x00})--D0:FTE_SEL(B4:0})
dsi.write_command(0x39,{0xE4, 0x07})--D0:LEDPWM_SEL(B4:0})
--[[
--TRIM DVDD
dsi.write_command(0x39,{0xFF,0xB3})
dsi.write_command(0x39,{0x5D,0x14})--调节D2D_LF_V2I_BIAS_D<4:0>

dsi.write_command(0x39,{0xFF,0x26})--CMD2P6
dsi.write_command(0x39,{0x5E,0x20})--调节D2D_LF_PLLREF_TP_VREF_AD_A<6:0>  1
dsi.write_command(0x39,{0x66,0x08})--调节D2D_LF_V2I_TP_BIAS_A<3:0>  3

dsi.write_command(0x39,{0xFF,0x26})
dsi.write_command(0x39,{0x60,0x12})--调节D2D_LF_PLLREF_TP_COARSE_OFFSET_A  2
dsi.write_command(0x39,{0x64,0x3F})--D2D_LF_PLLREF_TP_FINE_OFFSET_A<6:0>
--]]

--********TCON********--
--********resultion********--
dsi.write_command(0x39,{0xFF, 0x22})--CMD2P2
dsi.write_command(0x39,{0x05, 0x00})--D0:PON_BK_F(B6:4})D0:PON_GIP_F(B2:0})
dsi.write_command(0x39,{0x08, 0x00})--D0:POFF_BK_F(B6:4})D0:POFF_GIP_F(B2:0})

--********TP Mode********--
dsi.write_command(0x39,{0xFF, 0x22})--CMD2P2
dsi.write_command(0x39,{0xE4, 0x03})--D0:TP_SCAN_MODE(B1:0})  03

dsi.write_command(0x39,{0xFF, 0x28})--CMD2P8
dsi.write_command(0x39,{0x01,0x1A}) -- L01 = VDC01 ( VGL（ADD） )
dsi.write_command(0x39,{0x02,0x1A}) -- L02 = VDC01 ( VGL（ADD） )
dsi.write_command(0x39,{0x03,0x1E}) -- L03 = GCHL01 ( TPE )
dsi.write_command(0x39,{0x04,0x1E}) -- L04 = GCHL01 ( TPE )
dsi.write_command(0x39,{0x05,0x1A}) -- L05 = VDC01 ( VGL )
dsi.write_command(0x39,{0x06,0x1A}) -- L06 = VDC01 ( VGL )
dsi.write_command(0x39,{0x07,0x1A}) -- L07 = VDC01 ( VGL )
dsi.write_command(0x39,{0x08,0x1F}) -- L08 = GCHL02 ( RESET )
dsi.write_command(0x39,{0x09,0x1F}) -- L09 = GCHL02 ( RESET )                                                                                                                                                     
dsi.write_command(0x39,{0x0A, 0x0C})--D0:CGOUT_SEL_L10(B5:0}) --L10=GCK02_P1
dsi.write_command(0x39,{0x0B, 0x0D})--D0:CGOUT_SEL_L11(B5:0}) --L11=GCK02_P2
dsi.write_command(0x39,{0x0C, 0x0E})--D0:CGOUT_SEL_L12(B5:0}) --L12=GCK02_P3
dsi.write_command(0x39,{0x0D, 0x0F})--D0:CGOUT_SEL_L13(B5:0}) --L13=GCK02_P4
dsi.write_command(0x39,{0x0E, 0x14})--D0:CGOUT_SEL_L14(B5:0}) --L14=GCK04_P1
dsi.write_command(0x39,{0x0F, 0x15})--D0:CGOUT_SEL_L15(B5:0}) --L15=GCK04_P2
dsi.write_command(0x39,{0x10, 0x16})--D0:CGOUT_SEL_L16(B5:0}) --L16=GCK04_P3
dsi.write_command(0x39,{0x11, 0x17})--D0:CGOUT_SEL_L17(B5:0}) --L17=GCK04_P4
dsi.write_command(0x39,{0x12, 0x03})--D0:CGOUT_SEL_L18(B5:0}) --L18=STVR2:STV04
dsi.write_command(0x39,{0x13, 0x01})--D0:CGOUT_SEL_L19(B5:0}) --L19=STVR1:STV02
dsi.write_command(0x39,{0x14, 0x25})--D0:CGOUT_SEL_L20(B5:0}) --L20=Hiz
dsi.write_command(0x39,{0x15, 0x25})--D0:CGOUT_SEL_L21(B5:0}) --L21=Hiz
dsi.write_command(0x39,{0x16, 0x25})--D0:CGOUT_SEL_L22(B5:0}) --L22=Hiz


dsi.write_command(0x39,{0x17,0x1A}) -- R01 = VDC01 ( VGL（ADD） )
dsi.write_command(0x39,{0x18,0x1A}) -- R02 = VDC01 ( VGL（ADD） )
dsi.write_command(0x39,{0x19,0x1E}) -- R03 = GCHL01 ( TPE )
dsi.write_command(0x39,{0x1A,0x1E}) -- R04 = GCHL01 ( TPE )
dsi.write_command(0x39,{0x1B,0x1A}) -- R05 = VDC01 ( VGL )
dsi.write_command(0x39,{0x1C,0x1A}) -- R06 = VDC01 ( VGL )
dsi.write_command(0x39,{0x1D,0x1A}) -- R07 = VDC01 ( VGL )
dsi.write_command(0x39,{0x1E,0x1F}) -- R08 = GCHL02 ( RESET )
dsi.write_command(0x39,{0x1F,0x1F}) -- R09 = GCHL02 ( RESET )
dsi.write_command(0x39,{0x20, 0x08})--D0:CGOUT_SEL_R10(B5:0}) --R10=GCK01_P1
dsi.write_command(0x39,{0x21, 0x09})--D0:CGOUT_SEL_R11(B5:0}) --R11=GCK01_P2
dsi.write_command(0x39,{0x22, 0x0A})--D0:CGOUT_SEL_R12(B5:0}) --R12=GCK01_P3
dsi.write_command(0x39,{0x23, 0x0B})--D0:CGOUT_SEL_R13(B5:0}) --R13=GCK01_P4
dsi.write_command(0x39,{0x24, 0x10})--D0:CGOUT_SEL_R14(B5:0}) --R14=GCK03_P1
dsi.write_command(0x39,{0x25, 0x11})--D0:CGOUT_SEL_R15(B5:0}) --R15=GCK03_P2
dsi.write_command(0x39,{0x26, 0x12})--D0:CGOUT_SEL_R16(B5:0}) --R16=GCK03_P3
dsi.write_command(0x39,{0x27, 0X13})--D0:CGOUT_SEL_R17(B5:0}) --R17=GCK03_P4
dsi.write_command(0x39,{0x28, 0x02})--D0:CGOUT_SEL_R18(B5:0}) --R18=STVL2:STV03
dsi.write_command(0x39,{0x29, 0x00})--D0:CGOUT_SEL_R19(B5:0}) --R19=STV1L:STV01
dsi.write_command(0x39,{0x2A, 0x25})--D0:CGOUT_SEL_R20(B5:0})  --R20=HIZ
dsi.write_command(0x39,{0x2B, 0x25})--D0:CGOUT_SEL_R21(B5:0}) --R21=HIZ
dsi.write_command(0x39,{0x2D, 0x25})--D0:CGOUT_SEL_R22(B5:0}) --R22=HIZ


dsi.write_command(0x39,{0xFF, 0x21})--CMD2P1
dsi.write_command(0x39,{0x01, 0x30})--CLR1_FP_LEN[2:0]/CLR1_FP_RISE[4:0];
dsi.write_command(0x39,{0x02, 0x30})--CLR2_FP_LEN[2:0]/CLR2_FP_RISE[4:0];

dsi.write_command(0x39,{0x2E, 0x01})--D0:QCLK(B2:0})
dsi.write_command(0x39,{0x88, 0x85})--D0:GCK1_EQT1_F(B6:4})D0:GCK1_EQT1_R(B2:0})
dsi.write_command(0x39,{0x89, 0x05})--D0:GCK1_EQT2_F(B6:4})D0:GCK1_EQT2_R(B2:0})
dsi.write_command(0x39,{0x8A, 0x05})--D0:GCK1_EQT3_F(B6:4})D0:GCK1_EQT3_R(B2:0})
dsi.write_command(0x39,{0x94, 0x05})--D0:GCK2_EQT1_F(B6:4})D0:GCK2_EQT1_R(B2:0})
dsi.write_command(0x39,{0x95, 0x05})--D0:GCK2_EQT2_F(B6:4})D0:GCK2_EQT2_R(B2:0})
dsi.write_command(0x39,{0x96, 0x05})--D0:GCK2_EQT3_F(B6:4})D0:GCK2_EQT3_R(B2:0})
dsi.write_command(0x39,{0xA0, 0x85})--D0:GCK3_EQT1_F(B6:4})D0:GCK3_EQT1_R(B2:0})
dsi.write_command(0x39,{0xA1, 0x05})--D0:GCK3_EQT2_F(B6:4})D0:GCK3_EQT2_R(B2:0})
dsi.write_command(0x39,{0xA2, 0x05})--D0:GCK3_EQT3_F(B6:4})D0:GCK3_EQT3_R(B2:0})
dsi.write_command(0x39,{0xAC, 0x85})--D0:GCK4_EQT1_F(B6:4})D0:GCK4_EQT1_R(B2:0})
dsi.write_command(0x39,{0xAD, 0x05})--D0:GCK4_EQT2_F(B6:4})D0:GCK4_EQT2_R(B2:0})
dsi.write_command(0x39,{0xAE, 0x05})--D0:GCK4_EQT3_F(B6:4})D0:GCK4_EQT3_R(B2:0})
 
dsi.write_command(0x39,{0x2F, 0x55})--GCK1/2/3/4_NONOVERLAP[1:0];

dsi.write_command(0x39,{0xFF, 0x21})--CMD2P1
dsi.write_command(0x39,{0x45, 0xFF})--D0:CLR1/2/3/4_EN(B7:4})D0:STV1/2/3/4_EN(B3:0})

dsi.write_command(0x39,{0x46, 0x07})--D0:STV1_ACT_ST(B5:4})D0:STV1_LEN(B3:0})
dsi.write_command(0x39,{0x47, 0x0F})--D0:STV1_FW_RISE(B6:0})
dsi.write_command(0x39,{0x48, 0x00})--D0:STV1_BW_RISE(B6:0})
dsi.write_command(0x39,{0x4B, 0x00})--D0:STV1_ACT_ST(B7:4})D0:STV1_FALL_CLK_A(B3:2})D0:STV1_RISE_CLK_A(B1:0})

dsi.write_command(0x39,{0x4C, 0x07})--D0:STV2_ACT_ST(B5:4)D0:STV2_LEN(B3:0})
dsi.write_command(0x39,{0x4D, 0x0E})--D0:STV2_FW_RISE(B6:0})
dsi.write_command(0x39,{0x4E, 0x00})--D0:STV2_BW_RISE(B6:0})
dsi.write_command(0x39,{0x51, 0x00})--D0:STV2_ACT_ST(B7:4})D0:STV2_FALL_CLK_A(B3:2})D0:STV2_RISE_CLK_A(B1:0})

dsi.write_command(0x39,{0x52, 0x07})--D0:STV3_ACT_ED(B7:6})D0:STV3_LEN(B3:0})
dsi.write_command(0x39,{0x53, 0x0D})--D0:STV3_FW_RISE(B6:0})
dsi.write_command(0x39,{0x54, 0x00})--D0:STV3_BW_RISE(B6:0})
dsi.write_command(0x39,{0x57, 0x00})--D0:STV3_ACT_ST(B7:4})D0:STV3_FALL_CLK_A(B3:2})D0:STV3_RISE_CLK_A(B1:0})

dsi.write_command(0x39,{0x58, 0x07})--D0:STV4_ACT_ED(B7:6})D0:STV4_LEN(B3:0})
dsi.write_command(0x39,{0x59, 0x0C})--D0:STV4_FW_RISE(B6:0})
dsi.write_command(0x39,{0x5A, 0x00})--D0:STV4_BW_RISE(B6:0})
dsi.write_command(0x39,{0x5D, 0x00})--D0:STV4_ACT_ST(B7:4})D0:STV4_FALL_CLK_A(B3:2})D0:STV4_RISE_CLK_A(B1:0})

dsi.write_command(0x39,{0x08, 0x0F})--D0:CLR_PON_TGL_EN;

dsi.write_command(0x39,{0x5E, 0x7A})--D0:CLR1_ACT_ED(B7:6})D0:CLR1_LEN(B3:0})
dsi.write_command(0x39,{0x5F, 0x17})--D0:CLR1_FW_RISE(B6:0})
dsi.write_command(0x39,{0x60, 0x0D})--D0:CLR1_BW_RISE(B6:0})
dsi.write_command(0x39,{0x63, 0x00})--D0:CLR1_ACT_ST(B7:4})D0:CLR1_FALL_CLK[9:8];CLR1_RISE_CLK[9:8]

dsi.write_command(0x39,{0x64, 0x7A})--D0:CLR2_ACT_ED(B7:6})D0:CLR2_LEN(B3:0})
dsi.write_command(0x39,{0x65, 0x17})--D0:CLR2_FW_RISE(B6:0})
dsi.write_command(0x39,{0x66, 0x0E})--D0:CLR2_BW_RISE(B6:0})
dsi.write_command(0x39,{0x69, 0x00})--D0:CLR2_ACT_ST(B3:0})D0:CLR2_FALL_CLK[9:8];CLR2_RISE_CLK[9:8]

dsi.write_command(0x39,{0x6A, 0x84})--D0:CLR3_ACT_ED(B7:6})D0:CLR3_LEN(B3:0})
dsi.write_command(0x39,{0x6B, 0x27})--D0:CLR3_FW_RISE(B6:0})
dsi.write_command(0x39,{0x6C, 0x11})--D0:CLR3_BW_RISE(B6:0})
dsi.write_command(0x39,{0x6F, 0x20})--D0:CLR3_ACT_ST(B3:0})D0:CLR3_FALL_CLK[9:8];CLR3_RISE_CLK[9:8]

dsi.write_command(0x39,{0x70, 0x84})--D0:CLR4_ACT_ED(B7:6})D0:CLR3_LEN(B3:0})
dsi.write_command(0x39,{0x71, 0x60})--D0:CLR4_FW_RISE(B6:0})
dsi.write_command(0x39,{0x72, 0x12})--D0:CLR4_BW_RISE(B6:0})
dsi.write_command(0x39,{0x75, 0x20})--D0:CLR4_ACT_ST(B3:0})D0:CLR4_FALL_CLK[9:8];CLR4_RISE_CLK[9:8]

dsi.write_command(0x39,{0x76, 0x00})--D0:STV1_ABPOFF_LEVEL(B7:6})D0:STV1_TPS_LEVEL(B5:4})D0:STV1_POFF_LEVEL(B3:2})D0:STV1_PON_LEVEL(B1:1})
dsi.write_command(0x39,{0x77, 0x00})--D0:STV2_ABPOFF_LEVEL(B7:6})D0:STV2_TPS_LEVEL(B5:4})D0:STV2_POFF_LEVEL(B3:2})D0:STV2_PON_LEVEL(B1:1})
dsi.write_command(0x39,{0x78, 0x00})--D0:STV3_ABPOFF_LEVEL(B7:6})D0:STV1_TPS_LEVEL(B5:4})D0:STV1_POFF_LEVEL(B3:2})D0:STV1_PON_LEVEL(B1:1})
dsi.write_command(0x39,{0x79, 0x00})--D0:STV4_ABPOFF_LEVEL(B7:6})D0:STV2_TPS_LEVEL(B5:4})D0:STV2_POFF_LEVEL(B3:2})D0:STV2_PON_LEVEL(B1:1})
dsi.write_command(0x39,{0x7A, 0x00})--D0:CLR1_ABPOFF_LEVEL(B7:6})D0:CLR1_TPS_LEVEL(B5:4})D0:CLR1_POFF_LEVEL(B3:2})D0:CLR1_PON_LEVEL(B1:1})
dsi.write_command(0x39,{0x7B, 0x74})--D0:CLR2_ABPOFF_LEVEL(B7:6})D0:CLR2_TPS_LEVEL(B5:4})D0:CLR2_POFF_LEVEL(B3:2})D0:CLR2_PON_LEVEL(B1:1})
dsi.write_command(0x39,{0x7C, 0x00})--D0:CLR3_ABPOFF_LEVEL(B7:6})D0:CLR1_TPS_LEVEL(B5:4})D0:CLR1_POFF_LEVEL(B3:2})D0:CLR1_PON_LEVEL(B1:1})
dsi.write_command(0x39,{0x7D, 0x74})--D0:CLR4_ABPOFF_LEVEL(B7:6})D0:CLR2_TPS_LEVEL(B5:4})D0:CLR2_POFF_LEVEL(B3:2})D0:CLR2_PON_LEVEL(B1:1})

dsi.write_command(0x39,{0xAF, 0x42})--D0:GCK1_ABOFF_LEVEL(B7:6})D0:GCK1_TPS_LEVEL(B5:4})D0:GCK1_PON_LEVEL(B2:2})D0:GCK1_POFF_LEVEL(B1:0})
dsi.write_command(0x39,{0xB0, 0x42})--D0:GCK2_ABOFF_LEVEL(B7:6})D0:GCK2_TPS_LEVEL(B5:4})D0:GCK2_PON_LEVEL(B2:2})D0:GCK2_POFF_LEVEL(B1:0})
dsi.write_command(0x39,{0xB1, 0x70})--D0:GCK3_ABOFF_LEVEL(B7:6})D0:GCK3_TPS_LEVEL(B5:4})D0:GCK3_PON_LEVEL(B2:2})D0:GCK3_POFF_LEVEL(B1:0})
dsi.write_command(0x39,{0xB2, 0x70})--D0:GCK4_ABOFF_LEVEL(B7:6})D0:GCK4_TPS_LEVEL(B5:4})D0:GCK4_PON_LEVEL(B2:2})D0:GCK4_POFF_LEVEL(B1:0})

dsi.write_command(0x39,{0x7E, 0x0F})--D0:GD_GCK_CNT_VS_RST_OPT(B7:7})D0:TP_T3_GCK_FIX(B6:6})D0:GCK4_EN(B3:3})D0:GCK3_EN(B2:2})D0:GCK2_EN(B1:1})D0:GCK1_EN(B0:0})
dsi.write_command(0x39,{0x7F, 0x25})--D0:GCK1_PHASE(B5:4})D0:GCK1_LEN(B3:0})
dsi.write_command(0x39,{0x80, 0x0D})--D0:GCK1_FW_RISE(B5:0})
dsi.write_command(0x39,{0x81, 0x00})--D0:GCK1_BW_RISE(B5:0})
dsi.write_command(0x39,{0x82, 0x71})--D0:GCK1_ACT_ED(B7:6})D0:GCK1_ACT_ST(B5:4})D0:GCK1_INTERVAL(B2:0})
dsi.write_command(0x39,{0x83, 0x05})--D0:GCK1_REST(B5:0})
dsi.write_command(0x39,{0x86, 0x00})--D0:GCK1_ACT_ST(B7:4})GCK1_FALL_CLK_A[9:8]/GCK1_RISE_CLK_A[9:8]
dsi.write_command(0x39,{0x87, 0x00})--D0:GCK1_FP_DUMMY(B5:0})
dsi.write_command(0x39,{0x22, 0x00})--D0:GCK1_BW_FP_DUMMY(B5:0})

dsi.write_command(0x39,{0x8B, 0x25})--D0:GCK2_PHASE(B5:4})D0:GCK2_LEN(B3:0})
dsi.write_command(0x39,{0x8C, 0x0C})--D0:GCK2_FW_RISE(B5:0}) 
dsi.write_command(0x39,{0x8D, 0x00})--D0:GCK2_BW_RISE(B5:0})
dsi.write_command(0x39,{0x8E, 0x71})--D0:GCK2_ACT_ED(B7:6})D0:GCK2_ACT_ST(B5:4})D0:GCK2_INTERVAL(B2:0})
dsi.write_command(0x39,{0x8F, 0x05})--D0:GCK2_REST(B5:0})
dsi.write_command(0x39,{0x92, 0x00})--D0:GCK2_ACT_ST(B7:4})GCK2_FALL_CLK_A[9:8]/GCK2_RISE_CLK_A[9:8]
dsi.write_command(0x39,{0x93, 0x01})--D0:GCK2_FP_DUMMY(B5:0})
dsi.write_command(0x39,{0x23, 0x00})--D0:GCK2_BW_FP_DUMMY(B5:0})

dsi.write_command(0x39,{0x97, 0x25})--D0:GCK3_PHASE(B5:4})D0:GCK3_LEN(B3:0})
dsi.write_command(0x39,{0x98, 0x05})--D0:GCK3_FW_RISE(B5:0})
dsi.write_command(0x39,{0x99, 0x0C})--D0:GCK3_BW_RISE(B5:0})
dsi.write_command(0x39,{0x9A, 0x71})--D0:GCK3_ACT_ED(B7:6})D0:GCK3_ACT_ED(B7:6})D0:GCK3_INTERVAL(B2:0})
dsi.write_command(0x39,{0x9B, 0x05})--D0:GCK3_REST(B5:0})
dsi.write_command(0x39,{0x9E, 0x00})--D0:GCK3_ACT_ST(B7:4})GCK3_FALL_CLK_A[9:8]/GCK3_RISE_CLK_A[9:8]
dsi.write_command(0x39,{0x9F, 0x08})--D0:GCK3_FP_DUMMY(B5:0})
dsi.write_command(0x39,{0x24, 0x00})--D0:GCK3_BW_FP_DUMMY(B5:0})

dsi.write_command(0x39,{0xA3, 0x25})--D0:GCK4_PHASE(B5:4})D0:GCK4_LEN(B3:0})
dsi.write_command(0x39,{0xA4, 0x04})--D0:GCK4_FW_RISE(B5:0})
dsi.write_command(0x39,{0xA5, 0x00})--D0:GCK4_BW_RISE(B5:0})
dsi.write_command(0x39,{0xA6, 0x71})--D0:GCK4_ACT_ED(B7:6})D0:GCK4_ACT_ED(B7:6})D0:GCK4_INTERVAL(B2:0})
dsi.write_command(0x39,{0xA7, 0x05})--D0:GCK4_REST(B5:0})
dsi.write_command(0x39,{0xAA, 0x00})--D0:GCK4_ACT_ST(B7:4})GCK4_FALL_CLK_A[9:8]/GCK4_RISE_CLK_A[9:8]
dsi.write_command(0x39,{0xAB, 0x09})--D0:GCK4_FP_DUMMY(B5:0})
dsi.write_command(0x39,{0x25, 0x00})--D0:GCK4_BW_FP_DUMMY(B5:0})

dsi.write_command(0x39,{0xFF, 0x21})--CMD2P1
dsi.write_command(0x39,{0x49, 0x07})--D0:STV1_RISE_CLK_A(B7:0})
dsi.write_command(0x39,{0x4A, 0x8C})--D0:STV1_FALL_CLK_A(B7:0})
dsi.write_command(0x39,{0x4F, 0x07})--D0:STV2_RISE_CLK_A(B7:0})
dsi.write_command(0x39,{0x50, 0x8C})--D0:STV2_FALL_CLK_A(B7:0})
dsi.write_command(0x39,{0x55, 0x07})--D0:STV3_RISE_CLK_A(B7:0})
dsi.write_command(0x39,{0x56, 0x8C})--D0:STV3_FALL_CLK_A(B7:0})
dsi.write_command(0x39,{0x5B, 0x07})--D0:STV4_RISE_CLK_A(B7:0})
dsi.write_command(0x39,{0x5C, 0x8C})--D0:STV4_FALL_CLK_A(B7:0})

dsi.write_command(0x39,{0x61, 0x07})--D0:CLR1_RISE_CLK(B7:0})
dsi.write_command(0x39,{0x62, 0x8C})--D0:CLR1_FALL_CLK(B7:0})
dsi.write_command(0x39,{0x67, 0x07})--D0:CLR2_RISE_CLK(B7:0})
dsi.write_command(0x39,{0x68, 0x8C})--D0:CLR2_FALL_CLK(B7:0})
dsi.write_command(0x39,{0x6D, 0x70})--D0:CLR3_RISE_CLK(B7:0})
dsi.write_command(0x39,{0x6E, 0x20})--D0:CLR3_FALL_CLK(B7:0})
dsi.write_command(0x39,{0x73, 0x70})--D0:CLR4_RISE_CLK(B7:0})
dsi.write_command(0x39,{0x74, 0x20})--D0:CLR4_FALL_CLK(B7:0})

dsi.write_command(0x39,{0xFF, 0x21})--CMD2P1
dsi.write_command(0x39,{0x84, 0x08})--D0:GCK1_RISE_CLK_A(B7:0})
dsi.write_command(0x39,{0x85, 0x94})--D0:GCK1_FALL_CLK_A(B7:0})
dsi.write_command(0x39,{0x90, 0x08})--D0:GCK2_RISE_CLK_A(B7:0})
dsi.write_command(0x39,{0x91, 0x94})--D0:GCK2_FALL_CLK_A(B7:0})
dsi.write_command(0x39,{0x9C, 0x08})--D0:GCK3_RISE_CLK_A(B7:0})
dsi.write_command(0x39,{0x9D, 0x94})--D0:GCK3_FALL_CLK_A(B7:0})
dsi.write_command(0x39,{0xA8, 0x08})--D0:GCK4_RISE_CLK_A(B7:0})
dsi.write_command(0x39,{0xA9, 0x94})--D0:GCK4_FALL_CLK_A(B7:0})

dsi.write_command(0x39,{0xFF, 0x21})--CMD2P1
dsi.write_command(0x39,{0x29, 0x02})--PON_LV_F4~6;
dsi.write_command(0x39,{0x2A, 0x00})--PON_LV_F4~6;
dsi.write_command(0x39,{0x2B, 0x02})--PON_LV_F4~6;

--VDC
dsi.write_command(0x39,{0xC2,0x80}) -- EN: VDC1; ACT_ED = POFF 1st Frame; ACT_ST = PON 4th Frame
dsi.write_command(0x39,{0xC6,0x42}) -- VDC1 APO = VGH01; TPS = VGL; ACT_POL = L active; PON = VGL; POFF = VGL
dsi.write_command(0x39,{0x29,0x00}) -- VDC1 PON_LEVEL: F3 = VGL, F4 = VGL, F5 = VGL, F6 = VGL
dsi.write_command(0x39,{0x18,0x04}) --  VDC1_Porch_Level = VGL

--GCHL01&GCHL02
dsi.write_command(0x39,{0xFF,0x25})--CMD2P5                
dsi.write_command(0x39,{0xD1,0x91}) -- EN : GCHL1; FW Rise Position = Last VBP 18th Line
dsi.write_command(0x39,{0xD2,0x61}) -- FW Fall Position : GCHL1 =  10th VFP
dsi.write_command(0x39,{0xD5,0x91}) -- EN : GCHL2; FW Rise Position = Last VBP 18th Line
dsi.write_command(0x39,{0xD6,0x61}) -- FW Fall Position : GCHL2 =  10th VFP
dsi.write_command(0x39,{0xDA,0x58}) -- GCHL1: APO = VGH01; TPS = VGH; ACT POL = L active; PON = VGL; POFF = VGL
dsi.write_command(0x39,{0xDB,0x48}) -- GCHL2: APO = VGH01; TPS = VGH; ACT POL = L active; PON = VGL; POFF = VGL
dsi.write_command(0x39,{0xDC,0x22}) -- GCHL1: ACT_ST = PON 4th Frame; GCHL2: ACT_ST = PON 4th Frame
dsi.write_command(0x39,{0xD9,0x00}) -- GCHL1: ACT_ED = POFF 1st Frame; GCHL2:  ACT_ED = POFF 1st Frame 00

--********Power********--
dsi.write_command(0x39,{0xFF, 0x28})--CMD2P8
dsi.write_command(0x39,{0x3D, 0x54})--D0:VGH_AD_TN_DP(B6:0})
dsi.write_command(0x39,{0x3E, 0x54})--D0:VGH_AD_TN_TP(B6:0})
dsi.write_command(0x39,{0x3F, 0x37})--D0:VGL_AD_TN_DP(B6:0})
dsi.write_command(0x39,{0x40, 0x37})--D0:VGL_AD_TN_TP(B6:0})

dsi.write_command(0x39,{0x4D, 0x81})--D0:VGH_CLAMP_EN_H(B7:7})D0:VGHO2VGH_EN_H(B5:5})D0:VGH_SR_EN_H(B4:4})D0:VGH_BT(B2:0})

dsi.write_command(0x39,{0x5A, 0x89})--D0:VREG_VGMP_AD_TN(B7:0})
dsi.write_command(0x39,{0x5B, 0x89})--D0:VREG_VGMN_AD_TN(B7:0})
dsi.write_command(0x39,{0x61, 0x00})--VREG_VCOM_AD_TL_BW[8]/VREG_VCOM_AD_TL_FW[8]/VREG_VCOM_AD_TH_BW[8]/VREG_VCOM_AD_TH_FW[8]/VREG_VCOM_AD_TN_BW[8]/VREG_VCOM_AD_TN_FW[8]
dsi.write_command(0x39,{0x62, 0x55})--D0:VREG_VCOM_AD_TN_FW(B7:0})
dsi.write_command(0x39,{0x63, 0x55})--D0:VREG_VCOM_AD_TN_BW(B7:0})

dsi.write_command(0x39,{0xFF,0xB3})
dsi.write_command(0x39,{0xF8,0xAA})
dsi.write_command(0x39,{0xC5,0xa5})

--********Source********--
dsi.write_command(0x39,{0xFF, 0x20})--CMD2P0
dsi.write_command(0x39,{0x25, 0x22})--D0:SD_PWROFF_LEVEL(B5:4})D0:SD_PWRON_LEVEL(B1:0})
dsi.write_command(0x39,{0xA4, 0x00})--D0:SOE_WIDTH_POS_A(B3:2})D0:SOE_START_POS_A(B0:0})
dsi.write_command(0x39,{0xA5, 0x24})--D0:SOE_START_POS_A(B7:0})
dsi.write_command(0x39,{0xA6, 0x4A})--D0:SOE_WIDTH_POS_A(B7:0})
dsi.write_command(0x39,{0xA8, 0x00})--D0:SOE_WIDTH_NEG_A(B3:2})D0:SOE_START_NEG_A(B0:0})
dsi.write_command(0x39,{0xA9, 0x24})--D0:SOE_START_NEG_A(B7:0})
dsi.write_command(0x39,{0xAA, 0x4A})--D0:SOE_WIDTH_NEG_A(B7:0})

--********Bist Mode********--
dsi.write_command(0x39,{ 0xFF, 0x23})--CMD2P3
dsi.write_command(0x39,{ 0x5A, 0x00})--D0:FRAME_CYCLE(B6:4})D0:BIST_EN(B0:0})
dsi.write_command(0x39,{ 0x58, 0xFF})--D0:BIST_PATTERN_SEL(B7:0})
dsi.write_command(0x39,{ 0x59, 0xFF})--D0:BIST_PATTERN_SEL(B7:0})
--

--*********Frame detection*********--
dsi.write_command(0x39,{0xFF, 0x25})--CMD2P5
dsi.write_command(0x39,{0x55, 0x08})--D0:PWR_60HZ_PORCH_MAX(B7:0})
dsi.write_command(0x39,{0x56, 0xA4})--D0:PWR_60HZ_PORCH_MAX(B7:0})
dsi.write_command(0x39,{0x57, 0x04})--D0:PWR_60HZ_PORCH_MIN(B7:0})
dsi.write_command(0x39,{0x58, 0x80})--D0:PWR_60HZ_PORCH_MIN(B7:0})

--********V mode 60Hz+TP4ms********--(60Hz/1ms)
dsi.write_command(0x39,{0xFF, 0x25})--CMD2P5
dsi.write_command(0x39,{0x87, 0x00})--D0:RTNA_A_V(B1:0})
dsi.write_command(0x39,{0x88, 0x95})--D0:RTNA_A_V(B7:0})
dsi.write_command(0x39,{0x89, 0x00})--D0:RTNB_A_V(B1:0})
dsi.write_command(0x39,{0x8A, 0x95})--D0:RTNB_A_V(B7:0})
dsi.write_command(0x39,{0x77, 0x00})--D0:VBP_A_V(B0:0})
dsi.write_command(0x39,{0x78, 0x28})--D0:VBP_A_V(B7:0})
dsi.write_command(0x39,{0x79, 0x01})--D0:VFP_A_V(B3:0})
dsi.write_command(0x39,{0x7A, 0x2C})--D0:VFP_A_V(B7:0})
dsi.write_command(0x39,{0xB4, 0x00})--D0:RTNC_A_V(B1:0})
dsi.write_command(0x39,{0xB5, 0x95})--D0:RTNC_A_V(B7:0})
dsi.write_command(0x39,{0x97, 0x08})--D0:VS_DELAY_A_V(B7:0})

--********TPS********--
dsi.write_command(0x39,{0xFF, 0x22})--CMD2P2
dsi.write_command(0x39,{0x20, 0x00})--D0:TP_PRE_V_A(B7:0})
dsi.write_command(0x39,{0x21, 0x00})--D0:TP_PRE_V_A(B1:0})
dsi.write_command(0x39,{0x25, 0x20})--D0:TSVD1_V_S_A(B7:0})
dsi.write_command(0x39,{0x26, 0x00})--D0:TSVD1_V_S_A(B3:0})
dsi.write_command(0x39,{0x27, 0x10})--D0:TSVD1_V_W_A(B7:0})
dsi.write_command(0x39,{0x28, 0x00})--D0:TSVD1_V_W_A(B3:0})
dsi.write_command(0x39,{0x29, 0x20})--D0:TPS1_V_S_A(B7:0})
dsi.write_command(0x39,{0x2A, 0x00})--D0:TPS1_V_S_A(B3:0})
dsi.write_command(0x39,{0x2B, 0xA0})--D0:TPS1_V_W_A(B7:0})
dsi.write_command(0x39,{0x2D, 0x00})--D0:TPS1_V_W_A(B3:0})


--********BOR********--
--dsi.write_command(0x39,{0xFF, 0x28})--CMD2P8
--dsi.write_command(0x39,{0x7D, 0x1F})--D0:ABDET_EN(B4:4})D0:AVEE_DET_EN_H(B2:2})D0:AVDD_DET_EN_H(B1:1})D0:VDDI_DET_EN_H(B0:0})

--long H
dsi.write_command(0x39,{0xFF,0x22})--CMD2PAGE2
dsi.write_command(0x39,{0x76,0x00})--TP_FCNT_A[2:0]
dsi.write_command(0x39,{0x01,0x06})--DISP_LN[11:8]
dsi.write_command(0x39,{0x02,0x40})--DISP_LN[7:0]

dsi.write_command(0x39,{0x24,0x20})--MCLK_RATIO_H_A[5:0]
dsi.write_command(0x39,{0x1D,0x00})--LINE_SHIFTP_A[7:0]
dsi.write_command(0x39,{0x1E,0x00})--LINE_SHIFTN_A[7:0]
dsi.write_command(0x39,{0x6F,0x90})--TP_DSP_A[7:0]  1600/11=145.45
dsi.write_command(0x39,{0x70,0x00})--TP_DSP_A[11:8]
dsi.write_command(0x39,{0x71,0x10})--TP_T0_A[3:0]
dsi.write_command(0x39,{0x72,0x72})--TP_T1_A[7:0]=TPS time=(T1-1)*MCLK   MCLK=32*4/OSC
dsi.write_command(0x39,{0x73,0x00})--TP_T1_A[9:8]
dsi.write_command(0x39,{0x74,0x01})--TP_T2_A[1:0]
dsi.write_command(0x39,{0x75,0x05})--TP_T3_A[4:0]
dsi.write_command(0x39,{0x77,0x0A})--TP_TERM_CNT_A[7:0]  坑数

dsi.write_command(0x39,{0x4F,0x01})--TSVD1_H_S_A[7:0]
dsi.write_command(0x39,{0x50,0x00})--TSVD1_H_S_A[11:8]
dsi.write_command(0x39,{0x51,0x01})--TSVD2_H_S_A[7:0]
dsi.write_command(0x39,{0x52,0x00})--TSVD2_H_S_A[11:8]
dsi.write_command(0x39,{0x53,0x01})--TSVD3_H_S_A[7:0]
dsi.write_command(0x39,{0x54,0x00})--TSVD3_H_S_A[11:8]
dsi.write_command(0x39,{0x55,0x01})--TSVD4_H_S_A[7:0]
dsi.write_command(0x39,{0x56,0x00})--TSVD4_H_S_A[11:8]
dsi.write_command(0x39,{0x57,0x01})--TSVD5_H_S_A[7:0]
dsi.write_command(0x39,{0x58,0x00})--TSVD5_H_S_A[11:8]
dsi.write_command(0x39,{0x59,0x01})--TSVD6_H_S_A[7:0]
dsi.write_command(0x39,{0x5A,0x00})--TSVD6_H_S_A[11:8]
dsi.write_command(0x39,{0x5B,0x01})--TSVD7_H_S_A[7:0]
dsi.write_command(0x39,{0x5C,0x00})--TSVD7_H_S_A[11:8]
dsi.write_command(0x39,{0x5D,0x01})--TSVD8_H_S_A[7:0]
dsi.write_command(0x39,{0x5E,0x00})--TSVD8_H_S_A[11:8]
dsi.write_command(0x39,{0x5F,0x08})--TSVD1_H_W_A[7:0]
dsi.write_command(0x39,{0x60,0x00})--TSVD1_H_W_A[11:8]
dsi.write_command(0x39,{0x61,0x08})--TSVD2_H_W_A[7:0]
dsi.write_command(0x39,{0x62,0x00})--TSVD2_H_W_A[11:8]
dsi.write_command(0x39,{0x63,0x08})--TSVD3_H_W_A[7:0]
dsi.write_command(0x39,{0x64,0x00})--TSVD3_H_W_A[11:8]
dsi.write_command(0x39,{0x65,0x08})--TSVD4_H_W_A[7:0]
dsi.write_command(0x39,{0x66,0x00})--TSVD4_H_W_A[11:8]
dsi.write_command(0x39,{0x67,0x08})--TSVD5_H_W_A[7:0]
dsi.write_command(0x39,{0x68,0x00})--TSVD5_H_W_A[11:8]
dsi.write_command(0x39,{0x69,0x08})--TSVD6_H_W_A[7:0]
dsi.write_command(0x39,{0x6A,0x00})--TSVD6_H_W_A[11:8]
dsi.write_command(0x39,{0x6B,0x08})--TSVD7_H_W_A[7:0]
dsi.write_command(0x39,{0x6C,0x00})--TSVD7_H_W_A[11:8]
dsi.write_command(0x39,{0x6D,0x08})--TSVD8_H_W_A[7:0]
dsi.write_command(0x39,{0x6E,0x00})--TSVD8_H_W_A[11:8]
dsi.write_command(0x39,{0x7A,0x01})--TSHD_H_S_A[7:0]
dsi.write_command(0x39,{0x7B,0x08})--TSHD_H_W_A[7:0]
dsi.write_command(0x39,{0x79,0x00})--TSHD_H_W_A[11:8]
dsi.write_command(0x39,{0x47,0x01})--TSVD1_H_ACT_A[7:0]
dsi.write_command(0x39,{0x48,0x0B})--TSVD2_H_ACT_A[7:0]
dsi.write_command(0x39,{0x49,0x15})--TSVD3_H_ACT_A[7:0]
dsi.write_command(0x39,{0x4A,0x1F})--TSVD4_H_ACT_A[7:0]
dsi.write_command(0x39,{0x4B,0x29})--TSVD5_H_ACT_A[7:0]
dsi.write_command(0x39,{0x4C,0x33})--TSVD6_H_ACT_A[7:0]
dsi.write_command(0x39,{0x4D,0x3D})--TSVD7_H_ACT_A[7:0]
dsi.write_command(0x39,{0x4E,0x47})--TSVD8_H_ACT_A[7:0]

dsi.write_command(0x39,{0xFF,0x25})--CMD2PAGE0
dsi.write_command(0x39,{0x8F,0x00})--RTNA_A_H[9:8]
dsi.write_command(0x39,{0x90,0x6D})--RTNA_A_H[7:0]
dsi.write_command(0x39,{0x91,0x00})--RTNA_A_H[9:8]
dsi.write_command(0x39,{0x92,0x6D})--RTNA_A_H[7:0]
dsi.write_command(0x39,{0x7F,0x00})--VBP_A_H[15:8]
dsi.write_command(0x39,{0x80,0x18})--VBP_A_H[7:0]
dsi.write_command(0x39,{0x81,0x00})--VFP_A_H[15:8]
dsi.write_command(0x39,{0x82,0x18})--VFP_A_H[7:0]
dsi.write_command(0x39,{0x99,0x3B})--VS_DELAY_A_H[7:0]


--TCON工具V19    7278 Hmode   TPS_Time=128.2us  OSC=145.0Mhz  TP OSC=55.0Mhz   DP FRAME RATE=144.0hz  VSA=2 VBP=42 VFP=33  GCK length=5  ADV Rescan=3  DPCLK Shift=5.0‰
dsi.write_command(0x39,{0xFF, 0x28})--CMD2P8
dsi.write_command(0x39,{0xBF, 0x05})--D0:OSC_FRC_DP_SEL2(B3:2})D0:OSC_FRC_DP_SEL1(B1:0})
--DPCLK
dsi.write_command(0x39,{0xFF,0x20})
dsi.write_command(0x39,{0xE0,0x00,0x30})--OSC_TRIM_EN_A
dsi.write_command(0x39,{0xE1,0x00,0x0A,0x00,0x64,0x23,0x7A,0x00,0x30})
dsi.write_command(0x39,{0xE2,0x00,0x0A,0x00,0x64,0x23,0x7A,0x00,0x30})

--TPCLK
dsi.write_command(0x39,{0x03,0x00,0x30})--TP_OSCTRIM_NOR_A=1
dsi.write_command(0x39,{0x04,0x00,0x01,0x00,0x64,0x0F,0x02,0x00,0x0F})
dsi.write_command(0x39,{0x05,0x00,0x01,0x00,0x64,0x0F,0x02,0x00,0x0F})

dsi.write_command(0x39,{0xFF,0x21})    
dsi.write_command(0x39,{0x49,0x05})    --STV1_RISE_CLK_A
dsi.write_command(0x39,{0x4F,0x05})    --STV2_RISE_CLK_A
dsi.write_command(0x39,{0x55,0x05})    --STV3_RISE_CLK_A
dsi.write_command(0x39,{0x5B,0x05})    --STV4_RISE_CLK_A
dsi.write_command(0x39,{0x61,0x05})    --CLR1_RISE_CLK
dsi.write_command(0x39,{0x67,0x05})    --CLR2_RISE_CLK
dsi.write_command(0x39,{0x6D,0x05})    --CLR3_RISE_CLK
dsi.write_command(0x39,{0x73,0x05})    --CLR4_RISE_CLK
dsi.write_command(0x39,{0x84,0x05})    --GCK1_RISE_CLK_A
dsi.write_command(0x39,{0x90,0x05})    --GCK2_RISE_CLK_A
dsi.write_command(0x39,{0x9C,0x05})    --GCK3_RISE_CLK_A
dsi.write_command(0x39,{0xA8,0x05})    --GCK4_RISE_CLK_A
dsi.write_command(0x39,{0x4A,0x58})    --STV1_FALL_CLK_A
dsi.write_command(0x39,{0x50,0x58})    --STV2_FALL_CLK_A
dsi.write_command(0x39,{0x56,0x58})    --STV3_FALL_CLK_A
dsi.write_command(0x39,{0x5C,0x58})    --STV4_FALL_CLK_A
dsi.write_command(0x39,{0x62,0x58})    --CLR1_FALL_CLK
dsi.write_command(0x39,{0x68,0x58})    --CLR2_FALL_CLK
dsi.write_command(0x39,{0x6E,0x58})    --CLR3_FALL_CLK
dsi.write_command(0x39,{0x74,0x58})    --CLR4_FALL_CLK
dsi.write_command(0x39,{0x85,0x58})    --GCK1_FALL_CLK_A
dsi.write_command(0x39,{0x91,0x58})    --GCK2_FALL_CLK_A
dsi.write_command(0x39,{0x9D,0x58})    --GCK3_FALL_CLK_A
dsi.write_command(0x39,{0xA9,0x58})    --GCK4_FALL_CLK_A
dsi.write_command(0x39,{0x4B,0x20})    --STV1_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x51,0x20})    --STV2_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x57,0x20})    --STV3_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x5D,0x20})    --STV4_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x63,0x20})    --CLR1_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x69,0x20})    --CLR2_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x6F,0x20})    --CLR3_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x75,0x20})    --CLR4_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x86,0x20})    --GCK1_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x92,0x20})    --GCK2_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x9E,0x20})    --GCK3_FALL_CLK_A__9_8
dsi.write_command(0x39,{0xAA,0x20})    --GCK4_FALL_CLK_A__9_8


--7278 Scaler down代码, VSYNC=2  VBP=42  VFP=33
dsi.write_command(0x39,{0xFF,0x29})
dsi.write_command(0x39,{0x01,0xEC})--scal_dynamic_en=1, scal_clamp_input_en=1, scal_en=1
dsi.write_command(0x39,{0x02,0x38})--scal_ratio_h_i[7:0]  1080
dsi.write_command(0x39,{0x03,0xD0})--scal_ratio_h_o[7:0]  720
dsi.write_command(0x39,{0x04,0xE9})--scal_cubic_en=1,scal_ratio_v_o[10:8],scal_ratio_v_i[11:8]
dsi.write_command(0x39,{0x05,0x68})--scal_ratio_v_i[7:0]  2408
dsi.write_command(0x39,{0x06,0x40})--scal_ratio_v_o[7:0]  1600
dsi.write_command(0x39,{0x07,0xC0})
dsi.write_command(0x39,{0x08,0x00})
dsi.write_command(0x39,{0x09,0x11})--scal_Sin_X_Sout_INV_MSB[2:0],scal_Tin_X_Tout_INV_MSB[2:0]
dsi.write_command(0x39,{0x0A,0x80})--scal_Tin_X_Tout_INV_LSB[15:8]
dsi.write_command(0x39,{0x0B,0x00})--scal_Tin_X_Tout_INV_LSB[7:0]
dsi.write_command(0x39,{0x0C,0x81})--scal_Sin_X_Sout_INV_LSB[15:8]
dsi.write_command(0x39,{0x0D,0x48})--scal_Sin_X_Sout_INV_LSB[7:0]
dsi.write_command(0x39,{0x0E,0x00})--scal_Init_V_Phase_X_Sout_INV_MSB[2:0],scal_Init_H_Phase_X_Tout_INV_MSB[2:0]
dsi.write_command(0x39,{0x0F,0x20})--scal_Init_H_Phase_X_Tout_INV_LSB[15:8]
dsi.write_command(0x39,{0x10,0x00})--scal_Init_H_Phase_X_Tout_INV_LSB[7:0]
dsi.write_command(0x39,{0x11,0x20})--scal_Init_V_Phase_X_Tout_INV_LSB[15:8]
dsi.write_command(0x39,{0x12,0x52})--scal_Init_V_Phase_X_Tout_INV_LSB[7:0]
dsi.write_command(0x39,{0x13,0x06})--v_ratio[11:8]
dsi.write_command(0x39,{0x14,0x05})--v_ratio[7:0]   =（scal_ratio_v_i/scal_ratio_v_o)*1024
dsi.write_command(0x39,{0x15,0x82})--scal_rtn_mipi[10:8]
dsi.write_command(0x39,{0x16,0x3D})--scal_rtn_mipi[7:0]  =外频行时间*V_i分辨率2408/v_o分辨率1600*OSC*1024*1024
dsi.write_command(0x39,{0x17,0x02})--v_ratio_inv[9:8]
dsi.write_command(0x39,{0x18,0xA8})--v_ratio_inv[7:0] =（scal_ratio_v_O/scal_ratio_v_I)*1024
dsi.write_command(0x39,{0x1B,0x04})--h_res_mipi[10:8]
dsi.write_command(0x39,{0x1C,0x38})--h_res_mipi[7:0]



--120MHZ配置 start

--7278 Scaler down代码, VSYNC=2  VBP=42  VFP=33
dsi.write_command(0x39,{0xFF,0x29})
dsi.write_command(0x39,{0x01,0xEC})--scal_dynamic_en=1, scal_clamp_input_en=1, scal_en=1
dsi.write_command(0x39,{0x02,0x38})--scal_ratio_h_i[7:0]
dsi.write_command(0x39,{0x03,0xD0})--scal_ratio_h_o[7:0]
dsi.write_command(0x39,{0x04,0xE9})--scal_cubic_en=1,scal_ratio_v_o[10:8],scal_ratio_v_i[11:8]
dsi.write_command(0x39,{0x05,0x68})--scal_ratio_v_i[7:0]
dsi.write_command(0x39,{0x06,0x40})--scal_ratio_v_o[7:0]
dsi.write_command(0x39,{0x07,0xC0})
dsi.write_command(0x39,{0x08,0x00})
dsi.write_command(0x39,{0x09,0x11})--scal_Sin_X_Sout_INV_MSB[2:0],scal_Tin_X_Tout_INV_MSB[2:0]
dsi.write_command(0x39,{0x0A,0x80})--scal_Tin_X_Tout_INV_LSB[15:8]
dsi.write_command(0x39,{0x0B,0x00})--scal_Tin_X_Tout_INV_LSB[7:0]
dsi.write_command(0x39,{0x0C,0x81})--scal_Sin_X_Sout_INV_LSB[15:8]
dsi.write_command(0x39,{0x0D,0x48})--scal_Sin_X_Sout_INV_LSB[7:0]
dsi.write_command(0x39,{0x0E,0x00})--scal_Init_V_Phase_X_Sout_INV_MSB[2:0],scal_Init_H_Phase_X_Tout_INV_MSB[2:0]
dsi.write_command(0x39,{0x0F,0x20})--scal_Init_H_Phase_X_Tout_INV_LSB[15:8]
dsi.write_command(0x39,{0x10,0x00})--scal_Init_H_Phase_X_Tout_INV_LSB[7:0]
dsi.write_command(0x39,{0x11,0x20})--scal_Init_V_Phase_X_Tout_INV_LSB[15:8]
dsi.write_command(0x39,{0x12,0x52})--scal_Init_V_Phase_X_Tout_INV_LSB[7:0]
dsi.write_command(0x39,{0x13,0x06})--v_ratio[11:8]
dsi.write_command(0x39,{0x14,0x05})--v_ratio[7:0]
dsi.write_command(0x39,{0x15,0x82})--scal_rtn_mipi[10:8]
dsi.write_command(0x39,{0x16,0x11})--scal_rtn_mipi[7:0]
dsi.write_command(0x39,{0x17,0x02})--v_ratio_inv[9:8]
dsi.write_command(0x39,{0x18,0xA8})--v_ratio_inv[7:0]
dsi.write_command(0x39,{0x1B,0x04})--h_res_mipi[10:8]
dsi.write_command(0x39,{0x1C,0x38})--h_res_mipi[7:0]

dsi.write_command(0x39,{0xFF,0x22})--CMD2PAGE2    
dsi.write_command(0x39,{0x76,0x00})--TP_FCNT_A[2:0]    
dsi.write_command(0x39,{0x01,0x06})--DISP_LN[11:8]    
dsi.write_command(0x39,{0x02,0x40})--DISP_LN[7:0]    
dsi.write_command(0x39,{0x24,0x20})--MCLK_RATIO_H_A[5:0]    
dsi.write_command(0x39,{0x1D,0x00})--LINE_SHIFTP_A[7:0]    
dsi.write_command(0x39,{0x1E,0x00})--LINE_SHIFTN_A[7:0]    
dsi.write_command(0x39,{0x6F,0x91})--TP_DSP_A[7:0]    
dsi.write_command(0x39,{0x70,0x00})--TP_DSP_A[11:8]    
dsi.write_command(0x39,{0x71,0x10})--TP_T0_A[3:0]    
dsi.write_command(0x39,{0x72,0x73})--TP_T1_A[7:0]    
dsi.write_command(0x39,{0x73,0x00})--TP_T1_A[9:8]    
dsi.write_command(0x39,{0x74,0x01})--TP_T2_A[1:0]    
dsi.write_command(0x39,{0x75,0x05})--TP_T3_A[4:0]    
dsi.write_command(0x39,{0x77,0x0A})--TP_TERM_CNT_A[7:0]    
dsi.write_command(0x39,{0x4F,0x01})--TSVD1_H_S_A[7:0]    
dsi.write_command(0x39,{0x50,0x00})--TSVD1_H_S_A[11:8]    
dsi.write_command(0x39,{0x51,0x01})--TSVD2_H_S_A[7:0]    
dsi.write_command(0x39,{0x52,0x00})--TSVD2_H_S_A[11:8]    
dsi.write_command(0x39,{0x53,0x01})--TSVD3_H_S_A[7:0]    
dsi.write_command(0x39,{0x54,0x00})--TSVD3_H_S_A[11:8]    
dsi.write_command(0x39,{0x55,0x01})--TSVD4_H_S_A[7:0]    
dsi.write_command(0x39,{0x56,0x00})--TSVD4_H_S_A[11:8]    
dsi.write_command(0x39,{0x57,0x01})--TSVD5_H_S_A[7:0]    
dsi.write_command(0x39,{0x58,0x00})--TSVD5_H_S_A[11:8]    
dsi.write_command(0x39,{0x59,0x01})--TSVD6_H_S_A[7:0]    
dsi.write_command(0x39,{0x5A,0x00})--TSVD6_H_S_A[11:8]    
dsi.write_command(0x39,{0x5B,0x01})--TSVD7_H_S_A[7:0]    
dsi.write_command(0x39,{0x5C,0x00})--TSVD7_H_S_A[11:8]    
dsi.write_command(0x39,{0x5D,0x01})--TSVD8_H_S_A[7:0]    
dsi.write_command(0x39,{0x5E,0x00})--TSVD8_H_S_A[11:8]    
dsi.write_command(0x39,{0x5F,0x08})--TSVD1_H_W_A[7:0]    
dsi.write_command(0x39,{0x60,0x00})--TSVD1_H_W_A[11:8]    
dsi.write_command(0x39,{0x61,0x08})--TSVD2_H_W_A[7:0]    
dsi.write_command(0x39,{0x62,0x00})--TSVD2_H_W_A[11:8]    
dsi.write_command(0x39,{0x63,0x08})--TSVD3_H_W_A[7:0]    
dsi.write_command(0x39,{0x64,0x00})--TSVD3_H_W_A[11:8]    
dsi.write_command(0x39,{0x65,0x08})--TSVD4_H_W_A[7:0]    
dsi.write_command(0x39,{0x66,0x00})--TSVD4_H_W_A[11:8]    
dsi.write_command(0x39,{0x67,0x08})--TSVD5_H_W_A[7:0]    
dsi.write_command(0x39,{0x68,0x00})--TSVD5_H_W_A[11:8]    
dsi.write_command(0x39,{0x69,0x08})--TSVD6_H_W_A[7:0]    
dsi.write_command(0x39,{0x6A,0x00})--TSVD6_H_W_A[11:8]    
dsi.write_command(0x39,{0x6B,0x08})--TSVD7_H_W_A[7:0]    
dsi.write_command(0x39,{0x6C,0x00})--TSVD7_H_W_A[11:8]    
dsi.write_command(0x39,{0x6D,0x08})--TSVD8_H_W_A[7:0]    
dsi.write_command(0x39,{0x6E,0x00})--TSVD8_H_W_A[11:8]    
dsi.write_command(0x39,{0x7A,0x01})--TSHD_H_S_A[7:0]    
dsi.write_command(0x39,{0x7B,0x08})--TSHD_H_W_A[7:0]    
dsi.write_command(0x39,{0x79,0x00})--TSHD_H_W_A[11:8]    
dsi.write_command(0x39,{0x47,0x01})--TSVD1_H_ACT_A[7:0]    
dsi.write_command(0x39,{0x48,0x0B})--TSVD2_H_ACT_A[7:0]    
dsi.write_command(0x39,{0x49,0x15})--TSVD3_H_ACT_A[7:0]    
dsi.write_command(0x39,{0x4A,0x1F})--TSVD4_H_ACT_A[7:0]    
dsi.write_command(0x39,{0x4B,0x29})--TSVD5_H_ACT_A[7:0]    
dsi.write_command(0x39,{0x4C,0x33})--TSVD6_H_ACT_A[7:0]    
dsi.write_command(0x39,{0x4D,0x3D})--TSVD7_H_ACT_A[7:0]    
dsi.write_command(0x39,{0x4E,0x47})--TSVD8_H_ACT_A[7:0]    
    
    
dsi.write_command(0x39,{0xFF,0x25})--CMD2PAGE0    
dsi.write_command(0x39,{0x8F,0x00})--RTNA_A_H[9:8]    
dsi.write_command(0x39,{0x90,0x61})--RTNA_A_H[7:0]    
dsi.write_command(0x39,{0x91,0x00})--RTNA_A_H[9:8]    
dsi.write_command(0x39,{0x92,0x61})--RTNA_A_H[7:0]    
dsi.write_command(0x39,{0x7F,0x00})--VBP_A_H[15:8]    
dsi.write_command(0x39,{0x80,0x18})--VBP_A_H[7:0]    
dsi.write_command(0x39,{0x81,0x00})--VFP_A_H[15:8]    
dsi.write_command(0x39,{0x82,0x18})--VFP_A_H[7:0]    
dsi.write_command(0x39,{0x99,0x3B})--VS_DELAY_A_H[7:0]    
    
    
--TCON工具V19    7278 Hmode   TPS_Time=122.1us  OSC=120.0Mhz  TP OSC=55.0Mhz   DP FRAME RATE=144.0hz  VSA=2 VBP=42 VFP=33  GCK length=5  ADV Rescan=1  DPCLK Shift=5.0‰    
dsi.write_command(0x39,{0xFF,0x28})       
dsi.write_command(0x39,{0xBF,0x05})--DP_OSC切到145    
    
    
dsi.write_command(0x39,{0xFF,0x20})    
dsi.write_command(0x39,{0xE0,0x01,0x30})--OSCTRIM_NOR_A=1    --01 30
dsi.write_command(0x39,{0xE1,0x00,0x0A,0x00,0x64,0x20,0xBF,0x00,0x30})    
    
       
dsi.write_command(0x39,{0xFF,0x21})    
dsi.write_command(0x39,{0x49,0x05})    --STV1_RISE_CLK_A
dsi.write_command(0x39,{0x4F,0x05})    --STV2_RISE_CLK_A
dsi.write_command(0x39,{0x55,0x05})    --STV3_RISE_CLK_A
dsi.write_command(0x39,{0x5B,0x05})    --STV4_RISE_CLK_A
dsi.write_command(0x39,{0x61,0x05})    --CLR1_RISE_CLK
dsi.write_command(0x39,{0x67,0x05})    --CLR2_RISE_CLK
dsi.write_command(0x39,{0x6D,0x05})    --CLR3_RISE_CLK
dsi.write_command(0x39,{0x73,0x05})    --CLR4_RISE_CLK
dsi.write_command(0x39,{0x84,0x05})    --GCK1_RISE_CLK_A
dsi.write_command(0x39,{0x90,0x05})    --GCK2_RISE_CLK_A
dsi.write_command(0x39,{0x9C,0x05})    --GCK3_RISE_CLK_A
dsi.write_command(0x39,{0xA8,0x05})    --GCK4_RISE_CLK_A
dsi.write_command(0x39,{0x4A,0x4E})    --STV1_FALL_CLK_A
dsi.write_command(0x39,{0x50,0x4E})    --STV2_FALL_CLK_A
dsi.write_command(0x39,{0x56,0x4E})    --STV3_FALL_CLK_A
dsi.write_command(0x39,{0x5C,0x4E})    --STV4_FALL_CLK_A
dsi.write_command(0x39,{0x62,0x4E})    --CLR1_FALL_CLK
dsi.write_command(0x39,{0x68,0x4E})    --CLR2_FALL_CLK
dsi.write_command(0x39,{0x6E,0x4E})    --CLR3_FALL_CLK
dsi.write_command(0x39,{0x74,0x4E})    --CLR4_FALL_CLK
dsi.write_command(0x39,{0x85,0x4E})    --GCK1_FALL_CLK_A
dsi.write_command(0x39,{0x91,0x4E})    --GCK2_FALL_CLK_A
dsi.write_command(0x39,{0x9D,0x4E})    --GCK3_FALL_CLK_A
dsi.write_command(0x39,{0xA9,0x4E})    --GCK4_FALL_CLK_A
dsi.write_command(0x39,{0x4B,0x20})    --STV1_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x51,0x20})    --STV2_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x57,0x20})    --STV3_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x5D,0x20})    --STV4_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x63,0x20})    --CLR1_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x69,0x20})    --CLR2_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x6F,0x20})    --CLR3_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x75,0x20})    --CLR4_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x86,0x20})    --GCK1_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x92,0x20})    --GCK2_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x9E,0x20})    --GCK3_FALL_CLK_A__9_8
dsi.write_command(0x39,{0xAA,0x20})    --GCK4_FALL_CLK_A__9_8
dsi.write_command(0x39,{0xFF,0x25})    
dsi.write_command(0x39,{0x1D,0x05})    --CLR5_RISE_CLK_A
dsi.write_command(0x39,{0x23,0x05})    --CLR6_RISE_CLK_A
dsi.write_command(0x39,{0x29,0x05})    --CLR7_RISE_CLK_A
dsi.write_command(0x39,{0x30,0x05})    --CLR8_RISE_CLK_A
dsi.write_command(0x39,{0x1E,0x4E})    --CLR5_FALL_CLK_A
dsi.write_command(0x39,{0x24,0x4E})    --CLR6_FALL_CLK_A
dsi.write_command(0x39,{0x2A,0x4E})    --CLR7_FALL_CLK_A
dsi.write_command(0x39,{0x31,0x4E})    --CLR8_FALL_CLK_A
dsi.write_command(0x39,{0x1F,0x20})    --CLR5_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x25,0x20})    --CLR6_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x2B,0x20})    --CLR7_FALL_CLK_A__9_8
dsi.write_command(0x39,{0x32,0x20})    --CLR8_FALL_CLK_A__9_8

dsi.write_command(0x39,{0xFF,0xB3})--CMD3PB
dsi.write_command(0x39,{0x4F,0x74})--D2D_LF_PLL_DIV_B[7:0] (bit7:0})  #25

--/120MHZ end

--7278 VESA 代码
dsi.write_command(0x39,{0xFF,0x29})
dsi.write_command(0x39,{0x47,0x00})
dsi.write_command(0x39,{0xD9,0x03})
dsi.write_command(0x39,{0xDA,0x2D})--Vesa_half_line_num[7:0]
dsi.write_command(0x39,{0xDB,0x00})--Vesa_half_line_num_remainder[3:0]
dsi.write_command(0x39,{0xDC,0x00})--Vesa_group_width_remainder[1:0],Vesa_group_width_num[8]
dsi.write_command(0x39,{0xDD,0xB4})--Vesa_group_width_num[7:0]
 
dsi.write_command(0x39,{0xFF,0x29}) 
dsi.write_command(0x39,{0xD0,0x01}) 
dsi.write_command(0x39,{0xD1,0x11,0x00,0x00,0x89,0x30,0x80,0x09,0x68,0x04,0x38,0x00,0x08,0x02,0x1C,0x02,0x1C})
dsi.write_command(0x39,{0xD2,0x02,0x00,0x02,0x0E,0x00,0x20,0x00,0xBB,0x00,0x07,0x00,0x0C,0x0D,0xB7,0x0C,0xB7})
dsi.write_command(0x39,{0xD3,0x18,0x00,0x10,0xF0,0x03,0x0C,0x20,0x00,0x06,0x0B,0x0B,0x33,0x0E,0x1C,0x2A,0x38})
dsi.write_command(0x39,{0xD4,0x46,0x54,0x62,0x69,0x70,0x77,0x79,0x7B,0x7D,0x7E,0x01,0x02,0x01,0x00,0x09,0x40})
dsi.write_command(0x39,{0xD5,0x09,0xBE,0x19,0xFC,0x19,0xFA,0x19,0xF8,0x1A,0x38,0x1A,0x78,0x1A,0xB6,0x2A,0xF6})
dsi.write_command(0x39,{0xD6,0x2B,0x34,0x2B,0x74,0x3B,0x74,0x6B,0xF4,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00})--手机


--7278 GUASS VESA 代码
dsi.write_command(0x39,{0xFF,0x29})
dsi.write_command(0x39,{0x47,0x00})
dsi.write_command(0x39,{0xD9,0x03})
dsi.write_command(0x39,{0xDA,0x2D})--Vesa_half_line_num[7:0]
dsi.write_command(0x39,{0xDB,0x00})--Vesa_half_line_num_remainder[3:0]
dsi.write_command(0x39,{0xDC,0x00})--Vesa_group_width_remainder[1:0],Vesa_group_width_num[8]
dsi.write_command(0x39,{0xDD,0xB4})--Vesa_group_width_num[7:0]
 
dsi.write_command(0x39,{0xFF,0x29}) 
dsi.write_command(0x39,{0xD0,0x01}) 
dsi.write_command(0x39,{0xd1,0x11,0x00,0x00,0xad,0x30,0x80,0x09,0x68,0x04,0x38,0x00,0x0e,0x02,0x1c,0x02,0x1c})
dsi.write_command(0x39,{0xd2,0x02,0x00,0x02,0x0e,0x00,0x20,0x01,0x52,0x00,0x07,0x00,0x0c,0x07,0x63,0x07,0x44})
dsi.write_command(0x39,{0xd3,0x18,0x00,0x10,0xf0,0x07,0x10,0x20,0x00,0x06,0x0f,0x0f,0x33,0x0e,0x1c,0x2a,0x38})
dsi.write_command(0x39,{0xd4,0x46,0x54,0x62,0x69,0x70,0x77,0x79,0x7b,0x7d,0x7e,0x02,0x02,0x22,0x00,0x2a,0x40})
dsi.write_command(0x39,{0xd5,0x2a,0xbe,0x3a,0xfc,0x3a,0xfa,0x3a,0xf8,0x3b,0x38,0x3b,0x78,0x3b,0xb6,0x4b,0xb6})
dsi.write_command(0x39,{0xd6,0x4b,0xf4,0x4b,0xf4,0x6c,0x34,0x84,0x74,0x00,0x00,0x00,0x00,0x00,0x00})


--DVDD=1.43V
dsi.write_command(0x39,{0xFF,0x28})
dsi.write_command(0x39,{0x80,0x70})--VDDTP_AD_TN[2:0] (bit6:4})VDDTP_AD_TH[2:0] (bit2:0})
dsi.write_command(0x39,{0x7E,0x70})--VDDML_AD_TN[2:0] (bit6:4})VDDML_AD_TH[2:0] (bit2:0})
dsi.write_command(0x39,{0x82,0x70})

dsi.write_command(0x39,{0xFF,0x28})--CMD2P8
dsi.write_command(0x39,{0x7D,0x01})--DVDD_ADD_OV[2:0] (bit2:0})
dsi.write_command(0x39,{0x7C,0x11})--VDDTP_ADD_OV[2:0] (bit6:4})VDDML_ADD_OV[2:0] (bit2:0})

--dsi.write_command(0x39,{0xFF,0xB3})--CMD3PB
--dsi.write_command(0x39,{0x04,0x08})--D2R_LF_REFL_REF0_IAD[4:0] (bit4:0})
--
--dsi.write_command(0x39,{0xFF,0xB3})--CMD3PB
--dsi.write_command(0x39,{0x07,0x80})--VDDTP2DVDD (bit7:7})

--GAMMA
  dsi.write_command(0x39,{0xFF,0x23})
  dsi.write_command(0x39,{0x29,0x03})--gamma_set_rb/rg=1,省锟斤拷锟斤拷
--                         V0        V1        V3       V5       V7         V9        V11       V13
  dsi.write_command(0x39,{0x01,0x00,0x00,0x00,0x17,0x00,0x35,0x00,0x47,0x00,0x5F,0x00,0x66,0x00,0x85,0x00,0x95})
--                         V15      V23      V31       V47       V63       V95      V127       V128 
  dsi.write_command(0x39,{0x02,0x00,0xA5,0x00,0xd2,0x00,0xf4,0x01,0x25,0x01,0x4A,0x01,0x87,0x01,0xBA,0x01,0xBC})
--                        V160     V192       V208      V224      V232      V240      V242      V244  
  dsi.write_command(0x39,{0x03,0x01,0xf3,0x02,0x36,0x02,0x63,0x02,0xa0,0x02,0xC8,0x03,0x00,0x03,0x10,0x03,0x24})
--                        V246     V248       V250      V252      V254      V255      
  dsi.write_command(0x39,{0x04,0x03,0x3A,0x03,0x56,0x03,0x78,0x03,0xA4,0x03,0xE5,0x03,0xFF})

--                         V0        V1        V3       V5       V7         V9        V11       V13
  dsi.write_command(0x39,{0x0D,0x00,0x00,0x00,0x17,0x00,0x35,0x00,0x47,0x00,0x5F,0x00,0x66,0x00,0x85,0x00,0x95})
--                         V15      V23       V31       V47       V63       V95      V127       V128 
  dsi.write_command(0x39,{0x0E,0x00,0xA5,0x00,0xd2,0x00,0xf4,0x01,0x25,0x01,0x4A,0x01,0x87,0x01,0xBA,0x01,0xBC})
--                        V160     V192       V208      V224      V232      V240      V242      V244  
dsi.write_command(0x39,{0x0F,0x01,0xf3,0x02,0x36,0x02,0x63,0x02,0xa0,0x02,0xC8,0x03,0x00,0x03,0x10,0x03,0x24})
--                        V246     V248       V250      V252      V254      V255      
dsi.write_command(0x39,{0x10,0x03,0x3A,0x03,0x56,0x03,0x78,0x03,0xA4,0x03,0xE5,0x03,0xFF})



--dsi.write_command(0x39,{0xFF,0xA3})--CMD3PA
--dsi.write_command(0x39,{0x13,0x92})--
--dsi.write_command(0x39,{0x4E,0x00})--gamma_sft_data_rev=0

--dsi.write_command(0x39,{0xFF,0x23})--CMD2P3
--dsi.write_command(0x39,{0x28,0x00})--DITHER_EN=0
--
--dsi.write_command(0x39,{0xFF,0x29})--CMD2P3
--dsi.write_command(0x39,{0x2D,0xFB})--DITHER_EN=1
--
--dsi.write_command(0x39,{0xFF,0x22})--CMD2P2
--dsi.write_command(0x39,{0x1f,0x10})




dsi.write_command(0x39,{0xFF, 0x10})--CMD1
dsi.write_command(0x39,{0x35, 0x00})
dsi.write_command(0x39,{0x36, 0x08})--08
dsi.write_command(0x39,{0x69, 0x00})
dsi.write_command(0x39,{0xBA, 0x03})









dsi.write_command(0x39,{0xFF, 0x28})--CMD1
dsi.write_command(0x39,{0x82, 0x77})--DVDD
dsi.write_command(0x39,{0x7D, 0x01})--DVDD_OV

dsi.write_command(0x39,{0x7E, 0x00})--VDDML
dsi.write_command(0x39,{0x7C, 0x00})--VDDML 0V

dsi.write_command(0x39,{0xFF, 0xB3})--CMD1
dsi.write_command(0x39,{0x7D, 0x0E})--DVDD
dsi.write_command(0x39,{0x79,0x01})--DVDD4  --DVDD1
dsi.write_command(0x39,{0x77,0x77})-- dvddosc0 --dvdd0




    dsi.write_command(0x39,{0xFF,0xB3})
    dsi.write_command(0x39,{0x5B,0x05})

dsi.write_command(0x39,{0xFF,0x28})
dsi.write_command(0x39,{0xE2,0x07})--FTE T2_7
dsi.write_command(0x39,{0xE3,0x03})--SWIRE T2_8




dsi.write_command(0x39,{0xFF,0xB3})
dsi.write_command(0x39,{0xF8,0xAA})
dsi.write_command(0x39,{0xD4,0x00})--cp_osc_test_mode=1
dsi.write_command(0x39,{0xDB,0x13})--d2d_mipiosc_h_force_sel=1 _data=1

dsi.write_command(0x39,{0xFF,0x28})
dsi.write_command(0x39,{0xE4,0x16})--PWM  T2_9


dsi.write_command(0x39,{0xFF,0x20})    
dsi.write_command(0x39,{0xE0,0x01,0x30})--OSCTRIM_NOR_A=1    --01 30
dsi.write_command(0x39,{0xE1,0x00,0x0A,0x00,0x64,0x20,0xBF,0x00,0x30})  




  dsi.write_command(0x39,{0xFF,0x55,0xAA,0x66})
	dsi.write_command(0x23,{0xFF,0x10})
		
	delay (10)
	dsi.write_command(0x05,{0x11}) 
	delay (120)
	
	dsi.write_command(0x05,{0x29}) 
	delay (10)
	dsi.resume_stream()
		
	local test_image = "7.bmp" 
	local res = gui.set_image(test_image)
	delay (1200)
	 	
		
end

power_off()

power_on()

