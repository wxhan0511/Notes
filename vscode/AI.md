# AI

## 接入AI

API 获取与填入：首先在智谱 AI 开放平台注册并获取 API Key。在 Cline 的 API Provider 中选择“OpenAI Compatible”（或智谱专用选项），填入 Base URL（如 <https://open.bigmodel.cn/api/paas/v4）和您的> API Key。
模型配置解释：
Model ID：设为 GLM-5.2，调用当前最新且具备极强Coding能力的模型。
Context Window Size：设为 128000（即128K）。虽然GLM-5.2支持高达1M的上下文，但在此处设置为128K足以应对绝大多数日常开发任务，且能平衡显存与响应速度。
Max Output Tokens：设为 -1 或 128000，表示不限制或允许模型输出足够长的代码块。
Temperature：设为 0，在Coding场景下，低温度能保证代码输出的确定性和稳定性，减少随机编造。
Reasoning Effort：设为 Medium，GLM-5.2具备长程任务的深度思考能力，Medium能兼顾推理深度与Token消耗。
Plan and Act modes：界面提示可以使用不同模型进行计划与执行。您可以使用强推理模型做架构规划，再由GLM-5.2这种高耐力模型进行代码执行。

## 使用AI的方式

1. Code Review（代码审查）

使用方式：选中特定的代码文件或代码块，右键选择通过 Cline 发送，或在输入框中指定文件并输入审查指令。
应用场景：用于提升代码质量。输入指令：“Review @File: utils.py，找出潜在的内存泄漏风险、性能瓶颈，并按照最佳实践给出重构建议。” GLM-5.2 会结合其优化的代码基座，对指定代码进行专业审查。如果您对其建议满意，可以直接追加指令：“按照你的建议重构这段代码”，Agent 模式会自动接管并完成修改。

## Plan 和 ACT

Cline 官方最推荐的使用方式是 “先 Plan，后 Act”：

先把模式切换到 Plan，输入你的需求（比如：“帮我给这个项目加上用户登录功能”）。
Cline 会去读你的代码，然后给出一份详细的实施方案。
你审查这个方案，如果觉得不行，就继续跟它讨论修改计划；如果觉得没问题，你点击对话框旁边的 “Approve”（批准） 按钮。
Cline 会自动询问你是否切换到 Act 模式（或者你手动切到 Act 模式）。
在 Act 模式下，它开始按照刚才的计划一步步写代码、建文件。每一步操作它都会在界面上弹窗询问你 “是否允许执行”，你点同意它就真正干活了。

### skill文件

在用户目录下创建一个文件夹：
Windows: D:\user_data\skills\
第二步：在 Cline 的全局设置中注册这个文件夹
点击 VSCode 左侧边栏的 Cline 图标 打开聊天面板。
点击面板右上角的 齿轮图标（Settings / 配置）。
在设置界面中，找到 "Custom Instructions"（自定义指令） 输入框。
在这个输入框中，输入一段全局生效的引导语，告诉 Cline 你的全局技能库在哪里。

### 细节

General Settings 选择简体中文
Browser Setting  取消勾选 Disable browser tool usage;选择使用的浏览器路径;

分析用户的需求：

# skill

要求重新提供完整代码。
所有修改点必须明确注明（使用注释形式）。
严格按照用户的要求，不要擅自注释掉用户原有的业务逻辑
