# 运维说明

## 本地构建

```powershell
cd "E:\Program Files\moshimoshai-image-video-worker"
docker build --platform linux/amd64 -t moshimoshai-image-video-worker:local .
```

## 本地启动

```powershell
docker-compose up
```

地址：

- Worker API: `http://localhost:8000`
- Swagger: `http://localhost:8000/docs`
- ComfyUI: `http://localhost:8188`

## 默认冒烟测试

### SDXL

```powershell
$jsonContent = Get-Content "test_resources\moshimosh_sdxl_runpod.json" -Raw -Encoding UTF8
$response = Invoke-RestMethod -Uri "http://localhost:8000/runsync" -Method Post -Body $jsonContent -ContentType "application/json"
$response | ConvertTo-Json -Depth 10
```

### 当前客户视频工作流

```powershell
$jsonContent = Get-Content "test_resources\API_MoshiMoshAI(VideoGen)(v4)_runpod.json" -Raw -Encoding UTF8
$response = Invoke-RestMethod -Uri "http://localhost:8000/runsync" -Method Post -Body $jsonContent -ContentType "application/json"
$response | ConvertTo-Json -Depth 10
```

## 模型校验

针对挂载卷执行：

```powershell
bash scripts/verify-models.sh /workspace
```

脚本会检查：

- MoshiMosh 图像阶段模型
- MoshiMosh 视频阶段模型
- 共享依赖

## 常见故障分流

### `Workflow validation failed`

含义：

- workflow JSON 和当前节点签名不匹配
- 或 workflow 中的模型名字符串和当前 ComfyUI 暴露的名字不一致

处理：

1. 看报错里的 node ID 和 class type
2. 去 ComfyUI 对照当前节点输入定义
3. 修改 workflow JSON

### `Job processing failed`

含义：

- workflow 已经通过校验
- 但运行时失败了

常见原因：

- 模型缺失
- custom node 运行报错
- ComfyUI 执行期崩溃

处理：

1. 看错误指向的 node type
2. 核对对应模型是否存在
3. 看 Worker 和 ComfyUI 日志

### `ComfyUI unreachable`

含义：

- ComfyUI 没启动成功
- 中途崩了
- `8188` 一直没起来

处理：

1. 看容器日志
2. 看 CUDA 初始化和 OOM
3. 确认 `start.sh` 已经完成软链和启动

## 安全更新 workflow 的方法

1. 保留客户原始导出文件
2. 另外维护一份 Worker 可直接调用的 payload
3. 让 `LoadImage` 文件名和请求图片名一致
4. 对齐当前节点签名
5. 本地冒烟通过后再发布

## 发布前最小检查单

1. 本地 build 成功
2. SDXL payload 成功
3. 当前客户视频 payload 成功
4. 模型校验结果符合预期
5. 镜像 tag 和 workflow 版本有记录
