#!/bin/bash
# reset_to_default.sh
# Mengembalikan konfigurasi RAG Agent ke versi default yang stabil

echo "🧱 Mengembalikan konfigurasi ke mode default..."

PROJECT_DIR="$HOME/docling-rag-demo/ottomator-agents/docling-rag-agent"
BACKUP_DIR="$PROJECT_DIR/backups"

# Pastikan backup folder ada
mkdir -p "$BACKUP_DIR"

# File utama yang sering diubah
FILES=("rag_agent.py" "ingestion/ingest.py" ".env")

for FILE in "${FILES[@]}"; do
  if [ -f "$BACKUP_DIR/$FILE.bak" ]; then
    echo "↩️ Mengembalikan $FILE..."
    cp "$BACKUP_DIR/$FILE.bak" "$PROJECT_DIR/$FILE"
  else
    echo "⚠️ Backup untuk $FILE belum ada."
  fi
done

echo "✅ Semua file dikembalikan ke mode default."
