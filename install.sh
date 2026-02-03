# base 环境复制一份，然后安装下面的增量依赖！！！


#!/bin/bash
set -euo pipefail

# NOTE: This script assumes PyTorch is already installed in the current env.
# It will install PyG packages that match the existing torch + CUDA version.

# Basic dependencies
pip install numpy pandas matplotlib networkx pyyaml tqdm ortools colorama
# Additional packages
pip install torchopt
pip install tensorboard
pip install gym==0.22.0
pip install --force-reinstall scipy

# Install PyG deps that match the existing torch build.
TORCH_INFO=$(python - <<'PY'
import sys
try:
    import torch
except Exception as e:
    print("ERR")
    sys.exit(1)
ver = torch.__version__.split("+")[0]
cuda = torch.version.cuda
suffix = "cpu" if cuda is None else "cu" + cuda.replace(".", "")
print(f"{ver}|{suffix}")
PY
)

if [[ "${TORCH_INFO}" == "ERR" ]]; then
    echo "PyTorch not found or broken. Please install torch first, then rerun install.sh."
    exit 1
fi

TORCH_VER="${TORCH_INFO%%|*}"
CUDA_SUFFIX="${TORCH_INFO##*|}"
PYG_URL="https://data.pyg.org/whl/torch-${TORCH_VER}+${CUDA_SUFFIX}.html"
echo "Detected torch ${TORCH_VER} (${CUDA_SUFFIX}). Installing PyG wheels from ${PYG_URL}"

pip install torch-geometric
pip install pyg_lib torch_scatter torch_sparse torch_cluster torch_spline_conv -f "${PYG_URL}"
