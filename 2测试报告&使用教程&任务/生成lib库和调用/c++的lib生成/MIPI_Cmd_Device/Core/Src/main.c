/**
 * @file       main.c
 * @brief      Main program body
 * @author     wxhan
 * @version    1.0.0
 * @date       2025-12-31
 * @copyright  Copyright (c) 2025 gcoreinc
 * @license    MIT License
 */
/* Includes ------------------------------------------------------------------*/
#include "main.h"
#include "cmsis_os.h"
#include "dac.h"
#include "dma.h"
#include "i2c.h"
#include "spi.h"
#include "tim.h"
#include "usart.h"
#include "gpio.h"
#include "bsp_led.h"
#include "bsp.h"
#include "stm32f4xx_hal.h"
#include "delay.h"
#include "gtb_task.h"
#include "crc.h"
#include "fsmc.h"
#include "bsp_mcp4728_ctl.h"
#include "retarget.h"
#include "GCGTMain_c.h"

void SystemClock_Config(void);
void MX_FREERTOS_Init(void);
void test_gamma_basic(void);
static double my_measure_cb(int gray);
static int my_write_cb(int codeIndex, int c1, int c2, int c3, int signBit);
void test_gamma_enhance(void);
int main(void)
{
  HAL_Init();
  SystemClock_Config();
  MX_GPIO_Init();
  MX_DMA_Init();
  MX_I2C1_Init(); // PB6 PB7
  MX_I2C2_Init(); // PB10 PB11
  MX_CRC_Init();
  MX_FSMC_Init();
  MX_DAC_Init();
  MX_SPI1_Init(); // ADS1256
  MX_SPI2_Init(); // M SPI
  MX_SPI3_Init(); // FLASH
  MX_USART3_UART_Init();
  bsp_init();

  test_gamma_basic();
  test_gamma_enhance();

  osKernelInitialize(); /* Call init function for freertos objects (in freertos.c) */
  MX_FREERTOS_Init();
  osKernelStart();
  while (1)
  {
  }
}
/**
 * @brief  sysclk=168M,pclk1=42M,pclk2=84M
 * @param 参数名 参数描述
 * @return 返回值描述
 * @note 注意事项
 */
void SystemClock_Config(void)
{
  RCC_OscInitTypeDef RCC_OscInitStruct = {0};
  RCC_ClkInitTypeDef RCC_ClkInitStruct = {0};

  /** Configure the main internal regulator output voltage
   */
  __HAL_RCC_PWR_CLK_ENABLE();
  __HAL_PWR_VOLTAGESCALING_CONFIG(PWR_REGULATOR_VOLTAGE_SCALE1);

  /** Initializes the RCC Oscillators according to the specified parameters
   * in the RCC_OscInitTypeDef structure.
   */
  RCC_OscInitStruct.OscillatorType = RCC_OSCILLATORTYPE_HSI | RCC_OSCILLATORTYPE_HSE;
  RCC_OscInitStruct.HSEState = RCC_HSE_ON; // 8M
  RCC_OscInitStruct.HSIState = RCC_HSI_ON; // 16M
  RCC_OscInitStruct.HSICalibrationValue = RCC_HSICALIBRATION_DEFAULT;
  RCC_OscInitStruct.PLL.PLLState = RCC_PLL_ON;
  RCC_OscInitStruct.PLL.PLLSource = RCC_PLLSOURCE_HSE;
  RCC_OscInitStruct.PLL.PLLM = 4; // 8*PLLN/PLLM/PLLP=168(8*N/M=VCO=336)
  RCC_OscInitStruct.PLL.PLLN = 168;
  RCC_OscInitStruct.PLL.PLLP = RCC_PLLP_DIV2;
  RCC_OscInitStruct.PLL.PLLQ = 7; // 336(VCO)/PLLQ=48
  if (HAL_RCC_OscConfig(&RCC_OscInitStruct) != HAL_OK)
  {
    Error_Handler(__FILE__, __LINE__);
  }

  /** Initializes the CPU, AHB and APB buses clocks
   */
  RCC_ClkInitStruct.ClockType = RCC_CLOCKTYPE_HCLK | RCC_CLOCKTYPE_SYSCLK | RCC_CLOCKTYPE_PCLK1 | RCC_CLOCKTYPE_PCLK2; // PCLK1:AHB1 PCLK2:AHB2  HFCLK:AHB
  RCC_ClkInitStruct.SYSCLKSource = RCC_SYSCLKSOURCE_PLLCLK;                                                            // 168
  RCC_ClkInitStruct.AHBCLKDivider = RCC_SYSCLK_DIV1;                                                                   // 168
  RCC_ClkInitStruct.APB1CLKDivider = RCC_HCLK_DIV4;                                                                    // 42M                                                                   // 42  TIM3
  RCC_ClkInitStruct.APB2CLKDivider = RCC_HCLK_DIV2;                                                                    // 84M                                                                    // 84

  if (HAL_RCC_ClockConfig(&RCC_ClkInitStruct, FLASH_LATENCY_5) != HAL_OK)
  {
    Error_Handler(__FILE__, __LINE__);
  }
  HAL_RCC_MCOConfig(RCC_MCO1, RCC_MCO1SOURCE_HSI, RCC_MCODIV_1);
}

void Error_Handler(const char *FileName, int LineNumber)
{
  printf("Error Handler Entered , File: %s, Line: %d!\r\n", FileName, LineNumber);
  while (1)
    ;
}
void test_gamma_basic(void)
{
  const char *id = "GC7274";
  double gamma = 2.2;

  double input_lv[30] = {
      100.0, 98.0, 96.0, 94.0, 92.0, 90.0, 88.0, 86.0, 84.0, 80.0,
      76.0, 70.0, 64.0, 52.0, 40.0, 39.0, 30.0, 22.0, 17.0, 12.0,
      9.0, 6.0, 5.2, 4.4, 3.6, 2.8, 2.0, 1.3, 0.7, 0.2};

  int input_reg[30] = {
      1023, 1010, 998, 985, 972, 960, 948, 936, 924, 890,
      856, 790, 724, 600, 480, 470, 360, 250, 190, 130,
      100, 70, 60, 50, 40, 30, 22, 14, 6, 1};

  int out_reg[60] = {0};

  GammaTuning(
      id,
      gamma,
      input_lv, 30,
      input_reg, 30,
      out_reg, 60);

  printf("GammaTuning done, out[0]=%d, out[1]=%d\r\n", out_reg[0], out_reg[1]);
}
static double my_measure_cb(int gray)
{
  // 这里接你的测光逻辑
  // 示例：假设亮度随灰阶变化
  return (double)gray * 0.35;
}

static int my_write_cb(int codeIndex, int c1, int c2, int c3, int signBit)
{
  // 这里接你的寄存器写入逻辑
  // 返回非 0 表示成功
  printf("write idx=%d c1=%d c2=%d c3=%d sign=%d\r\n",
         codeIndex, c1, c2, c3, signBit);
  return 1;
}

void test_gamma_enhance(void)
{
  const char *id = "GC7274";
  double gamma = 2.2;

  double input_lv[30] = {
      100.0, 98.0, 96.0, 94.0, 92.0, 90.0, 88.0, 86.0, 84.0, 80.0,
      76.0, 70.0, 64.0, 52.0, 40.0, 39.0, 30.0, 22.0, 17.0, 12.0,
      9.0, 6.0, 5.2, 4.4, 3.6, 2.8, 2.0, 1.3, 0.7, 0.2};

  int input_reg[15] = {
      10, 8, 2, 9, 7, 1, 8, 6, 1, 7, 5, 1, 6, 4, 1};

  int out_reg[15] = {0};

  GammaTuning_Enhance(
      id,
      gamma,
      input_lv, 30,
      input_reg, 15,
      out_reg, 15,
      my_measure_cb,
      my_write_cb);

  printf("GammaTuning_Enhance done, out[0]=%d out[1]=%d out[2]=%d\r\n",
         out_reg[0], out_reg[1], out_reg[2]);
}
#ifdef USE_FULL_ASSERT
/**
 * @brief  Reports the name of the source file and the source line number
 *         where the assert_param error has occurred.
 * @param  file: pointer to the source file name
 * @param  line: assert_param error line source number
 * @retval None
 */
void assert_failed(uint8_t *file, uint32_t line)
{
  /* USER CODE BEGIN 6 */
  /* User can add his own implementation to report the file name and line number,
     ex: printf("Wrong parameters value: file %s on line %d\r\n", file, line) */
  /* USER CODE END 6 */
}
#endif /* USE_FULL_ASSERT */
