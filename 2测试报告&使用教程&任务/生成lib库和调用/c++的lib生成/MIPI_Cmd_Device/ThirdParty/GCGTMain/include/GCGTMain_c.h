#ifndef GCGTMAIN_C_H
#define GCGTMAIN_C_H

#ifdef __cplusplus
extern "C"
{
#endif

    /* C 回调类型 */
    typedef double (*MeasureLuminanceFn_C)(int gray);
    /* 返回非 0 视为 true；signBit: 0/1 */
    typedef int (*WriteGammaPointFn_C)(int codeIndex, int c1, int c2, int c3, int signBit);

    /* 基础版 */
    void GammaTuning(
        const char *ID,
        double Gamma,
        const double *Input_Lv,
        int Input_Lv_Count,
        const int *Input_Register_Data,
        int Input_Register_Count,
        int *Output_Register_Data,
        int Output_Register_Count);

    /* 增强版（带测量与写点回调） */
    void GammaTuning_Enhance(
        const char *ID,
        double Gamma,
        const double *Input_Lv,
        int Input_Lv_Count,
        const int *Input_Register_Data,
        int Input_Register_Count,
        int *Output_Register_Data,
        int Output_Register_Count,
        MeasureLuminanceFn_C measure_cb,
        WriteGammaPointFn_C write_cb);

#ifdef __cplusplus
}
#endif

#endif
