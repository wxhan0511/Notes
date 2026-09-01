# 注意

注意:需先在GTB_TOOL烧录程序

## 3.I2C 支持 100K 与 400K，SPI 支持四种通信模式，速度 4.5M~20M（0.1M 步进可调）

### 配置i2c地址,速率

    param speed 0:100K 1:400K
    param addr
    i2c_set(speed=0,addr=0x26)

### 配置spi速率,模式

    mode:0,1,2,3
    speed = 4.5M+speed*0.1 range(4.5M~20M)
    spi_set(mode=0x03,speed=0x1)

## 2.能循环发送和接收2K数据并比对,数据内容可随意设定

    比对compare_data,出错位置在log可查看
