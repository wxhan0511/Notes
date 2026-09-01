#include "GCGTMain.h"
#include "GCGTMain_c.h"

#include <algorithm>
#include <string>
#include <vector>

namespace
{
    static MeasureLuminanceFn_C g_measure_cb = nullptr;
    static WriteGammaPointFn_C g_write_cb = nullptr;

    static double MeasureBridge(int gray)
    {
        return g_measure_cb ? g_measure_cb(gray) : 0.0;
    }

    static bool WriteBridge(int codeIndex, int c1, int c2, int c3, bool signBit)
    {
        if (!g_write_cb)
        {
            return true;
        }
        return g_write_cb(codeIndex, c1, c2, c3, signBit ? 1 : 0) != 0;
    }

    static void CopyOutput(const std::vector<int> &src, int *dst, int dstCount)
    {
        if (!dst || dstCount <= 0)
        {
            return;
        }

        const int n = static_cast<int>(std::min<std::size_t>(src.size(), static_cast<std::size_t>(dstCount)));
        for (int i = 0; i < n; ++i)
        {
            dst[i] = src[static_cast<std::size_t>(i)];
        }
        for (int i = n; i < dstCount; ++i)
        {
            dst[i] = 0;
        }
    }
}

/*
 * 用 __asm__("GammaTuning") 固定导出符号名，避免受 GCGTMain.h 中宏混淆影响
 */
extern "C" void GCGT_C_GammaTuning(
    const char *ID,
    double Gamma,
    const double *Input_Lv,
    int Input_Lv_Count,
    const int *Input_Register_Data,
    int Input_Register_Count,
    int *Output_Register_Data,
    int Output_Register_Count) __asm__("GammaTuning");

extern "C" void GCGT_C_GammaTuning(
    const char *ID,
    double Gamma,
    const double *Input_Lv,
    int Input_Lv_Count,
    const int *Input_Register_Data,
    int Input_Register_Count,
    int *Output_Register_Data,
    int Output_Register_Count)
{
    if (!Input_Lv || !Input_Register_Data || Input_Lv_Count <= 0 || Input_Register_Count <= 0)
    {
        CopyOutput(std::vector<int>{}, Output_Register_Data, Output_Register_Count);
        return;
    }

    std::vector<double> inputLv(Input_Lv, Input_Lv + Input_Lv_Count);
    std::vector<int> inputReg(Input_Register_Data, Input_Register_Data + Input_Register_Count);
    std::vector<int> outReg;

    GCGTMain::GCNGTClass algo;
    algo.GammaTuning(std::string(ID ? ID : ""), Gamma, inputLv, inputReg, outReg);

    CopyOutput(outReg, Output_Register_Data, Output_Register_Count);
}

extern "C" void GCGT_C_GammaTuning_Enhance(
    const char *ID,
    double Gamma,
    const double *Input_Lv,
    int Input_Lv_Count,
    const int *Input_Register_Data,
    int Input_Register_Count,
    int *Output_Register_Data,
    int Output_Register_Count,
    MeasureLuminanceFn_C measure_cb,
    WriteGammaPointFn_C write_cb) __asm__("GammaTuning_Enhance");

extern "C" void GCGT_C_GammaTuning_Enhance(
    const char *ID,
    double Gamma,
    const double *Input_Lv,
    int Input_Lv_Count,
    const int *Input_Register_Data,
    int Input_Register_Count,
    int *Output_Register_Data,
    int Output_Register_Count,
    MeasureLuminanceFn_C measure_cb,
    WriteGammaPointFn_C write_cb)
{
    if (!Input_Lv || !Input_Register_Data || Input_Lv_Count <= 0 || Input_Register_Count <= 0)
    {
        CopyOutput(std::vector<int>{}, Output_Register_Data, Output_Register_Count);
        return;
    }

    std::vector<double> inputLv(Input_Lv, Input_Lv + Input_Lv_Count);
    std::vector<int> inputReg(Input_Register_Data, Input_Register_Data + Input_Register_Count);
    std::vector<int> outReg;

    MeasureLuminanceFn_C oldMeasure = g_measure_cb;
    WriteGammaPointFn_C oldWrite = g_write_cb;
    g_measure_cb = measure_cb;
    g_write_cb = write_cb;

    GCGTMain::GCNGTClass algo;
    algo.GammaTuning_Enhance(
        std::string(ID ? ID : ""),
        Gamma,
        inputLv,
        inputReg,
        outReg,
        measure_cb ? &MeasureBridge : nullptr,
        write_cb ? &WriteBridge : nullptr);

    g_measure_cb = oldMeasure;
    g_write_cb = oldWrite;

    CopyOutput(outReg, Output_Register_Data, Output_Register_Count);
}
