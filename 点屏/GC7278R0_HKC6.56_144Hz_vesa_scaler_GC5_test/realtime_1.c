
// 初始化变量

SSD_SEND(0x10,0xFF,0xA3);
SSD_SEND(0x10,0x13,0x60);//vesa: 0xB0 //scaler:0xB1 // dither:0xB2 // sft: 0xB3 // MIPI 0X60
//SSD_SEND(0x10,0x4E,0x01);// SFT : 01 >> 00
//SSD_SEND(0x10,0xFF,0x23);
//SSD_SEND(0x10,0x28,0x02); //SFT : 02 >>00

//SSD_SEND(0x10,0xFF,0x29);
//SSD_SEND(0x10,0x2d,0xf2);// VESA: FA -->F2   // SCALER OR SFT F2 -->FA


// 写入并验证的函数
def read_verify(val, reg) {
    read_back = SSD_READ(0x10, reg, 1,2)
    read_val = read_back[0]
//print(read_val)
    if read_val == val {
        return 1
    } else {
        return 0
    }
}

//主循环
//MIPI CRC
// result1 = read_verify(0x22, 0x14)
// result2 = read_verify(0x81, 0x15)
// result3 = read_verify(0xD7, 0x16)
// result4 = read_verify(0x9C, 0x17)
// result5 = read_verify(0xE1, 0x18)
// result6 = read_verify(0xB1, 0x19)
// result7 = read_verify(0x4C, 0x1A)
// result8 = read_verify(0xE9, 0x1B)

//VESA CRC
 result1 = read_verify(0x22, 0x14)
 result2 = read_verify(0x81, 0x15)
 result3 = read_verify(0xD7, 0x16)
 result4 = read_verify(0x9C, 0x17)
 result5 = read_verify(0xE1, 0x18)
 result6 = read_verify(0xB1, 0x19)
 result7 = read_verify(0x4C, 0x1A)
 result8 = read_verify(0xE9, 0x1B)


    if result1 {
        print("成功")
    } else {
        print("失败")
        break
    }
    Delay(50)


    if result2 {
        print("成功")
    } else {
        print("失败")
        break
    }
    Delay(50)


    if result3 {
        print("成功")
    } else {
        print("失败")
        break
    }
    Delay(50)


    if result4 {
        print("成功")
    } else {
        print("失败")
        break
    }
    Delay(50)


    if result5 {
        print("成功")
    } else {
        print("失败")
        break
    }
    Delay(50)


    if result6 {
        print("成功")
    } else {
        print("失败")
        break
    }
    Delay(50)


    if result7 {
        print("成功")
    } else {
        print("失败")
        break
    }
    Delay(50)


    if result8 {
        print("成功")
    } else {
        print("失败")
        break
    }
    Delay(50)









