# MoshiMoshAI 图像与视频 Worker

这是给接手工程师使用的交接仓库，用于维护 MoshiMoshAI 的图像与视频生成服务。

当前业务链路分两段：

- `SDXL` 负责出图和关键帧
- `Wan` 负责从输入图生成视频

ComfyUI 只是底层执行引擎，不是交接边界。真正需要维护的是：

- `handler.py` 里的请求与返回契约
- `src/start.sh` 里的启动与模型挂载逻辑
- `Dockerfile` 里的镜像与自定义节点依赖
- `test_resources/` 里的工作流入口
- `docs/` 里的交接文档

## 先看这里

接手时按这个顺序读：

1. [docs/HANDOVER.md](./docs/HANDOVER.md)
2. [docs/ARCHITECTURE.md](./docs/ARCHITECTURE.md)
3. [docs/OPERATIONS.md](./docs/OPERATIONS.md)
4. [docs/WORKFLOW-CONTRACT.md](./docs/WORKFLOW-CONTRACT.md)
5. [docs/PLATFORM-MIGRATION.md](./docs/PLATFORM-MIGRATION.md)

## 当前默认入口

默认测试入口在 [test_resources](./test_resources)：

- `test_resources/moshimosh_sdxl_runpod.json`
  - 默认 SDXL 出图请求
- `test_resources/API_MoshiMoshAI(VideoGen)(v4)_runpod.json`
  - 当前客户版本的视频工作流，已经包成 RunPod 输入格式
- `test_resources/API_MoshiMoshAI(VideoGen)(v4).json`
  - 客户原始导出文件，保留用于追溯

历史参考仍然保留，但不是默认入口：

- `test_resources/moshimosh_videogen_runpod.json`
- `test_resources/API_MoshiMoshAI(VideoGen) (2).json`
- `test_resources/archive/`

## 本地启动

```powershell
cd "E:\Program Files\moshimoshai-image-video-worker"
docker build --platform linux/amd64 -t moshimoshai-image-video-worker:local .
docker-compose up
```

本地服务地址：

- Worker API: `http://localhost:8000`
- Swagger: `http://localhost:8000/docs`
- ComfyUI: `http://localhost:8188`

最小请求结构：

```json
{
  "input": {
    "workflow": { "...": "ComfyUI workflow JSON" },
    "images": [
      {
        "name": "test_img.jpg",
        "image": "https://example.com/input.jpg"
      }
    ]
  }
}
```

`input.images[].name` 必须和工作流里 `LoadImage` 节点使用的文件名一致。

## 运行时模型分组

### 图像阶段

- `models/checkpoints/SDXL/RealMixPony.safetensors`
- `models/checkpoints/SDXL/WAIillustriousSDXL.safetensors`
- `models/checkpoints/SDXL/ultraRealisticByStable_v20FP16.safetensors`
- `models/ipadapter/ip-adapter-plus_sdxl_vit-h.safetensors`
- `models/ipadapter/ip-adapter-plus-face_sdxl_vit-h.safetensors`
- `models/clip_vision/CLIP-ViT-H-14-laion2B-s32B-b79K.safetensors`

### 视频阶段

- `models/unet/DaSiWaV9HIGH.safetensors`
- `models/unet/DaSiWaV9LOW.safetensors`
- `models/clip/umt5_xxl_fp8_e4m3fn_scaled.safetensors`
- `models/vae/wan_2.1_vae.safetensors`
- `models/loras/GeneralHIGH.safetensors`
- `models/loras/DR34ML4YHIGH.safetensors`
- `models/loras/CumshotHIGH.safetensors`
- `models/loras/GeneralLOW.safetensors`
- `models/loras/DR34ML4YLOW.safetensors`
- `models/loras/CumshotLOW.safetensors`
- `models/vfi/rife47.pth`

可用下面的脚本校验挂载卷里的模型：

```powershell
bash scripts/verify-models.sh /workspace
```

## 平台定位

当前实现偏向 RunPod Serverless，但服务契约本身比较简单：

- 输入：`{"input": {"workflow": ..., "images": [...]}}`
- 执行：容器内本地启动 ComfyUI，Worker 通过 HTTP + websocket 调用
- 输出：图片或视频，以 base64 或 S3 URL 返回

也就是说，后续换平台主要改的是启动与部署层，不是业务逻辑层。详见 [docs/PLATFORM-MIGRATION.md](./docs/PLATFORM-MIGRATION.md)。

## 文档入口

- [QUICK_START.md](./QUICK_START.md)
- [docs/README.md](./docs/README.md)
- [docs/network-volume-setup.md](./docs/network-volume-setup.md)
- [docs/local-testing-and-publish.md](./docs/local-testing-and-publish.md)
