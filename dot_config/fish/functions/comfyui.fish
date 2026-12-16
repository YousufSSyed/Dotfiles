#!/usr/bin/env fish
export TRITON_LIBCUDA_PATH=/run/opengl-driver/lib
cd ~/Assets/ComfyUI/
git pull origin master
uv pip install -r requirements.txt
set dir "/home/yousuf/Secondary/[0] Stable Diffusion/"
if not test -d $dir
    echo "Comfyui drive doesn't seem to be mounted."
    exit 1
end
mkdir -p "$dir/2026-12-31 Current/Outputs"
uv run python main.py --use-sage-attention --enable-manager --listen --output-directory "$dir/2026-12-31 Current/Outputs" $argv
