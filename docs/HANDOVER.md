# 交接说明

## 目的

这个仓库是给接手 MoshiMoshAI 服务的工程师准备的，不要求对方熟悉 ComfyUI，但要求能维护、排障、重建和迁移。

业务链路分两段：

1. `SDXL` 出图或生成关键帧
2. `Wan` 根据输入图生成视频

## 这个服务到底是什么

它不是一个“自由发挥的 ComfyUI 仓库”，而是一个受约束的推理服务，边界主要在：

- 固定的请求输入格式
- 固定的容器启动方式
- 固定的模型目录约定
- 少量经过验证的工作流入口

ComfyUI 只是执行器，真正要维护的是 API 契约、启动链路、模型契约和工作流兼容性。

## 接手人至少要能独立完成的事

1. 本地构建并启动容器
2. 跑通默认 SDXL 请求
3. 跑通当前客户视频请求
4. 区分“模型缺失”和“工作流校验失败”
5. 替换一个工作流并修到能跑
6. 重新构建和发布镜像
7. 在未来迁移到别的平台

## 先读什么

1. [ARCHITECTURE.md](./ARCHITECTURE.md)
2. [OPERATIONS.md](./OPERATIONS.md)
3. [WORKFLOW-CONTRACT.md](./WORKFLOW-CONTRACT.md)
4. [PLATFORM-MIGRATION.md](./PLATFORM-MIGRATION.md)

## 当前默认入口

主入口：

- `test_resources/moshimosh_sdxl_runpod.json`
- `test_resources/API_MoshiMoshAI(VideoGen)(v4)_runpod.json`

当前客户原始文件：

- `test_resources/API_MoshiMoshAI(VideoGen)(v4).json`

回归和历史参考：

- `test_resources/moshimosh_videogen_runpod.json`
- `test_resources/API_MoshiMoshAI(VideoGen) (2).json`
- `test_resources/archive/`

## 需要分清的四层边界

### 平台层

- `Dockerfile`
- `src/start.sh`
- `.runpod/hub.json`
- 环境变量
- volume 挂载方式

### Worker 层

- `handler.py`
- 请求校验
- 图片上传
- workflow 提交
- websocket 监控
- 输出封装

### Workflow 层

- `test_resources/*.json`
- 节点参数签名
- `LoadImage` 文件名约定
- 模型名字符串

### 资源层

- `/runpod-volume/models/...`
- 镜像里安装的 custom nodes
- BLIP / Florence 之类缓存与下载物

## 最常见的坏法

- workflow 里引用的模型名和当前挂载卷不一致
- custom node 升级后，节点输入签名变了
- `LoadImage` 文件名和 `input.images[].name` 不一致
- 某些节点写死了 ComfyUI 默认模型路径
- 平台迁移时只迁 HTTP，没有保留 websocket 行为

## 交接时建议一起给出去的东西

- 这个仓库
- 当前镜像名和 tag
- 当前模型目录说明，或者一套可重建的下载方案
- 一份成功的 SDXL 请求样例
- 一份成功的视频请求样例
- 一次简短的 walk-through
