#!/bin/bash
# ============================================================
# fix_agent_brain.sh
# Otomatis memperbaiki dan meningkatkan kecerdasan RAG Agent:
# 1. Menambahkan translator otomatis (ID -> EN)
# 2. Menyesuaikan top_k = 5 untuk hasil retrieval lebih relevan
# 3. Menjalankan ulang ingestion dengan embedding terbaru
# ============================================================

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PROJECT_DIR="$HOME/docling-rag-demo/ottomator-agents/docling-rag-agent"
CLI_FILE="$PROJECT_DIR/cli.py"
RAG_FILE="$PROJECT_DIR/rag_agent.py"

echo -e "${CYAN}🧠 Memulai perbaikan dan peningkatan kecerdasan RAG Agent...${NC}"

# 1️⃣ Backup file penting
mkdir -p "$PROJECT_DIR/backups"
for FILE in "$CLI_FILE" "$RAG_FILE"; do
  BASENAME=$(basename "$FILE")
  cp "$FILE" "$PROJECT_DIR/backups/$BASENAME.bak"
  echo -e "${YELLOW}💾 Backup dibuat untuk $BASENAME${NC}"
done

# 2️⃣ Tambahkan translator otomatis di CLI
if ! grep -q "deep_translator" "$CLI_FILE"; then
  echo -e "${CYAN}🌍 Menambahkan translator otomatis (ID -> EN)...${NC}"
  sed -i '/^import /a from deep_translator import GoogleTranslator' "$CLI_FILE"
  sed -i 's/user_input = input("You: ")/user_input = input("You: ")\n    user_input = GoogleTranslator(source="auto", target="en").translate(user_input)/' "$CLI_FILE"
else
  echo -e "${GREEN}✅ Translator sudah ada, dilewati.${NC}"
fi

# 3️⃣ Pastikan top_k = 5 di rag_agent.py
if grep -q "top_k" "$RAG_FILE"; then
  echo -e "${CYAN}📈 Menyesuaikan top_k = 5 untuk retrieval yang lebih luas...${NC}"
  sed -i 's/top_k *= *[0-9]\+/top_k = 5/' "$RAG_FILE"
else
  echo -e "${YELLOW}⚠️ Tidak menemukan variabel top_k, menambahkannya di akhir file...${NC}"
  echo -e "\n# Auto-added by fix_agent_brain.sh\ntop_k = 5" >> "$RAG_FILE"
fi

# 4️⃣ Install translator package
echo -e "${CYAN}📦 Memeriksa dependensi deep-translator...${NC}"
uv pip install deep-translator >/dev/null 2>&1 && \
echo -e "${GREEN}✅ Paket deep-translator terinstal.${NC}"

# 5️⃣ Jalankan ulang ingestion agar embedding sesuai model baru
echo -e "${CYAN}⚙️ Menjalankan ulang ingestion (force)...${NC}"
cd "$PROJECT_DIR"
uv run python -m ingestion.ingest --documents documents/ --force

if [ $? -eq 0 ]; then
  echo -e "${GREEN}🎉 Ingestion selesai tanpa error.${NC}"
else
  echo -e "${YELLOW}⚠️ Ingestion gagal, periksa log di atas.${NC}"
fi

echo -e "${GREEN}✅ Otak RAG Agent berhasil diperbaiki!${NC}"
echo -e "${CYAN}Sekarang jalankan:${NC}"
echo -e "   uv run python cli.py"
