#!/usr/bin/env bash
# Starts llama-server with Gemma 4 26B-A4B (Q4_K_M) for the "Local model" provider. It uses the
# gemma4:26b file of Ollama when there is one, so nothing is downloaded again. Else it downloads
# the model from Hugging Face once (about 17 GB).
# Thinking is off: short translations do not need it. One slot: the extension sends one request
# at a time to a local model.
# An old llama-server stops first, on any port: two copies of the model use up the memory and
# then give "Compute error." to each request.
# In Settings, pick "Local model", address http://localhost:8818/v1, model gemma4.
# Run: bun run llama
set -euo pipefail

if ! command -v llama-server >/dev/null; then
  cat >&2 <<'EOF'
llama-server is not installed. Install llama.cpp:
  macOS:    brew install llama.cpp
  Linux:    brew install llama.cpp   (or your package manager, or a release build)
  Windows:  winget install llama.cpp
Other options: https://github.com/ggml-org/llama.cpp#quick-start
Then open a new terminal so llama-server is on PATH.
EOF
  exit 1
fi

# The same quantization as Ollama: Q4_K_M with an importance matrix. No vision part.
model=(-hf bartowski/google_gemma-4-26B-A4B-it-GGUF:Q4_K_M --no-mmproj)

# Model folders of Ollama: user install, Linux service install.
for dir in ${OLLAMA_MODELS:+"$OLLAMA_MODELS"} "$HOME/.ollama/models" /usr/share/ollama/.ollama/models; do
  manifest="$dir/manifests/registry.ollama.ai/library/gemma4/26b"
  [ -f "$manifest" ] || continue
  # The model file name changes with each pull: read it from the manifest.
  digest=$(bun -e '
    const m = await Bun.file(process.argv[1]).json()
    console.log(m.layers.find((l) => l.mediaType === "application/vnd.ollama.image.model").digest)
  ' "$manifest")
  model=(-m "$dir/blobs/${digest/:/-}")
  break
done

if pkill -x llama-server; then
  echo "Stopped the llama-server that was running."
  while pgrep -x llama-server >/dev/null; do sleep 0.5; done
fi

# Port in use by a different program: llama-server only says "couldn't bind".
if pid=$(lsof -nP -t -iTCP:8818 -sTCP:LISTEN 2>/dev/null | head -n 1) && [ -n "$pid" ]; then
  echo "Port 8818 is already in use by process $pid:" >&2
  echo "  $(ps -o command= -p "$pid")" >&2
  echo "Stop it and run this script again: bun run llama" >&2
  exit 1
fi

exec llama-server "${model[@]}" --alias gemma4 --port 8818 -c 8192 -np 1 --reasoning off
