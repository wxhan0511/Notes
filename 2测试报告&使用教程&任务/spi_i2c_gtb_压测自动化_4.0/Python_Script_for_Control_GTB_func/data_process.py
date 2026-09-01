
# s = "40fa000102010009fcfeff7f3f9fcfe77381c06030984c2613098442a1d0e8743a9d4ea75329140a05028140a0d0e8f4fa7d3e9f4fa75329140a0582c1e0f0f8"
# parts = [f"0x{s[i:i+2]}" for i in range(0, len(s), 2)]
# res = "[" + ", ".join(parts) + "]"
# print(res)

import pandas as pd

def hexstr_to_liststr(s):
    s = str(s).strip()
    if not s or s.lower() == 'nan':
        return ""
    parts = [f"0x{s[i:i+2]}" for i in range(0, len(s), 2)]
    return "[" + ", ".join(parts) + "]"

df = pd.read_excel('host_device_hiddata_extract.xlsx', usecols="A", header=None)

result = []
for idx, row in df.iterrows():
    hexstr = row[0]
    if hexstr and str(hexstr).strip():
        result.append(hexstr_to_liststr(hexstr))

# 用逗号分隔输出所有列表
print(",\n".join(result))