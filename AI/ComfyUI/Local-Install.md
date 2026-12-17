# Install ComfyUI Locally on Windows

ComfyUI is a powerful and flexible node-based interface for running AI models locally, giving you full control over complex workflows.

There are two ways to install ComfyUI on Windows:

* **ComfyUI Desktop:** An installer-based application available from [comfy.org/download](https://comfy.org/download).
* **Portable package:** A self-contained folder with an embedded Python. This document uses the portable package.

## Portable Installation

Visit the official ComfyUI GitHub [releases](https://github.com/Comfy-Org/ComfyUI/releases) page, scroll down to the "Assets" section and download `ComfyUI_windows_portable_nvidia.7z`.

Use a tool like 7-Zip to extract the archive to an easy-to-remember location, such as `C:\ComfyUI`. The extracted folder structure looks like this:

```text
C:\ComfyUI
├── ComfyUI\                 # Application folder (models, custom_nodes, output ...)
├── python_embeded\          # Embedded Python
├── run_cpu.bat
└── run_nvidia_gpu.bat
```

Double-click `run_nvidia_gpu.bat` to start ComfyUI. The UI opens at `http://127.0.0.1:8188`.

## ComfyUI-Manager

ComfyUI-Manager is an extension that lets you install, remove, enable or disable custom nodes and models directly from within ComfyUI. It also provides a central hub to access tools, updates and community resources.

```bat
cd C:\ComfyUI\ComfyUI\custom_nodes
git clone https://github.com/Comfy-Org/ComfyUI-Manager comfyui-manager
```

Restart ComfyUI after the installation. The **Manager** button appears in the top menu.

### Recommended Models (Manager → Model Manager)

* RealESRGAN x4 Upscaler Model
* 4x UltraSharp Upscaler Model
* 4x_NMKD-Siax_200k
* face_yolov8m (bbox)

### Recommended Custom Nodes (Manager → Custom Nodes Manager)

* ComfyUI Impact Pack (Dr.Lt.Data)
* ComfyUI Impact Subpack (Dr.Lt.Data)
* ComfyUI-GGUF (City96)

## Using Models Outside the ComfyUI Folder

ComfyUI expects models in specific folders such as `models/checkpoints`, `models/vae`, etc. To use models stored elsewhere (for example a shared drive used by several UIs), either configure extra model paths or create symbolic links.

### Option 1: extra_model_paths.yaml (Recommended)

ComfyUI ships with an example file named `extra_model_paths.yaml.example` in the application folder (`C:\ComfyUI\ComfyUI\`). Copy it as `extra_model_paths.yaml` **in the same folder** and edit it. ComfyUI loads it at startup.

The following example uses `T:/Models` as the central model folder:

```yaml
comfyui:
  base_path: T:/Models
  # is_default: these folders are listed first and used as the default download location
  is_default: true
  checkpoints: checkpoints
  clip: clip
  clip_vision: clip_vision
  configs: configs
  controlnet: controlnet
  diffusion_models: |
    diffusion_models
    unet
  embeddings: embeddings
  loras: loras
  upscale_models: upscale_models
  vae: vae
  text_encoders: text_encoders
```

Paths are relative to `base_path`. If `base_path` points to an existing ComfyUI installation, use `models/checkpoints`, `models/vae` etc. instead.

To share models with Automatic1111 (stable-diffusion-webui), add an `a111` section to the same file:

```yaml
a111:
  base_path: path/to/stable-diffusion-webui/
  checkpoints: models/Stable-diffusion
  configs: models/Stable-diffusion
  vae: models/VAE
  loras: |
    models/Lora
    models/LyCORIS
  upscale_models: |
    models/ESRGAN
    models/RealESRGAN
    models/SwinIR
  embeddings: embeddings
  hypernetworks: models/hypernetworks
  controlnet: models/ControlNet
```

The complete list of supported keys is in the original [extra_model_paths.yaml.example](https://github.com/Comfy-Org/ComfyUI/blob/master/extra_model_paths.yaml.example).

### Option 2: Symbolic Links

Create a symbolic link from inside the ComfyUI models folder to your external folder.

```bat
:: Windows (Command Prompt as Administrator)
mklink /D "C:\ComfyUI\ComfyUI\models\checkpoints\external" "T:\Models\checkpoints"
```

```bash
# Linux / macOS
ln -s /your/external/checkpoints /path/to/ComfyUI/models/checkpoints/external
```

## References

* https://github.com/Comfy-Org/ComfyUI
* https://github.com/Comfy-Org/ComfyUI/releases
* https://github.com/Comfy-Org/ComfyUI-Manager
* https://www.nextdiffusion.ai/tutorials/how-to-run-comfyui-locally
* https://civitai.com/
* https://www.youtube.com/watch?v=g74Cq9Ip2ik
