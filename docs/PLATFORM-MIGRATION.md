# 平台迁移说明

## 为什么这个项目可以迁

虽然当前实现偏向 RunPod Serverless，但核心执行模式本身是可迁移的：

- 容器里启动 ComfyUI
- 通过 HTTP 提交 workflow
- 通过 websocket 跟踪执行
- 从 ComfyUI 拉取输出媒体
- 再由 Worker 返回给上游

这些逻辑本身并不只属于 RunPod。

## 现在有哪些地方是 RunPod 相关的

### 打包和入口

- `.runpod/hub.json`
- `job["input"]` 这一层封装
- `handler.py` 里的 `runpod.serverless.start(...)`

### 存储挂载约定

- 默认假设模型挂载在 `/runpod-volume`
- 一些 worker 生命周期配置也按 RunPod 习惯写的

### 输出上传逻辑

- `runpod.serverless.utils.rp_upload`
- 一部分 S3 / RunPod URL 清洗逻辑

## 哪些部分是平台无关的

- workflow 路径标准化
- 输入图片上传到 ComfyUI
- websocket 监控逻辑
- 从 `/view` 拉取图片和视频
- 大部分模型目录约定
- 几乎所有 workflow JSON

## 真正迁平台时最少要保住的能力

1. 容器内本地 ComfyUI 可以通过 HTTP 和 websocket 访问
2. Worker 仍然接收：
   - `workflow`
   - 可选 `images`
3. 输入图片会先上传，再提交 workflow
4. 输出文件还能从 ComfyUI 拉回来
5. 模型挂载卷还能被软链进 ComfyUI 默认路径

## 建议的迁移顺序

### 第一步

先保留 `handler.py` 的主逻辑，只换平台适配层。

### 第二步

把平台相关部分进一步拆出来，例如：

- 请求封装转换
- 输出上传逻辑
- 生命周期控制

### 第三步

用新平台的部署清单替换掉 `.runpod/hub.json` 和对应发布文档。

## 迁移时最容易踩的坑

- websocket 行为没迁全
- 模型挂载路径不同
- GPU 可见设备和 CUDA 初始化时机不同
- 新平台对返回体大小有限制
- 没有 RunPod 那种 worker refresh 能力

## 实操建议

真要迁时，不要先去重写 workflow。

优先保住这几件事：

1. 当前 Worker 输入输出契约
2. 当前容器启动链路
3. 当前模型挂载方式
4. 当前 ComfyUI 调用流程

等这些稳住之后，再考虑做更深的结构重构。
