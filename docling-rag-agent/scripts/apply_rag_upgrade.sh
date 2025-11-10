#!/bin/bash
# apply_rag_upgrade.sh
# Script otomatis untuk meningkatkan performa dan gaya asisten RAG

echo "🚀 Menerapkan peningkatan RAG Assistant (AI Tutor Mode)..."

PROJECT_DIR="$HOME/docling-rag-demo/ottomator-agents/docling-rag-agent"
BACKUP_DIR="$PROJECT_DIR/backups"
RAG_AGENT="$PROJECT_DIR/rag_agent.py"
ENV_FILE="$PROJECT_DIR/.env"

mkdir -p "$BACKUP_DIR"

# 1️⃣ Backup file penting sebelum diubah
for FILE in "$RAG_AGENT" "$ENV_FILE"; do
  BASENAME=$(basename "$FILE")
  cp "$FILE" "$BACKUP_DIR/$BASENAME.bak"
  echo "💾 Backup dibuat untuk $BASENAME"
done

# 2️⃣ Ubah prompt dan parameter di rag_agent.py
echo "🧠 Menyuntikkan sistem prompt AI Tutor..."
sed -i '/SYSTEM_PROMPT =/c\SYSTEM_PROMPT = """You are an engaging AI tutor. Explain answers clearly with examples and detailed reasoning. Always include context and cite relevant document titles if possible."""' "$RAG_AGENT"

echo "🔥 Menyesuaikan parameter temperature..."
sed -i 's/temperature *= *[0-9]*\.[0-9]*/temperature = 0.5/' "$RAG_AGENT"

# 3️⃣ Ubah model embedding di .env
echo "🔍 Mengatur EMBEDDING_MODEL=text-embedding-3-large..."
if grep -q "^EMBEDDING_MODEL" "$ENV_FILE"; then
  sed -i 's/^EMBEDDING_MODEL=.*/EMBEDDING_MODEL=text-embedding-3-large/' "$ENV_FILE"
else
  echo "EMBEDDING_MODEL=text-embedding-3-large" >> "$ENV_FILE"
fi

echo "✅ Upgrade selesai! Sekarang jalankan ulang ingestion untuk melihat hasil."
echo "👉 Contoh: uv run python -m ingestion.ingest --documents documents/"
