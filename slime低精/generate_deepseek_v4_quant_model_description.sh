#!/usr/bin/env bash
set -euo pipefail

V4_SOURCE="$(realpath -e -- "${V4_SOURCE:-/mnt/weight/DeepSeek-V4-Flash-BF16}")"
V4_OUTPUT="$(realpath -m -- "${V4_OUTPUT:-/mnt/share/z00804445/tasks/slime_w8a8/DeepSeek-V4-Flash-BF16-MXFP8}")"

if [[ "$V4_OUTPUT/" == "$V4_SOURCE/"* ]]; then
  printf 'Choose an output directory outside the source weight directory.\n' >&2
  exit 1
fi

if [[ -d "$V4_OUTPUT" && -n "$(find "$V4_OUTPUT" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
  printf 'Output directory already contains files: %s\n' "$V4_OUTPUT" >&2
  exit 1
fi

python3 smart_create_quant_weight_dir.py \
  "$V4_SOURCE" "$V4_OUTPUT" \
  --quant_config W8A8_MXFP8 \
  --quant_method ascend \
  --quant_pattern '^layers\.[0-9]+\.ffn\.experts\.[0-9]+\.w[123]\.weight$' \
  --quant_pattern '^layers\.[0-9]+\.ffn\.shared_experts\.w[123]\.weight$' \
  --quant_pattern '^layers\.[0-9]+\.attn\.(wq_a|wq_b|wkv|wo_b)\.weight$' \
  --quant_pattern '^layers\.[0-9]+\.attn\.indexer\.wq_b\.weight$' \
  --quiet

printf '%s\n' "$V4_OUTPUT/quant_model_description.json"
