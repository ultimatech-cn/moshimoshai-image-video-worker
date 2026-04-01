# 架构说明

## 高层流程

1. 平台把请求送到 `handler.py`
2. `handler.py` 校验 `job["input"]`
3. `src/start.sh` 已经在容器里启动了本地 ComfyUI
4. Worker 把输入图片上传到 ComfyUI
5. Worker 通过 HTTP 提交 workflow
6. Worker 通过 websocket 监听执行过程
7. 执行完成后，Worker 从 `/view` 拉取图片或视频
8. Worker 把输出整理成统一结构返回

## 主要组件

### `handler.py`

职责：

- 校验输入
- 规范化 workflow 路径
- 上传输入图片
- 提交 workflow
- 处理 websocket 重连
- 拉取输出媒体
- 可选上传到 S3

这是服务真实的契约边界。以后换平台，优先保住这里的行为。

### `src/start.sh`

职责：

- 提前固定 CUDA 可见设备
- 配置缓存和运行时环境
- 检测模型挂载卷
- 把 volume 下的模型目录软链到 `/comfyui/models/*`
- 给 `rife47.pth` 建特殊软链
- 启动 ComfyUI
- 启动 Worker

这里承载了大量平台和文件系统假设。

### `Dockerfile`

职责：

- 选择基础镜像
- 安装系统依赖
- 安装 Python 依赖
- 克隆所需 custom nodes
- 把 Worker 代码拷进镜像

这里定义了节点版本面。节点仓库一变，workflow 兼容性就可能变。

## 请求契约

Worker 期望的输入结构：

```json
{
  "input": {
    "workflow": {},
    "images": [
      {
        "name": "test_img.jpg",
        "image": "https://example.com/input.jpg"
      }
    ]
  }
}
```

说明：

- `images` 可以为空
- 每个图片对象必须同时有 `name` 和 `image`
- `image` 可以是 base64，也可以是 HTTP(S) URL
- `name` 必须和 workflow 里 `LoadImage` 使用的文件名一致

## 输出契约

Worker 统一返回媒体文件列表：

- `images`
- 列表里的每一项包含：
  - `filename`
  - `type`
  - `data`

即使是视频，也会放在 `images` 数组里，因为 Worker 把所有媒体统一处理。

## 模型路径策略

默认假设模型来自挂载卷，优先路径：

- `/runpod-volume/storage/models`
- `/runpod-volume/models`

`start.sh` 会把这些路径软链到 `/comfyui/models/`。

之所以这样做，是因为有些 custom node 对 `extra_model_paths.yaml` 支持不稳定，直接走 ComfyUI 默认模型路径更可靠。

## 为什么 websocket 很重要

这个 Worker 不是纯 HTTP 提交后轮询一个简单状态。

它依赖 websocket 来区分：

- 临时连接问题
- ComfyUI 完全崩掉
- 执行前就失败的校验错误

所以以后迁平台时，不能只迁 HTTP 部分。
