\## 压测脚本简单使用说明



文件：`spi\_mod\_clk\_2k\_rw\_ctrl\_hy.py`



主要配置在文件底部的：



```python

if \_\_name\_\_ == "\_\_main\_\_":

```



\### 1. 压测时间



修改：



```python

duration\_s = 60  # 单位：秒

```



例如：



```python

duration\_s = 60       # 1 分钟

duration\_s = 600      # 10 分钟

duration\_s = 3600     # 1 小时

duration\_s = 12\*3600  # 12 小时

```



允许范围为 \*\*60～43200 秒\*\*。



\*\*这个时间是每个候选速度的测试时间，不是整次自动测速的总时间。\*\* 某个速度出现一次数据错误，就会提前结束该速度的测试。



\### 2. SPI 速度范围设置



主函数中的：



```python

spi\_best = find\_spi\_limit(

&#x20;   core,

&#x20;   duration\_s=duration\_s,

&#x20;   mode=0x03,

&#x20;   low=0,

&#x20;   high=155,

&#x20;   dump\_on\_fail=False,

&#x20;   log\_path=log\_path

)

```



| 参数 | 作用 |

|---|---|

| `low` | 搜索的最低速度编码 |

| `high` | 搜索的最高速度编码 |

| `mode` | SPI Mode，支持 `0～3` |

| `duration\_s` | 每个速度的压测时间 |

| `dump\_on\_fail` | 失败时是否额外按地址打印回读数据 |



脚本按以下公式显示 SPI 速度：



```python

速度 MHz = 4.5 + speed\_code \* 0.1

```



对应关系：



| 速度编码 | 脚本显示速度 |

|---:|---:|

| 0 | 4.5 MHz |

| 5 | 5 MHz |

| 55 | 10 MHz |

| 105 | 15 MHz |

| 155 | 20 MHz |



例如，只搜索 \*\*10～20 MHz\*\*：



```python

low=55,

high=155,

```



> 这里是脚本采用的速度换算，实际时钟需与固件的速度编码定义一致。



\### 3. SPI 四种 Mode



在 `find\_spi\_limit()` 调用中修改 `mode`：



| Mode | 设置值 | CPOL | CPHA | 时钟空闲电平 | 采样边沿 |

|---|---|---:|---:|---|---|

| Mode 0 | `0x00` | 0 | 0 | 低 | 上升沿 |

| Mode 1 | `0x01` | 0 | 1 | 低 | 下降沿 |

| Mode 2 | `0x02` | 1 | 0 | 高 | 下降沿 |

| Mode 3 | `0x03` | 1 | 1 | 高 | 上升沿 |



例如：



```python

mode=0x00,  # 使用 Mode 0

```



\*\*Mode 必须与被测设备支持的配置一致。当前脚本一次只测试指定的一种 Mode，不会自动遍历四种。\*\*



如果设备支持切换四种 Mode，并已做好对应配置，可用循环分别搜索：



```python

for mode in range(4):

&#x20;   best = find\_spi\_limit(

&#x20;       core,

&#x20;       duration\_s=duration\_s,

&#x20;       mode=mode,

&#x20;       low=0,

&#x20;       high=155,

&#x20;       dump\_on\_fail=False,

&#x20;       log\_path=log\_path

&#x20;   )



&#x20;   if best is None:

&#x20;       print(f"Mode {mode}：搜索范围内未找到通过速度")

&#x20;   else:

&#x20;       print(f"Mode {mode}：最高通过速度 {best\['speed\_label']}")

```



\### 4. 自动寻找 SPI 极限速度



当前 `find\_spi\_limit()` 已实现\*\*二分搜索\*\*：



```text

测试搜索范围中间的速度

&#x20;       ↓

通过规定时长 → 搜索更高速度

出现错误     → 搜索更低速度

&#x20;       ↓

返回搜索过程中最高的通过速度

```



运行结束会输出类似：



```text

SPI 极限通过速度: 12.3MHz(code=78), 压测轮数=...

```



这里的“极限”是\*\*当前 Mode、搜索范围和压测时长下找到的最高通过速度\*\*。二分搜索假设低速更容易通过、高速更容易失败；若错误随机出现或某些中间速度异常，结果不等于逐档扫描后的绝对极限。



\### 5. I2C 速度和地址设置



主函数中的：



```python

i2c\_best = find\_i2c\_limit(

&#x20;   core,

&#x20;   duration\_s=duration\_s,

&#x20;   addr=0x26,

&#x20;   dump\_on\_fail=False,

&#x20;   log\_path=log\_path

)

```



\- `addr=0x26`：设置脚本传给固件的 I2C 地址。

\- I2C 目前只测试两个速度：



| 编码 | 速度 |

|---:|---:|

| `0` | 100 kHz |

| `1` | 400 kHz |



自动测试顺序：



```text

先测 400 kHz

&#x20;   ├─ 通过：返回 400 kHz

&#x20;   └─ 失败：继续测试 100 kHz

```



因此 I2C 是\*\*从两个档位中找最高通过档位\*\*。



\### 6. 只压测某个固定速度



不调用自动搜索，改为直接调用 `stress\_test()`。



\*\*SPI：Mode 3，10 MHz，测试 10 分钟\*\*



```python

result = stress\_test(

&#x20;   core,

&#x20;   speed=55,

&#x20;   duration\_s=600,

&#x20;   mode=0x03,

&#x20;   use\_spi=True,

&#x20;   log\_path=log\_path

)

print(result)

```



\*\*I2C：400 kHz，地址 `0x26`，测试 10 分钟\*\*



```python

result = stress\_test(

&#x20;   core,

&#x20;   speed=1,

&#x20;   duration\_s=600,

&#x20;   use\_spi=False,

&#x20;   addr=0x26,

&#x20;   log\_path=log\_path

)

print(result)

```



\### 7. 查看结果



默认日志设置：



```python

log\_path = "comm\_stress.log"

```



日志保存在\*\*程序运行时的工作目录\*\*，每个速度测试结束后追加记录，包括：



\- 协议和速度；

\- SPI Mode 或 I2C 地址；

\- 配置的压测时间；

\- 实际执行轮数；

\- 是否通过；

\- 首个错误信息。



其中 `first\_error=(55, 55, 0)` 表示：\*\*数据下标 55，发送值 55，回读值 0\*\*，数字采用十进制。

