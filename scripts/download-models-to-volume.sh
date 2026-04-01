#!/bin/bash
# Batch download ComfyUI models to a mounted Network Volume.
# Usage:
#   bash scripts/download-models-to-volume.sh [VOLUME_PATH] [PROFILE]
# Arguments:
#   VOLUME_PATH: mount root, default /workspace
#   PROFILE: latest_workflow | full (default: latest_workflow)
# Examples:
#   bash scripts/download-models-to-volume.sh /workspace latest_workflow
#   bash scripts/download-models-to-volume.sh /runpod-volume full
#
# Path auto-detection:
# - if /workspace/storage exists => use /workspace/storage/models
# - otherwise => use /workspace/models

# Normalize CRLF line endings when edited on Windows
if command -v sed &> /dev/null; then
    # Repair CRLF in this script file
    if grep -q $'\r' "$0" 2>/dev/null; then
        sed -i 's/\r$//' "$0" 2>/dev/null || true
    fi
fi

set -e

# Resolve model directory
VOLUME_PATH="${1:-/workspace}"
PROFILE="${2:-latest_workflow}"
if [ -d "$VOLUME_PATH/storage" ]; then
    MODELS_DIR="$VOLUME_PATH/storage/models"
    echo "Detected storage directory, using: $MODELS_DIR"
else
    MODELS_DIR="$VOLUME_PATH/models"
    echo "Using standard path: $MODELS_DIR"
fi

echo "=========================================="
echo "ComfyUI model download script"
echo "Profile: $PROFILE"
echo "=========================================="
echo "Target path: $MODELS_DIR"
echo ""

# Validate volume mount
if [ ! -d "$VOLUME_PATH" ]; then
    echo "Error: Volume path does not exist: $VOLUME_PATH"
    echo "Please confirm the Network Volume is mounted."
    exit 1
fi

# Create directory structure
echo "Creating directory structure..."
mkdir -p "$MODELS_DIR/checkpoints/SDXL"
mkdir -p "$MODELS_DIR/checkpoints/Wan2.2"
mkdir -p "$MODELS_DIR/clip"
mkdir -p "$MODELS_DIR/clip_vision/wan"
mkdir -p "$MODELS_DIR/ipadapter"
mkdir -p "$MODELS_DIR/pulid"
mkdir -p "$MODELS_DIR/insightface/models"
mkdir -p "$MODELS_DIR/insightface"
mkdir -p "$MODELS_DIR/reswapper"
mkdir -p "$MODELS_DIR/hyperswap"
mkdir -p "$MODELS_DIR/facerestore_models"
mkdir -p "$MODELS_DIR/facedetection"
mkdir -p "$MODELS_DIR/upscale_models"
mkdir -p "$MODELS_DIR/loras/SDXL"
mkdir -p "$MODELS_DIR/loras/Wan2.2"
mkdir -p "$MODELS_DIR/blip"
mkdir -p "$MODELS_DIR/diffusion_models"
mkdir -p "$MODELS_DIR/vae"
mkdir -p "$MODELS_DIR/prompt_generator/MiniCPM-V-2_6-int4"
mkdir -p "$MODELS_DIR/ultralytics/bbox"
mkdir -p "$MODELS_DIR/sams"
mkdir -p "$MODELS_DIR/vfi"
mkdir -p "$MODELS_DIR/LLM"
echo "Directory structure ready."
echo ""

# Download helper:
# - skip when target already exists and is non-empty
# - download into .part then atomically move to avoid broken files
download_file() {
    local url=$1
    local output_path=$2
    local description=$3
    local tmp_path="${output_path}.part"
    
    mkdir -p "$(dirname "$output_path")"
    if [ -s "$output_path" ]; then
        echo "Skip (already exists): $description"
        return 0
    fi

    echo "Download: $description"
    rm -f "$tmp_path"
    wget --show-progress --progress=bar:force -c -O "$tmp_path" "$url"
    test -s "$tmp_path"
    mv -f "$tmp_path" "$output_path"
}

# Minimal set for the latest production workflow:
# API_MoshiMoshAI(VideoGen)(v4).json
if [ "$PROFILE" = "latest_workflow" ]; then
    echo "=========================================="
    echo "PROFILE=latest_workflow: download only required models"
    echo "=========================================="

    download_file \
        "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors" \
        "$MODELS_DIR/clip/umt5_xxl_fp8_e4m3fn_scaled.safetensors" \
        "Wan2.1 text encoder (umt5_xxl_fp8_e4m3fn_scaled)"

    download_file \
        "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors" \
        "$MODELS_DIR/vae/wan_2.1_vae.safetensors" \
        "Wan2.1 VAE"

    download_file \
        "https://civitai.com/api/download/models/2555640?type=Model&format=SafeTensor&size=full&fp=fp8&token=da9c68a812ddbd35562e160050152591" \
        "$MODELS_DIR/diffusion_models/DaSiWaV9HIGH.safetensors" \
        "Wan2.1 UNet (DaSiWaV9HIGH)"

    download_file \
        "https://civitai.com/api/download/models/2555652?type=Model&format=SafeTensor&size=full&fp=fp8&token=da9c68a812ddbd35562e160050152591" \
        "$MODELS_DIR/diffusion_models/DaSiWaV9LOW.safetensors" \
        "Wan2.1 UNet (DaSiWaV9LOW)"

    download_file \
        "https://civitai.com/api/download/models/2073605?type=Model&format=SafeTensor&token=da9c68a812ddbd35562e160050152591" \
        "$MODELS_DIR/loras/GeneralHIGH.safetensors" \
        "Wan2.1 LoRA (GeneralHIGH)"

    download_file \
        "https://civitai.com/api/download/models/2553151?type=Model&format=SafeTensor&token=da9c68a812ddbd35562e160050152591" \
        "$MODELS_DIR/loras/DR34ML4YHIGH.safetensors" \
        "Wan2.1 LoRA (DR34ML4YHIGH)"

    download_file \
        "https://civitai.com/api/download/models/2176450?type=Model&format=SafeTensor&token=da9c68a812ddbd35562e160050152591" \
        "$MODELS_DIR/loras/CumshotHIGH.safetensors" \
        "Wan2.1 LoRA (CumshotHIGH)"

    download_file \
        "https://civitai.com/api/download/models/2083303?type=Model&format=SafeTensor&token=da9c68a812ddbd35562e160050152591" \
        "$MODELS_DIR/loras/GeneralLOW.safetensors" \
        "Wan2.1 LoRA (GeneralLOW)"

    download_file \
        "https://civitai.com/api/download/models/2553271?type=Model&format=SafeTensor&token=da9c68a812ddbd35562e160050152591" \
        "$MODELS_DIR/loras/DR34ML4YLOW.safetensors" \
        "Wan2.1 LoRA (DR34ML4YLOW)"

    download_file \
        "https://civitai.com/api/download/models/2178869?type=Model&format=SafeTensor&token=da9c68a812ddbd35562e160050152591" \
        "$MODELS_DIR/loras/CumshotLOW.safetensors" \
        "Wan2.1 LoRA (CumshotLOW)"

    download_file \
        "https://github.com/styler00dollar/VSGAN-tensorrt-docker/releases/download/models/rife47.pth" \
        "$MODELS_DIR/vfi/rife47.pth" \
        "RIFE VFI rife47"

    echo ""
    echo "Done (latest_workflow profile)."
    exit 0
fi

# ============================================
# InsightFace AntelopeV2
# ============================================
echo "=========================================="
echo "InsightFace AntelopeV2"
echo "=========================================="

if [ ! -d "$MODELS_DIR/insightface/models/antelopev2" ] || [ -z "$(ls -A "$MODELS_DIR/insightface/models/antelopev2" 2>/dev/null)" ]; then
    echo "InsightFace AntelopeV2..."
    TEMP_ZIP="/tmp/antelopev2.zip"
    wget -q --show-progress -nc -O "$TEMP_ZIP" "https://huggingface.co/MonsterMMORPG/tools/resolve/main/antelopev2.zip" || true
    if [ -f "$TEMP_ZIP" ]; then
        unzip -q "$TEMP_ZIP" -d "$MODELS_DIR/insightface/models/"
        rm "$TEMP_ZIP"
        echo "InsightFace AntelopeV2 downloaded and extracted."
    fi
else
    echo "InsightFace AntelopeV2 already exists, skipping."
fi

echo ""

# ============================================
# Checkpoint
# ============================================
echo "=========================================="
echo "Checkpoint"
echo "=========================================="

download_file \
    "https://huggingface.co/datasets/Robin9527/LoRA/resolve/main/SDXL/ultraRealisticByStable_v20FP16.safetensors" \
    "$MODELS_DIR/checkpoints/SDXL/ultraRealisticByStable_v20FP16.safetensors" \
    "SDXL Checkpoint (ultraRealistic)"

download_file \
    "https://civitai.com/api/download/models/2514310?type=Model&format=SafeTensor&size=pruned&fp=fp16" \
    "$MODELS_DIR/checkpoints/SDXL/WAIillustriousSDXL.safetensors" \
    "SDXL Checkpoint (WAIillustrious)"

download_file \
    "https://civitai.com/api/download/models/2328744?type=Model&format=SafeTensor&size=full&fp=fp16&token=da9c68a812ddbd35562e160050152591" \
    "$MODELS_DIR/checkpoints/SDXL/RealMixPony.safetensors" \
    "SDXL Checkpoint (RealMixPony)"

download_file \
    "https://huggingface.co/Phr00t/WAN2.2-14B-Rapid-AllInOne/resolve/main/v10/wan2.2-i2v-rapid-aio-v10-nsfw.safetensors" \
    "$MODELS_DIR/checkpoints/Wan2.2/wan2.2-i2v-rapid-aio-v10-nsfw.safetensors" \
    "WAN2.2 Checkpoint"

echo ""

# ============================================
# CLIP Vision PuLID
# ============================================
echo "=========================================="
echo "CLIP Vision PuLID"
echo "=========================================="

download_file \
    "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/clip_vision/clip_vision_h.safetensors" \
    "$MODELS_DIR/clip_vision/wan/clip_vision_h.safetensors" \
    "CLIP Vision (WAN)"

download_file \
    "https://huggingface.co/h94/IP-Adapter/resolve/main/models/image_encoder/model.safetensors" \
    "$MODELS_DIR/clip_vision/CLIP-ViT-H-14-laion2B-s32B-b79K.safetensors" \
    "CLIP Vision (IP-Adapter)"

download_file \
    "https://huggingface.co/huchenlei/ipadapter_pulid/resolve/main/ip-adapter_pulid_sdxl_fp16.safetensors" \
    "$MODELS_DIR/pulid/ip-adapter_pulid_sdxl_fp16.safetensors" \
    "PuLID IP-Adapter"

download_file \
    "https://huggingface.co/h94/IP-Adapter/resolve/main/sdxl_models/ip-adapter-plus_sdxl_vit-h.safetensors" \
    "$MODELS_DIR/ipadapter/ip-adapter-plus_sdxl_vit-h.safetensors" \
    "IP-Adapter Plus (SDXL)"

download_file \
    "https://huggingface.co/h94/IP-Adapter/resolve/main/sdxl_models/ip-adapter-plus-face_sdxl_vit-h.safetensors" \
    "$MODELS_DIR/ipadapter/ip-adapter-plus-face_sdxl_vit-h.safetensors" \
    "IP-Adapter Plus Face (SDXL)"

echo ""

# ============================================
# ReActor HyperSwap
# ============================================
echo "=========================================="
echo "ReActor HyperSwap"
echo "=========================================="

# ComfyUI-ReActor https://github.com/Gourieff/ComfyUI-ReActor
# - swap_model inswapper_128.onnx
# - inswapper_128.onnx ComfyUI/models/insightface/
# - ReActor folder_paths.get_folder_paths insightface .onnx
# - reswapper_128.onnx ComfyUI/models/reswapper/

# inswapper_128.onnx insightface wap_model
download_file \
    "https://huggingface.co/datasets/Gourieff/ReActor/resolve/main/models/inswapper_128.onnx" \
    "$MODELS_DIR/insightface/inswapper_128.onnx" \
    "ReActor inswapper insightface - swap_model"

# reswapper_128.onnx reswapper
download_file \
    "https://huggingface.co/datasets/Gourieff/ReActor/resolve/main/models/reswapper_128.onnx" \
    "$MODELS_DIR/reswapper/reswapper_128.onnx" \
    "ReActor reswapper"

#
echo "ReActor ..."
if [ -f "$MODELS_DIR/insightface/inswapper_128.onnx" ]; then
    echo "inswapper_128.onnx found in insightface/ (used by swap_model)"
    ls -lh "$MODELS_DIR/insightface/inswapper_128.onnx" | awk '{print "  size: " $5}'
else
    echo "Warning: inswapper_128.onnx missing (required for swap_model)"
fi

if [ -f "$MODELS_DIR/reswapper/reswapper_128.onnx" ]; then
    echo "reswapper_128.onnx found in reswapper/"
    ls -lh "$MODELS_DIR/reswapper/reswapper_128.onnx" | awk '{print "  size: " $5}'
else
    echo "Warning: reswapper_128.onnx missing"
fi

# insightface .onnx
echo "Listing .onnx files in insightface directory (used by ReActor swap_model):"
find "$MODELS_DIR/insightface" -maxdepth 1 -name "*.onnx" -type f 2>/dev/null | head -10 || echo ".onnx"

download_file \
    "https://huggingface.co/facefusion/models-3.3.0/resolve/main/hyperswap_1a_256.onnx" \
    "$MODELS_DIR/hyperswap/hyperswap_1a_256.onnx" \
    "HyperSwap 1a"

download_file \
    "https://huggingface.co/facefusion/models-3.3.0/resolve/main/hyperswap_1b_256.onnx" \
    "$MODELS_DIR/hyperswap/hyperswap_1b_256.onnx" \
    "HyperSwap 1b"

download_file \
    "https://huggingface.co/facefusion/models-3.3.0/resolve/main/hyperswap_1c_256.onnx" \
    "$MODELS_DIR/hyperswap/hyperswap_1c_256.onnx" \
    "HyperSwap 1c"

echo ""

# ============================================
# Face restore and upscale models
# ============================================
echo "=========================================="
echo "Face restore and upscale models"
echo "=========================================="

download_file \
    "https://huggingface.co/ai-forever/Real-ESRGAN/resolve/main/RealESRGAN_x2.pth" \
    "$MODELS_DIR/upscale_models/RealESRGAN_x2.pth" \
    "RealESRGAN x2"

download_file \
    "https://huggingface.co/datasets/Gourieff/ReActor/resolve/main/models/facerestore_models/GFPGANv1.4.pth" \
    "$MODELS_DIR/facerestore_models/GFPGANv1.4.pth" \
    "GFPGAN v1.4"

download_file \
    "https://huggingface.co/datasets/Gourieff/ReActor/resolve/main/models/facerestore_models/GPEN-BFR-512.onnx" \
    "$MODELS_DIR/facerestore_models/GPEN-BFR-512.onnx" \
    "GPEN-BFR-512"

echo ""

# ============================================
# FaceDetailer
# ============================================
echo "=========================================="
echo "FaceDetailer"
echo "=========================================="

download_file \
    "https://huggingface.co/Bingsu/adetailer/resolve/main/face_yolov8m.pt" \
    "$MODELS_DIR/ultralytics/bbox/face_yolov8m.pt" \
    "Face YOLOv8m (Ultralytics)"

download_file \
    "https://github.com/xinntao/facexlib/releases/download/v0.1.0/detection_Resnet50_Final.pth" \
    "$MODELS_DIR/facedetection/detection_Resnet50_Final.pth" \
    "Face Detection ResNet50"

download_file \
    "https://github.com/sczhou/CodeFormer/releases/download/v0.1.0/parsing_parsenet.pth" \
    "$MODELS_DIR/facedetection/parsing_parsenet.pth" \
    "Face Parsing ParseNet"

echo ""

# ============================================
# RIFE VFI
# ============================================
echo "=========================================="
echo "RIFE VFI"
echo "=========================================="

download_file \
    "https://github.com/styler00dollar/VSGAN-tensorrt-docker/releases/download/models/rife47.pth" \
    "$MODELS_DIR/vfi/rife47.pth" \
    "RIFE VFI rife47"

echo ""

# ============================================
# LoRA SDXL
# ============================================
echo "=========================================="
echo "LoRA SDXL"
echo "=========================================="

download_file \
    "https://huggingface.co/datasets/Robin9527/LoRA/resolve/main/SDXL/subtle-analsex-xl3.safetensors" \
    "$MODELS_DIR/loras/SDXL/subtle-analsex-xl3.safetensors" \
    "SDXL LoRA: subtle-analsex-xl3"

download_file \
    "https://huggingface.co/datasets/Robin9527/LoRA/resolve/main/SDXL/LCMV2-PONYplus-PAseer.safetensors" \
    "$MODELS_DIR/loras/SDXL/LCMV2-PONYplus-PAseer.safetensors" \
    "SDXL LoRA: LCMV2-PONYplus-PAseer"

echo ""

# ============================================
# LoRA Wan2.2
# ============================================
echo "=========================================="
echo "LoRA Wan2.2"
echo "=========================================="

# Wan2.2 LoRA Dockerfile
declare -a wan22_loras=(
    "DR34MJOB_I2V_14b_HighNoise.safetensors"
    "DR34MJOB_I2V_14b_LowNoise.safetensors"
    "W22_NSFW_Posing_Nude_i2v_HN_v1.safetensors"
    "W22_NSFW_Posing_Nude_i2v_LN_v1.safetensors"
    "huge-titfuck-high.safetensors"
    "huge-titfuck-low.safetensors"
    "mql_massage_tits_wan22_i2v_v1_high_noise.safetensors"
    "mql_massage_tits_wan22_i2v_v1_low_noise.safetensors"
    "nsfw_wan_14b_spooning_leg_lifted_sex_position.safetensors"
    "pworship_high_noise.safetensors"
    "pworship_low_noise.safetensors"
    "spanking_for_wan_v1_e128.safetensors"
    "sockjob_wan_v1.safetensors"
    "wan-thiccum-v3.safetensors"
    "wan2.2-i2v-high-oral-insertion-v1.0.safetensors"
    "wan2.2-i2v-low-oral-insertion-v1.0.safetensors"
    "wan22-jellyhips-i2v-13epoc-high-k3nk.safetensors"
    "wan22-jellyhips-i2v-23epoc-low-k3nk.safetensors"
    "wan_shoejob_footjob_14B_v10_e15.safetensors"
    "zurimix-high-i2v.safetensors"
    "zurimix-low-i2v.safetensors"
)

for lora in "${wan22_loras[@]}"; do
    download_file \
        "https://huggingface.co/datasets/Robin9527/LoRA/resolve/main/Wan22/$lora" \
        "$MODELS_DIR/loras/Wan2.2/$lora" \
        "Wan2.2 LoRA: $lora"
done

echo ""


# ============================================
# MiniCPM-V-2_6-int4 huggingface_hub
# ============================================
echo "=========================================="
echo "MiniCPM-V-2_6-int4"
echo "=========================================="

if command -v python3 &> /dev/null; then
    # huggingface_hub
    echo "huggingface_hub .."
    continue_section=false
    if ! python3 -c "import huggingface_hub" 2>/dev/null; then
        echo "huggingface_hub ..."
        if pip install --quiet huggingface_hub 2>/dev/null || pip3 install --quiet huggingface_hub 2>/dev/null; then
            echo "huggingface_hub"
            continue_section=true
        else
            echo "huggingface_hub MiniCPM-V-2_6-int4"
            echo "Hint: pip install huggingface_hub"
        fi
    else
        echo "huggingface_hub is already installed."
        continue_section=true
    fi
    
    if [ "$continue_section" = "true" ]; then
    
    echo "Python huggingface_hub MiniCPM-V-2_6-int4 ..."
    python3 << PYTHON_SCRIPT
from huggingface_hub import snapshot_download
import os

model_dir = '$MODELS_DIR/prompt_generator/MiniCPM-V-2_6-int4'
os.makedirs(model_dir, exist_ok=True)

print('MiniCPM-V-2_6-int4 ...')
try:
    snapshot_download(
        repo_id='openbmb/MiniCPM-V-2_6-int4',
        local_dir=model_dir
    )
    print('MiniCPM-V-2_6-int4')
except Exception as e:
    print(f'Download failed: {e}')
    print(': pip install huggingface_hub')
PYTHON_SCRIPT
    fi
else
    echo "Python3 MiniCPM-V-2_6-int4"
    echo "Hint: install Python3 and huggingface_hub: pip install huggingface_hub"
fi

echo ""

# ============================================
# BLIP transformers
# ============================================
echo "=========================================="
echo "BLIP"
echo "=========================================="

if command -v python3 &> /dev/null; then
    # transformers
    echo "transformers .."
    continue_section=false
    if ! python3 -c "import transformers" 2>/dev/null; then
        echo "transformers ..."
        if pip install --quiet transformers 2>/dev/null || pip3 install --quiet transformers 2>/dev/null; then
            echo "transformers"
            continue_section=true
        else
            echo "transformers BLIP"
            echo "Hint: pip install transformers"
        fi
    else
        echo "transformers is already installed."
        continue_section=true
    fi
    
    if [ "$continue_section" = "true" ]; then
        # hf_transfer
        if [ "$HF_HUB_ENABLE_HF_TRANSFER" = "1" ] && ! python3 -c "import hf_transfer" 2>/dev/null; then
            echo "HF_HUB_ENABLE_HF_TRANSFER 1 hf_transfer..."
            pip install --quiet hf_transfer 2>/dev/null || pip3 install --quiet hf_transfer 2>/dev/null || {
                echo "hf_transfer install failed; disabling fast transfer mode."
                export HF_HUB_ENABLE_HF_TRANSFER=0
            }
        fi
        
        echo "Python transformers BLIP ..."
        python3 << PYTHON_SCRIPT
from transformers import BlipProcessor, BlipForConditionalGeneration, BlipForQuestionAnswering
import os

blip_cache = '$MODELS_DIR/blip'
# Hugging Face
os.environ['HF_HUB_CACHE'] = blip_cache
os.environ['TRANSFORMERS_CACHE'] = blip_cache
os.environ['HF_HOME'] = blip_cache
os.environ['HUGGINGFACE_HUB_CACHE'] = blip_cache

# hf_transfer
if os.environ.get('HF_HUB_ENABLE_HF_TRANSFER') == '1':
    try:
        import hf_transfer
    except ImportError:
        os.environ['HF_HUB_ENABLE_HF_TRANSFER'] = '0'

print('BLIP ...')
processor_caption = BlipProcessor.from_pretrained('Salesforce/blip-image-captioning-base', cache_dir=blip_cache)
model_caption = BlipForConditionalGeneration.from_pretrained('Salesforce/blip-image-captioning-base', cache_dir=blip_cache)
print('BLIP model download and verification completed')

print('BLIP VQA ...')
processor_vqa = BlipProcessor.from_pretrained('Salesforce/blip-vqa-base', cache_dir=blip_cache)
model_vqa = BlipForQuestionAnswering.from_pretrained('Salesforce/blip-vqa-base', cache_dir=blip_cache)
print('BLIP VQA')

#
import glob
model_dirs = glob.glob(os.path.join(blip_cache, 'models--Salesforce--*'))
print(f'Found {len(model_dirs)} model directories:')
for model_dir in model_dirs:
    print(f'  - {model_dir}')

print('BLIP model download and verification completed')
PYTHON_SCRIPT
    fi
else
    echo "Python3 BLIP"
    echo "Python3 not found; skipping BLIP model download."
fi

echo ""

# ============================================
# Florence-2
# ============================================
echo "=========================================="
echo "Florence-2 model"
echo "=========================================="

if command -v python3 &> /dev/null; then
    echo "huggingface_hub .."
    continue_section=false
    if ! python3 -c "import huggingface_hub" 2>/dev/null; then
        echo "huggingface_hub ..."
        if pip install --quiet huggingface_hub 2>/dev/null || pip3 install --quiet huggingface_hub 2>/dev/null; then
            echo "huggingface_hub"
            continue_section=true
        else
            echo "huggingface_hub Florence-2"
            echo "Hint: pip install huggingface_hub"
        fi
    else
        echo "huggingface_hub is already installed."
        continue_section=true
    fi
    
    if [ "$continue_section" = "true" ]; then
        echo "Python huggingface_hub Florence-2 ..."
        python3 << PYTHON_SCRIPT
from huggingface_hub import snapshot_download
import os

model_dir = '$MODELS_DIR/LLM'
os.makedirs(model_dir, exist_ok=True)

print('Florence-2-large-PromptGen-v2.0 ...')
try:
    snapshot_download(
        repo_id='MiaoshouAI/Florence-2-large-PromptGen-v2.0',
        local_dir=model_dir,
        local_dir_use_symlinks=False,
        ignore_patterns=["*.msgpack", "*.h5", "*.ot"]
    )
    print('Florence-2')
except Exception as e:
    print(f'Download failed: {e}')
    print(': pip install huggingface_hub')
PYTHON_SCRIPT
    fi
else
    echo "Python3 Florence-2"
    echo "Python3 not found; skipping Florence-2 model download."
fi

echo ""

# ============================================
# Completed
# ============================================
echo "=========================================="
echo "Download completed"
echo "=========================================="
echo ""
echo "Model storage path: $MODELS_DIR"
echo ""
echo "Directory preview:"
if command -v tree &> /dev/null; then
    tree -L 3 "$MODELS_DIR" 2>/dev/null || find "$MODELS_DIR" -type d -maxdepth 3 | head -30
else
    find "$MODELS_DIR" -type d -maxdepth 3 | sort | head -30
fi
echo ""
echo "File stats:"
echo "  Checkpoints: $(find "$MODELS_DIR/checkpoints" -type f 2>/dev/null | wc -l) files"
echo "  LoRAs: $(find "$MODELS_DIR/loras" -type f 2>/dev/null | wc -l) files"
echo "  Other models: $(find "$MODELS_DIR" -type f -not -path '*/checkpoints/*' -not -path '*/loras/*' 2>/dev/null | wc -l) files"
echo ""
echo "Next steps:"
echo "1. Verify model files are complete."
echo "2. Attach this Network Volume in your Endpoint config."
echo "3. Deploy and start the service."
echo ""
