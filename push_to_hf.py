from huggingface_hub import HfApi
import os

TOKEN = os.environ.get("HF_TOKEN")
REPO_ID = "1saw1saw1/rdx-gym-llama"
FOLDER = "rdx-gym-bot-adapters"

api = HfApi(token=TOKEN)

print(f"Creating repo {REPO_ID}...")
api.create_repo(repo_id=REPO_ID, exist_ok=True, private=False)
print("Repo ready. Starting upload (~15GB, will take 10-20 min)...")

api.upload_folder(
    folder_path=FOLDER,
    repo_id=REPO_ID,
    token=TOKEN,
    commit_message="Add fine-tuned RDX Gym Bot model"
)

print("UPLOAD COMPLETE!")
print(f"Model URL: https://huggingface.co/{REPO_ID}")
print(f"Inference API: https://api-inference.huggingface.co/models/{REPO_ID}")
