#pragma once

#include <cfloat>
#include <cstdarg>
#include <cstdio>
#include <cmath>
#include <string>
#include <vector>

#ifndef GCGT_OBFUSCATE_NAMES
#define GCGT_OBFUSCATE_NAMES 1
#endif

#if GCGT_OBFUSCATE_NAMES
#ifndef GCGT_OBFUSCATE_SUFFIX
#define GCGT_OBFUSCATE_SUFFIX G9C7D21F3
#endif

#define GCGT_OBF_CONCAT2(a, b) a##b
#define GCGT_OBF_CONCAT(a, b) GCGT_OBF_CONCAT2(a, b)
#define GCGT_OBF(name) GCGT_OBF_CONCAT(name, _##GCGT_OBFUSCATE_SUFFIX)

#define GammaTuning GCGT_OBF(GammaTuning)
#define GammaTuning_Enhance GCGT_OBF(GammaTuning_Enhance)

#define GammaEnhance_LogCallback GCGT_OBF(GammaEnhance_LogCallback)
#define GammaEnhance_SetLogCallback GCGT_OBF(GammaEnhance_SetLogCallback)
#define GammaEnhance_Logf GCGT_OBF(GammaEnhance_Logf)

#define EnhanceGammaGroupStates GCGT_OBF(EnhanceGammaGroupStates)
#define GammaEnhance_ResetGroupStates GCGT_OBF(GammaEnhance_ResetGroupStates)
#define GammaEnhance_AdjustFiveGroups_C123 GCGT_OBF(GammaEnhance_AdjustFiveGroups_C123)
#define GammaEnhance_TuneC3_SelectSign GCGT_OBF(GammaEnhance_TuneC3_SelectSign)
#define GammaEnhance_TuneC2 GCGT_OBF(GammaEnhance_TuneC2)
#define GammaEnhance_TuneC1 GCGT_OBF(GammaEnhance_TuneC1)
#endif

namespace GCGTMain
{
	// 测量亮度回调（上层需自行处理必要的延时后再读取测光仪）
	typedef double (*MeasureLuminanceFn)(int gray);
	// 写入绑点值回调：将当前调校的 codeIndex 及其对应的 C1, C2, C3, SignBit 透传给上层
	typedef bool (*WriteGammaPointFn)(int codeIndex, int c1, int c2, int c3, bool signBit);
	// 打印日志回调（开发阶段验证算法使用）
	typedef void (*LogFn)(const char *message);

	class GCNGTClass
	{
	public:
		static LogFn &GammaEnhance_LogCallback()
		{
			static LogFn cb = nullptr;
			return cb;
		}

		static void GammaEnhance_SetLogCallback(LogFn cb)
		{
			GammaEnhance_LogCallback() = cb;
		}

		static void GammaEnhance_Logf(const char *fmt, ...)
		{
			LogFn cb = GammaEnhance_LogCallback();
			if (!cb || !fmt)
				return;

			char buf[256] = {};
			std::va_list args;
			va_start(args, fmt);
			std::vsnprintf(buf, sizeof(buf), fmt, args);
			va_end(args);
			buf[sizeof(buf) - 1] = '\0';

			cb(buf);
		}

		inline void GammaTuning(
			std::string ID,
			double _Gamma,
			std::vector<double> &_Input_Lv,
			std::vector<int> &_Input_Register_Data,
			std::vector<int> &_Output_Register_Data)
		{
			if (ID != "GC7274" || ID != "GC7272")
			{
				return;
			}

			static constexpr int Gray_Node[30] = {255, 254, 252, 250, 248, 246, 244, 242, 240, 232, 224, 208, 192, 160, 128, 127, 95, 63, 47, 31, 23, 15, 13, 11, 9, 7, 5, 3, 1, 0};

			_Output_Register_Data.clear();

			double Target_Lv[30] = {};
			int Output_Data[30] = {};

			Output_Data[0] = _Input_Register_Data[0];
			Output_Data[29] = _Input_Register_Data[29];
			Target_Lv[0] = _Input_Lv[0];
			Target_Lv[29] = _Input_Lv[29];

			for (int i = 1; i < 29; i++)
			{
				const double gray = static_cast<double>(Gray_Node[i]) / 255.0;
				const double TargetLv = std::pow(gray, _Gamma) * (_Input_Lv[0] - _Input_Lv[29]) + _Input_Lv[29];
				Target_Lv[i] = TargetLv;
			}

			for (int i = 1; i < 29; i++)
			{
				for (int j = 0; j < 29; j++)
				{
					if (Target_Lv[i] <= _Input_Lv[j] && Target_Lv[i] >= _Input_Lv[j + 1])
					{
						const double step = static_cast<double>(_Input_Lv[j] - _Input_Lv[j + 1]) / (_Input_Register_Data[j] - _Input_Register_Data[j + 1]);

						double v = (Target_Lv[i] - _Input_Lv[j + 1]) / step + _Input_Register_Data[j + 1];
						if (v < -2147483648.0)
						{
							v = -2147483648.0;
						}
						else if (v > 2147483647.0)
						{
							v = 2147483647.0;
						}

						Output_Data[i] = static_cast<int>(v);
						break;
					}
				}
			}

			for (int i = 0; i < 29; i++)
			{
				if (Output_Data[i] < 1)
				{
					Output_Data[i] = 1;
				}
				else if (Output_Data[i] > 1023)
				{
					Output_Data[i] = 1023;
				}

				if (Output_Data[i] < Gray_Node[i])
				{
					Output_Data[i] = Gray_Node[i];
				}
			}

			for (int i = 0; i < 28; i++)
			{
				if (Output_Data[i] <= Output_Data[i + 1])
				{
					Output_Data[i] = Output_Data[i + 1] + (Gray_Node[i] - Gray_Node[i + 1]);
				}
			}

			for (int i = 29; i >= 0; i--)
			{
				_Output_Register_Data.push_back(static_cast<int>(Output_Data[i] / 256));
				_Output_Register_Data.push_back(static_cast<int>(Output_Data[i] % 256));
			}
		}

		typedef struct
		{
			double Lv;
			int Data_R;
			int Data_G;
			int Data_B;
		} GammaResultItem;

		// 寄存器分组状态结构体
		typedef struct
		{
			bool HasSign;
			bool SignBit;
			int C1;
			int C2;
			int C3;
		} EnhanceGammaGroupState;

		static EnhanceGammaGroupState (&EnhanceGammaGroupStates())[5]
		{
			static EnhanceGammaGroupState states[5] = {};
			return states;
		}

		// 重置组状态
		void GammaEnhance_ResetGroupStates(void)
		{
			for (int i = 0; i < 5; i++)
			{
				EnhanceGammaGroupStates()[i].HasSign = false;
				EnhanceGammaGroupStates()[i].SignBit = false;
				EnhanceGammaGroupStates()[i].C1 = 0;
				EnhanceGammaGroupStates()[i].C2 = 0;
				EnhanceGammaGroupStates()[i].C3 = 0;
			}
		}

		void GammaEnhance_AdjustFiveGroups_C123(
			int codeIndex,
			int currentGray,
			double targetLv,
			MeasureLuminanceFn measure_cb,
			WriteGammaPointFn write_cb)
		{
			int group = codeIndex / 3;
			int coeffIndex = codeIndex % 3;

			EnhanceGammaGroupState *state = &EnhanceGammaGroupStates()[group];

			if (coeffIndex == 0)
			{
				GammaEnhance_TuneC3_SelectSign(codeIndex, currentGray, targetLv, state, measure_cb, write_cb);
			}
			else if (coeffIndex == 1)
			{
				GammaEnhance_TuneC2(codeIndex, currentGray, targetLv, state, measure_cb, write_cb);
			}
			else
			{
				GammaEnhance_TuneC1(codeIndex, currentGray, targetLv, state, measure_cb, write_cb);
			}
		}

		// 内部函数：调校 C3
		static void GammaEnhance_TuneC3_SelectSign(
			int codeIndex, int currentGray, double targetLv, EnhanceGammaGroupState *state, MeasureLuminanceFn measure_cb, WriteGammaPointFn write_cb)
		{
			int bestC3 = 0;
			bool bestSign = false;
			double bestDiff = DBL_MAX;
			double bestLv = 0;

			for (int sign = 0; sign <= 1; sign++)
			{
				bool signBit = (sign == 1);
				bool hasLastDiff = false;
				double lastDiff = 0.0;
				int increaseStreak = 0;
				for (int c3 = 0; c3 <= 7; c3++)
				{

					// 将纯粹的绑点数据抛给上层组装
					if (write_cb)
					{
						write_cb(codeIndex, 0, 0, c3, signBit);
					}

					double lv = measure_cb ? measure_cb(currentGray) : 0.0;
					double diff = fabs(lv - targetLv);

					if (diff < bestDiff)
					{
						bestDiff = diff;
						bestC3 = c3;
						bestSign = signBit;
						bestLv = lv;
						GammaEnhance_Logf("C3 best update: idx=%d gray=%d sign=%d c3=%d lv=%.6f target=%.6f diff=%.6f",
										  codeIndex, currentGray, bestSign ? 1 : 0, bestC3, bestLv, targetLv, bestDiff);
					}

					if (hasLastDiff)
					{
						if (diff > lastDiff)
						{
							++increaseStreak;
						}
						else
						{
							increaseStreak = 0;
						}
					}
					else
					{
						hasLastDiff = true;
					}

					lastDiff = diff;
					if (increaseStreak >= 2)
					{
						break;
					}
				}
			}

			state->HasSign = true;
			state->SignBit = bestSign;
			state->C1 = 0;
			state->C2 = 0;
			state->C3 = bestC3;

			// 写入最优值
			if (write_cb)
				write_cb(codeIndex, state->C1, state->C2, state->C3, state->SignBit);
			GammaEnhance_Logf("C3 selected: idx=%d gray=%d sign=%d c3=%d lv=%.6f target=%.6f diff=%.6f",
							  codeIndex, currentGray, state->SignBit ? 1 : 0, state->C3, bestLv, targetLv, bestDiff);
		}

		// 内部函数：调校 C2
		static void GammaEnhance_TuneC2(
			int codeIndex, int currentGray, double targetLv, EnhanceGammaGroupState *state, MeasureLuminanceFn measure_cb, WriteGammaPointFn write_cb)
		{
			if (!state->HasSign)
			{
				state->HasSign = true;
				state->SignBit = false;
				state->C1 = 0;
				state->C2 = 0;
				state->C3 = 0;
			}

			int bestC2 = 0;
			double bestDiff = DBL_MAX;
			double bestLv = 0;
			bool hasLastDiff = false;
			double lastDiff = 0.0;
			int increaseStreak = 0;

			for (int c2 = 0; c2 <= 15; c2++)
			{

				if (write_cb)
					write_cb(codeIndex, 0, c2, state->C3, state->SignBit);

				double lv = measure_cb ? measure_cb(currentGray) : 0.0;
				double diff = fabs(lv - targetLv);

				if (diff < bestDiff)
				{
					bestDiff = diff;
					bestC2 = c2;
					bestLv = lv;
					GammaEnhance_Logf("C2 best update: idx=%d gray=%d sign=%d c3=%d c2=%d lv=%.6f target=%.6f diff=%.6f",
									  codeIndex, currentGray, state->SignBit ? 1 : 0, state->C3, bestC2, bestLv, targetLv, bestDiff);
				}

				if (hasLastDiff)
				{
					if (diff > lastDiff)
					{
						++increaseStreak;
					}
					else
					{
						increaseStreak = 0;
					}
				}
				else
				{
					hasLastDiff = true;
				}

				lastDiff = diff;
				if (increaseStreak >= 2)
				{
					break;
				}
			}

			state->C2 = bestC2;
			// 写入最优值
			if (write_cb)
				write_cb(codeIndex, 0, state->C2, state->C3, state->SignBit);
			GammaEnhance_Logf("C2 selected: idx=%d gray=%d sign=%d c3=%d c2=%d lv=%.6f target=%.6f diff=%.6f",
							  codeIndex, currentGray, state->SignBit ? 1 : 0, state->C3, state->C2, bestLv, targetLv, bestDiff);
		}

		// 内部函数：调校 C1
		static void GammaEnhance_TuneC1(
			int codeIndex, int currentGray, double targetLv, EnhanceGammaGroupState *state, MeasureLuminanceFn measure_cb, WriteGammaPointFn write_cb)
		{
			if (!state->HasSign)
			{
				state->HasSign = true;
				state->SignBit = false;
				state->C1 = 0;
				state->C2 = 0;
				state->C3 = 0;
			}

			int bestC1 = 0;
			double bestDiff = DBL_MAX;
			double bestLv = 0;
			bool hasLastDiff = false;
			double lastDiff = 0.0;
			int increaseStreak = 0;

			for (int c1 = 0; c1 <= 3; c1++)
			{

				if (write_cb)
					write_cb(codeIndex, c1, state->C2, state->C3, state->SignBit);

				double lv = measure_cb ? measure_cb(currentGray) : 0.0;
				double diff = fabs(lv - targetLv);

				if (diff < bestDiff)
				{
					bestDiff = diff;
					bestC1 = c1;
					bestLv = lv;
					GammaEnhance_Logf("C1 best update: idx=%d gray=%d sign=%d c3=%d c2=%d c1=%d lv=%.6f target=%.6f diff=%.6f",
									  codeIndex, currentGray, state->SignBit ? 1 : 0, state->C3, state->C2, bestC1, bestLv, targetLv, bestDiff);
				}

				if (hasLastDiff)
				{
					if (diff > lastDiff)
					{
						++increaseStreak;
					}
					else
					{
						increaseStreak = 0;
					}
				}
				else
				{
					hasLastDiff = true;
				}

				lastDiff = diff;
				if (increaseStreak >= 2)
				{
					break;
				}
			}

			state->C1 = bestC1;
			// 写入最优值
			if (write_cb)
				write_cb(codeIndex, state->C1, state->C2, state->C3, state->SignBit);
			GammaEnhance_Logf("C1 selected: idx=%d gray=%d sign=%d c3=%d c2=%d c1=%d lv=%.6f target=%.6f diff=%.6f",
							  codeIndex, currentGray, state->SignBit ? 1 : 0, state->C3, state->C2, state->C1, bestLv, targetLv, bestDiff);
		}

		inline void GammaTuning_Enhance(
			std::string ID,
			double _Gamma,
			std::vector<double> &_Input_Lv,
			std::vector<int> &_Input_Register_Data,
			std::vector<int> &_Output_Register_Data,
			MeasureLuminanceFn measure_cb,
			WriteGammaPointFn write_cb)
		{
			if (ID != "GC7274" && ID != "GC7272")
			{
				return;
			}

			static constexpr int Gray_Node_Enhance[15] = {87, 79, 71, 59, 55, 51, 43, 39, 35, 29, 27, 25, 21, 19, 17};

			_Output_Register_Data.clear();
			GammaEnhance_ResetGroupStates();

			int Output_Data[15] = {};
			Output_Data[14] = _Input_Register_Data[14];
			const double white_Lv = _Input_Lv[0];
			const double black_Lv = _Input_Lv[29];

			for (int i = 0; i < 15; i++)
			{
				const double gray = static_cast<double>(Gray_Node_Enhance[i]) / 255.0;
				const double TargetLv = std::pow(gray, _Gamma) * (white_Lv - black_Lv) + black_Lv;

				GammaEnhance_Logf("Tune step: idx=%d gray=%d target=%.6f", i, Gray_Node_Enhance[i], TargetLv);
				GammaEnhance_AdjustFiveGroups_C123(i, Gray_Node_Enhance[i], TargetLv, measure_cb, write_cb);
			}

			for (int group = 0; group < 5; ++group)
			{

				EnhanceGammaGroupStates()[group];
				int c3_with_sign = (EnhanceGammaGroupStates()[group].SignBit ? 8 : 0) | (EnhanceGammaGroupStates()[group].C3 & 7);

				_Output_Register_Data.push_back(c3_with_sign);
				_Output_Register_Data.push_back(EnhanceGammaGroupStates()[group].C2);
				_Output_Register_Data.push_back(EnhanceGammaGroupStates()[group].C1);
			}
		}
	};
}
