# Creating an Image with ComfyUI

This document describes how to build a basic text-to-image workflow from an empty canvas. See [Local-Install.md](Local-Install.md) for installation.

## 1. Model

Double-click the canvas and select `Load Checkpoint`. Checkpoint files are loaded from the `models\checkpoints` folder (e.g. `C:\ComfyUI\ComfyUI\models\checkpoints`) or from the paths defined in `extra_model_paths.yaml`.

## 2. Prompt

Double-click the canvas, or drag the `CLIP` output of `Load Checkpoint`, and select `CLIP Text Encode (Prompt)`. This will be the **positive** prompt.

Repeat the step above (or copy the node and paste it with its connections using `Ctrl+Shift+V`) and connect it to the `CLIP` output of `Load Checkpoint`. This will be the **negative** prompt.

## 3. KSampler

1. Drag the `CONDITIONING` output of the positive prompt and select `KSampler`. It is connected to the `positive` input of `KSampler`.
2. Connect the `CONDITIONING` output of the negative prompt to the `negative` input of `KSampler`.
3. Connect the `model` input of `KSampler` to the `MODEL` output of `Load Checkpoint`.
4. Drag the `latent_image` input of `KSampler` and select `Empty Latent Image` (set the width/height here).
5. Drag the `LATENT` output of `KSampler` and select `VAE Decode`.
6. Connect the `vae` input of `VAE Decode` to the `VAE` output of `Load Checkpoint`.

Tip: Set `control after generate` to `fixed` in `KSampler` to keep the same seed between runs.

## 4. Image Preview

Drag the `IMAGE` output of `VAE Decode` and select `Preview Image` (or `Save Image` to write the result to the `output` folder).

## Upscaling an Image

1. Using ComfyUI-Manager, open **Model Manager** and install an upscaler model, for example:
    * RealESRGAN x4 Upscaler Model
    * 4x UltraSharp Upscaler Model
2. Drag the `IMAGE` output of `VAE Decode` and select `Upscale Image (using Model)`.
3. Drag the `upscale_model` input of `Upscale Image (using Model)`, select `Load Upscale Model` and choose the model you want to use.
4. Drag the `IMAGE` output of `Upscale Image (using Model)` and select `Preview Image`.

Select the `Upscale Image (using Model)` node and press `Ctrl+M` to mute (bypass) upscaling. Press `Ctrl+M` again to unmute it.

## References

* https://www.youtube.com/watch?v=g74Cq9Ip2ik
* https://docs.comfy.org/
