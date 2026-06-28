# RDX Gym AI Bot — Fine-tuned LLM on $0 Budget

> **A production-ready Telegram chatbot powered by a custom fine-tuned Llama 3.1 8B model, built entirely with free tools.**

![Budget](https://img.shields.io/badge/Budget-%240-brightgreen)
![Model](https://img.shields.io/badge/Model-Llama%203.1%208B%20QLoRA-blue)
![Stack](https://img.shields.io/badge/Stack-n8n%20%2B%20Ollama%20%2B%20Docker-orange)
![Language](https://img.shields.io/badge/Language-Ukrainian-yellow)

---

## What This Is

A Telegram bot for **RDX Gym** fitness club that answers client questions about pricing, schedules, and services — in Ukrainian. Unlike a generic chatbot, this bot was **fine-tuned on real gym data**, so it gives precise, brand-specific answers.

**Live examples (real responses from the bot):**

> 👤 User: "Це зал RDX, я правильно попав?"
>
> 🤖 Bot: "Сьогодні — вихідний. Розкладу працює завтра. Відвідини безкоштовно! 🙏"
> *(автоматично відправлено через n8n)*

> 👤 User: "Чим займається зал?"
>
> 🤖 Bot: "Так, ви точно в RDX Gym! Чітко підберемо абонемент та почнеш тренуватись! Чим саме ви цікавились?"
> *(автоматично відправлено через n8n)*

> 👤 User: *(повідомлення надійшло поки Ollama недоступна)*
>
> 🤖 Bot: "Вибачте, сталася помилка. Зверніться до адміністратора клубу 🙏"

> ⚠️ **Note:** These are first-generation examples from a model trained on only 26 Q&A pairs. Responses are not perfect — the model sometimes hallucinates or gives slightly off-topic answers. **This is expected and easily fixed** by:
> - Adding more Q&A pairs to `dataset/train.jsonl` (50–200 pairs recommended)
> - Refining the `SYSTEM` prompt in `Modelfile`
> - Re-running fine-tuning (takes ~30 min on free GPU)
> - Adjusting `temperature` in `Modelfile` (lower = more predictable answers)

---

## Architecture

```
Telegram User
     │
     ▼
Telegram Bot API
     │  webhook (HTTPS via ngrok)
     ▼
n8n Automation (Docker, port 5680)
  ├─ Telegram Trigger node
  ├─ Parse Message (JavaScript)
  ├─ HTTP Request → Ollama API
  └─ Send Reply → Telegram
     │
     ▼
Ollama (Docker, port 11435)
     │
     ▼
rdx-gym:latest  ←  rdx-llama-q4km.gguf (4.6 GB, Q4_K_M)
     │
     └── Fine-tuned Llama 3.1 8B (trained on RDX Gym dataset)
```

---

## Fine-tuning Pipeline

```
1. dataset/train.jsonl        26 Q&A pairs (real RDX Gym pricing)
        │
        ▼
2. finetune_rdx.ipynb         QLoRA 4-bit training on Lightning.ai (free GPU)
        │  ~30 min, T4 GPU
        ▼
3. rdx-gym-bot-merged/        15 GB merged model (.safetensors)
        │
        ▼
4. llama.cpp convert           F16 GGUF → Q4_K_M quantization
        │
        ▼
5. rdx-llama-q4km.gguf        4.6 GB — ready for Ollama
        │
        ▼
6. HuggingFace Hub            huggingface.co/1saw1saw1/rdx-gym-llama-gguf
        │
        ▼
7. ollama create rdx-gym      Local inference via Docker
```

---

## Two Deployment Paths

### Path A — Local Server (Free, $0)

*What this project uses. Best for: demos, portfolios, small businesses with a dedicated machine.*

| Component | Tool | Cost |
|-----------|------|------|
| Fine-tuning | Lightning.ai free tier (T4 GPU) | $0 |
| Model hosting | Ollama in Docker (local) | $0 |
| Automation | n8n (self-hosted Docker) | $0 |
| HTTPS tunnel | ngrok free tier | $0 |
| Model storage | Local disk (~5 GB) | $0 |
| **Total** | | **$0/month** |

**Tradeoffs:**
- Response time: **3–10 minutes** (CPU inference, 8B model)
- Requires: 16 GB RAM, Docker, always-on machine
- Ngrok URL changes on restart (free tier)

**How to speed up on local:**
- Use `llama3.2:1b` (1.3 GB) instead of 8B → **10–30 seconds**
- Add GPU to your machine → **5–15 seconds**
- Reduce `num_ctx` in Modelfile from 2048 to 512 → **2–3× faster**
- Quantize to Q2_K (~2 GB) → faster load, less RAM

---

### Path B — Cloud Paid

#### Tier 1 — Affordable ($20–50/month)
*Best for: freelancers, small businesses wanting reliable speed*

| Component | Tool | Cost |
|-----------|------|------|
| Fine-tuning (one-time) | Google Colab Pro or Kaggle (free) | $0–10 |
| Inference | [RunPod Serverless](https://runpod.io) (GPU on-demand) | ~$15–30/mo |
| Automation | n8n Cloud or self-hosted VPS | $0–20/mo |
| Tunnel | Custom domain + Cloudflare | $0–5/mo |
| **Total** | | **~$20–50/month** |

**Result:** Response time **3–8 seconds** (GPU inference)

#### Tier 2 — Professional ($100–200/month)
*Best for: active businesses, 100+ users/day*

| Component | Tool | Cost |
|-----------|------|------|
| Fine-tuning | Together.ai or Modal fine-tune | $30–50 (once) |
| Inference API | Together.ai / Groq (fine-tuned endpoint) | $50–100/mo |
| Automation | n8n Cloud (paid) | $20–50/mo |
| Infrastructure | VPS (Hetzner/DO) | $10–20/mo |
| **Total** | | **~$100–200/month** |

**Result:** Response time **< 2 seconds**

#### Tier 3 — Enterprise ($500+/month)
*Best for: high-load production, SLA requirements*

| Component | Tool | Cost |
|-----------|------|------|
| Fine-tuning | Azure ML / AWS SageMaker | $200–500 (once) |
| Dedicated inference | Azure OpenAI fine-tuned / AWS Bedrock | $300–800/mo |
| Orchestration | n8n Enterprise or custom microservices | $100–200/mo |
| **Total** | | **$500+/month** |

**Result:** Response time **< 0.5 seconds**, 99.9% uptime SLA

---

## Real-World Value vs. Market Cost

| What you'd pay the market | Price |
|---------------------------|-------|
| Custom chatbot development (agency) | **$3,000–15,000** one-time |
| Monthly GPT-4 API for a business bot | **$100–500/month** |
| Fine-tuning as a service (ML studio) | **$2,000–8,000** one-time |
| Monthly maintenance (developer) | **$500–2,000/month** |
| **This project (local)** | **$0** |
| **This project (cloud tier 1)** | **$20–50/month** |

> The same result — a branded, fine-tuned AI assistant that knows your business — can be delivered for **$0 upfront** using open-source tools and free compute.

---

## How to Adapt This Bot for Your Business

1. **Replace the dataset** — edit `dataset/train.jsonl` with your own Q&A pairs (minimum 20–50 pairs for good results)
2. **Re-run fine-tuning** — open `dataset/finetune_rdx.ipynb` on Lightning.ai or Google Colab
3. **Convert & push** — use `push_gguf.sh` to quantize and upload to HuggingFace
4. **Update Modelfile** — change the `SYSTEM` prompt to match your brand
5. **Deploy** — `docker compose up -d`, set Telegram webhook, done

---

## Quick Start (Local Path)

```bash
# 1. Clone and configure
git clone <repo>
cd n8n_rdx-gym-bot
cp .env.example .env
# Fill in TELEGRAM_BOT_TOKEN, WEBHOOK_URL

# 2. Download the fine-tuned model (~4.6 GB)
curl -L -C - "https://huggingface.co/1saw1saw1/rdx-gym-llama-gguf/resolve/main/rdx-llama-q4km.gguf" \
     -o D:/ollama_data/rdx-llama-q4km.gguf

# 3. Start containers
docker compose up -d

# 4. Create model in Ollama
docker cp Modelfile rdx_ollama:/root/.ollama/Modelfile
docker exec rdx_ollama ollama create rdx-gym -f /root/.ollama/Modelfile

# 5. Set Telegram webhook
curl "https://api.telegram.org/bot<TOKEN>/setWebhook?url=<NGROK_URL>/webhook/rdx-gym-bot-webhook"

# 6. Import workflow in n8n → localhost:5680
```

---

## Project Structure

```
n8n_rdx-gym-bot/
├── dataset/
│   ├── train.jsonl              # 26 Q&A pairs (RDX Gym pricing)
│   ├── finetune_rdx.ipynb       # Fine-tuning notebook (Lightning.ai/Colab)
│   └── convert_to_gguf.ipynb    # GGUF conversion notebook
├── workflow/
│   └── rdx_bot_workflow.json    # n8n workflow (import this)
├── Modelfile                    # Ollama model config
├── push_to_hf.py                # Script: push model to HuggingFace
├── push_gguf.sh                 # Script: convert & push GGUF to HF
├── docker-compose.yml           # n8n + Ollama services
├── .env.example                 # Environment variables template
└── README.md
```

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Base Model | Meta Llama 3.1 8B Instruct |
| Fine-tuning | QLoRA (4-bit) via Unsloth + TRL |
| Training Platform | Lightning.ai Studio (free GPU) |
| Model Format | GGUF Q4_K_M (4-bit quantization) |
| Local Inference | Ollama |
| Automation | n8n (self-hosted) |
| Containerization | Docker + Docker Compose |
| Bot Platform | Telegram Bot API |
| HTTPS Tunnel | ngrok |
| Model Registry | HuggingFace Hub |

---

## HuggingFace Model

The fine-tuned GGUF model is publicly available:
**[huggingface.co/1saw1saw1/rdx-gym-llama-gguf](https://huggingface.co/1saw1saw1/rdx-gym-llama-gguf)**

---

## Ukrainian / Українська

### Що це таке

Telegram-бот для фітнес-клубу RDX, який відповідає на питання клієнтів про ціни, послуги та розклад. Модель навчена на реальних даних клубу і відповідає українською мовою.

### Стек

- **Навчання:** QLoRA fine-tuning Llama 3.1 8B на Lightning.ai (безкоштовно)
- **Inference:** Ollama в Docker (локально)
- **Автоматизація:** n8n (self-hosted)
- **Бот:** Telegram Bot API + ngrok

### Бюджет

| Шлях | Вартість | Швидкість відповіді |
|------|----------|---------------------|
| Локальний (цей проект) | **$0** | 3–10 хв (CPU) |
| Хмара бюджетна | ~$20–50/міс | 3–8 сек (GPU) |
| Хмара професійна | ~$100–200/міс | < 2 сек |
| Підприємство | $500+/міс | < 0.5 сек |

### Ринкова вартість аналогічного рішення

- Розробка чат-бота в агентстві: **$3,000–15,000** разово
- GPT-4 API для бізнес-бота: **$100–500/міс**
- Fine-tuning як послуга: **$2,000–8,000** разово
- **Цей проект:** $0
