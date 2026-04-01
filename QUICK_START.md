# 快速开始

这个仓库对应 MoshiMoshAI 的一体化流程：

- `SDXL` 负责图片 / 关键帧
- `Wan` 负责视频

## 1. 构建镜像

```powershell
cd "E:\Program Files\moshimoshai-image-video-worker"
docker build --platform linux/amd64 -t moshimoshai-image-video-worker:local .
```

## 2. 准备本地目录

```powershell
New-Item -ItemType Directory -Force -Path ".\data\comfyui\output"
New-Item -ItemType Directory -Force -Path ".\data\runpod-volume"
```

## 3. 启动服务

```powershell
docker-compose up
```

服务地址：

- ComfyUI: `http://localhost:8188`
- Worker API: `http://localhost:8000`
- Swagger UI: `http://localhost:8000/docs`

## 4. 跑默认工作流

默认 payload：

- `test_resources/moshimosh_sdxl_runpod.json`
- `test_resources/API_MoshiMoshAI(VideoGen)(v4)_runpod.json`

### 用 Swagger

1. 打开 `http://localhost:8000/docs`
2. 使用 `/runsync`
3. 粘贴默认 JSON
4. 执行

### 用 PowerShell

```powershell
$jsonContent = Get-Content "test_resources\moshimosh_sdxl_runpod.json" -Raw -Encoding UTF8
$response = Invoke-RestMethod -Uri "http://localhost:8000/runsync" -Method Post -Body $jsonContent -ContentType "application/json"
$response | ConvertTo-Json -Depth 10
```

如果要测试当前客户视频工作流，把文件换成：

`test_resources\API_MoshiMoshAI(VideoGen)(v4)_runpod.json`

## 5. 校验模型

```powershell
bash scripts/verify-models.sh /workspace
```

脚本会分别检查：

- 图像阶段模型
- 视频阶段模型
- 共享依赖

## 6. 交接时只看这些文档

- `docs/HANDOVER.md`
- `docs/ARCHITECTURE.md`
- `docs/OPERATIONS.md`
- `docs/WORKFLOW-CONTRACT.md`
- `docs/PLATFORM-MIGRATION.md`

## 7. 停止服务

```powershell
docker-compose down
```
