# Workflow 契约

## 目的

这份文档定义“什么样的 workflow 才能通过 Worker 正常运行”。

## 当前认可的入口

### 主入口

- `test_resources/moshimosh_sdxl_runpod.json`
- `test_resources/API_MoshiMoshAI(VideoGen)(v4)_runpod.json`

### 参考入口

- `test_resources/API_MoshiMoshAI(VideoGen)(v4).json`
- `test_resources/moshimosh_videogen_runpod.json`
- `test_resources/API_MoshiMoshAI(VideoGen) (2).json`

## 外层结构要求

Worker 可直接接收的 payload 必须是：

```json
{
  "input": {
    "workflow": {},
    "images": []
  }
}
```

也就是说，纯 ComfyUI 导出文件不能直接拿来跑。

## `LoadImage` 契约

如果 workflow 里有：

```json
{
  "103": {
    "class_type": "LoadImage",
    "inputs": {
      "image": "test_img.jpg"
    }
  }
}
```

那么请求里必须有：

```json
{
  "input": {
    "images": [
      {
        "name": "test_img.jpg",
        "image": "..."
      }
    ]
  }
}
```

文件名不一致，是最常见的问题之一。

## 节点签名兼容性

workflow 能不能跑，取决于当前安装的 custom node 版本。

已知例子：

- `RIFE VFI` 当前需要：
  - `batch_size`
  - `torch_compile`
  - `dtype`

当前仓库里可用的 `dtype` 兼容值是 `float32`。

## 模型名兼容性

即使模型文件存在，只要 workflow 里的字符串和 ComfyUI 当前暴露的模型名不一致，也会校验失败。

例如：

- 错误：`RealMixPony.safetensors`
- 正确：`SDXL/RealMixPony.safetensors`

所以要以 ComfyUI 当前实际列出的名字为准。

## 当前视频 workflow 依赖

当前客户视频工作流至少依赖：

- `umt5_xxl_fp8_e4m3fn_scaled.safetensors`
- `wan_2.1_vae.safetensors`
- `DaSiWaV9HIGH.safetensors`
- `DaSiWaV9LOW.safetensors`
- `GeneralHIGH.safetensors`
- `DR34ML4YHIGH.safetensors`
- `CumshotHIGH.safetensors`
- `GeneralLOW.safetensors`
- `DR34ML4YLOW.safetensors`
- `CumshotLOW.safetensors`
- `rife47.pth`

## 后续接客户新 workflow 时的规则

1. 原始导出文件原样保留
2. 单独做一份 Worker 可直接调用的版本
3. 对齐节点签名
4. 对齐模型名
5. 必须通过 Worker 实测，而不是只在 ComfyUI 页面里看起来能跑
