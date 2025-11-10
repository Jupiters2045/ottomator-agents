#!/bin/bash
# ============================================================
# refresh_metadata.sh
# Menampilkan jumlah dokumen dan total chunks di database RAG Agent
# ============================================================

# Gaya tampilan
CYAN='\033[0;36m'
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # no color

PROJECT_DIR="$HOME/docling-rag-demo/ottomator-agents/docling-rag-agent"
ENV_FILE="$PROJECT_DIR/.env"
LOG_FILE="$PROJECT_DIR/scripts/refresh_metadata.log"

echo -e "${CYAN}🔎 Mengecek metadata RAG Agent...${NC}"
echo "----------------------------------------------"
date "+[%Y-%m-%d %H:%M:%S] Memulai pengecekan metadata" >> "$LOG_FILE"

# Cek file .env
if [ ! -f "$ENV_FILE" ]; then
  echo -e "${RED}❌ File .env tidak ditemukan di $PROJECT_DIR${NC}"
  echo "[ERROR] File .env tidak ditemukan" >> "$LOG_FILE"
  exit 1
fi

# Load environment
export $(grep -v '^#' "$ENV_FILE" | xargs)

if [ -z "$DATABASE_URL" ]; then
  echo -e "${RED}❌ Variabel DATABASE_URL tidak ditemukan di .env${NC}"
  echo "[ERROR] DATABASE_URL kosong" >> "$LOG_FILE"
  exit 1
fi

# Tes koneksi
echo -e "${CYAN}🔌 Menguji koneksi ke database...${NC}"
psql "$DATABASE_URL" -c "\conninfo" >/dev/null 2>&1
if [ $? -ne 0 ]; then
  echo -e "${RED}❌ Tidak dapat terhubung ke database.${NC}"
  echo "[ERROR] Gagal konek ke database" >> "$LOG_FILE"
  exit 1
fi

# Jalankan query metadata
echo -e "${GREEN}✅ Terhubung ke database!${NC}"
echo -e "${CYAN}📊 Mengambil informasi dokumen...${NC}"

QUERY="SELECT COUNT(*) AS documents, (SELECT COUNT(*) FROM chunks) AS total_chunks FROM documents;"
RESULT=$(psql "$DATABASE_URL" -t -A -c "$QUERY" 2>>"$LOG_FILE")

if [ $? -ne 0 ]; then
  echo -e "${RED}❌ Gagal mengambil data dari tabel documents.${NC}"
  echo "[ERROR] Query gagal" >> "$LOG_FILE"
  exit 1
fi

# Pisahkan hasil query
DOCS=$(echo "$RESULT" | cut -d'|' -f1)
CHUNKS=$(echo "$RESULT" | cut -d'|' -f2)

echo -e "${GREEN}📚 Jumlah Dokumen  :${NC} $DOCS"
echo -e "${GREEN}🧩 Total Potongan  :${NC} $CHUNKS"
echo "----------------------------------------------"
date "+[%Y-%m-%d %H:%M:%S] OK - Dokumen: $DOCS, Chunks: $CHUNKS" >> "$LOG_FILE"
