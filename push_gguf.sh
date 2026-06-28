#!/bin/bash
set -e
cd /teamspace/studios/this_studio

PYTHON=/home/zeus/miniconda3/envs/cloudspace/bin/python3

echo "=== Pushing GGUF to Hugging Face ==="
$PYTHON - <<'PYEOF'
from huggingface_hub import HfApi, login
import os

token = os.environ.get("HF_TOKEN", "")
if not token:
    raise ValueError("HF_TOKEN not set!")

login(token=token)
api = HfApi()

repo_id = "1saw1saw1/rdx-gym-llama-gguf"

# Create repo if not exists
try:
    api.create_repo(repo_id=repo_id, repo_type="model", exist_ok=True)
    print(f"Repo ready: {repo_id}")
except Exception as e:
    print(f"Repo create: {e}")

# Upload GGUF file
print("Uploading rdx-llama-q4km.gguf (~4.6GB)...")
api.upload_file(
    path_or_fileobj="rdx-llama-q4km.gguf",
    path_in_repo="rdx-llama-q4km.gguf",
    repo_id=repo_id,
    repo_type="model",
    commit_message="Add Q4_K_M GGUF - fine-tuned Llama 3.1 8B for RDX Gym"
)
print("GGUF uploaded!")

# Upload tokenizer files for Ollama compatibility
import shutil
for f in ["tokenizer.json", "tokenizer_config.json", "config.json"]:
    src = f"rdx-gym-bot-merged/{f}"
    if os.path.exists(src):
        api.upload_file(
            path_or_fileobj=src,
            path_in_repo=f,
            repo_id=repo_id,
            repo_type="model",
            commit_message=f"Add {f}"
        )
        print(f"Uploaded {f}")

# Create a Modelfile for Ollama
modelfile = """FROM rdx-llama-q4km.gguf
PARAMETER temperature 0.7
PARAMETER top_p 0.9
PARAMETER stop "<|eot_id|>"
PARAMETER stop "<|end_of_text|>"
SYSTEM "Ти — AI-асистент фітнес-клубу RDX Gym. Відповідай українською мовою на питання про клуб, тренування, розклад та абонементи."
"""
with open("Modelfile", "w") as f:
    f.write(modelfile)

api.upload_file(
    path_or_fileobj="Modelfile",
    path_in_repo="Modelfile",
    repo_id=repo_id,
    repo_type="model",
    commit_message="Add Ollama Modelfile"
)
print("Modelfile uploaded!")
print(f"\nDone! https://huggingface.co/{repo_id}")
PYEOF
