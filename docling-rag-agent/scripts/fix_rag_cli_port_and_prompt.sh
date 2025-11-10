#!/bin/bash
# ============================================================
# fix_rag_cli_port_and_prompt.sh
# Perbaiki koneksi port PostgreSQL di CLI dan tambahkan metadata prompt di RAG Agent.
# ============================================================

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PROJECT_DIR="$HOME/docling-rag-demo/ottomator-agents/docling-rag-agent"
CLI_FILE="$PROJECT_DIR/scripts/rag_cli.sh"
RAG_FILE="$PROJECT_DIR/rag_agent.py"

echo -e "${CYAN}🧩 Memulai patch koneksi dan prompt...${NC}"

# 1️⃣ Backup file penting
mkdir -p "$PROJECT_DIR/backups"
for FILE in "$CLI_FILE" "$RAG_FILE"; do
  if [ -f "$FILE" ]; then
    BASENAME=$(basename "$FILE")
    cp "$FILE" "$PROJECT_DIR/backups/$BASENAME.bak"
    echo -e "${YELLOW}💾 Backup dibuat untuk $BASENAME${NC}"
  else
    echo -e "${YELLOW}⚠️ File $FILE tidak ditemukan, dilewati.${NC}"
  fi
done

# 2️⃣ Patch koneksi di CLI agar pakai port dari .env
if [ -f "$CLI_FILE" ]; then
  echo -e "${CYAN}🔌 Memperbaiki koneksi database di CLI...${NC}"
  if ! grep -q "PSQL_CMD" "$CLI_FILE"; then
    sed -i '1a\
# =========================================================\
# Force psql dan pg_dump membaca konfigurasi dari .env\
# =========================================================\
export $(grep -v "^#" .env | xargs)\
PSQL_CMD="psql \"$DATABASE_URL\""\
PG_DUMP_CMD="pg_dump \"$DATABASE_URL\""' "$CLI_FILE"
  fi

  sed -i 's/\bpsql /eval \$PSQL_CMD /g' "$CLI_FILE"
  sed -i 's/\bpg_dump /eval \$PG_DUMP_CMD /g' "$CLI_FILE"
  echo -e "${GREEN}✅ CLI berhasil diperbarui.${NC}"
fi

# 3️⃣ Sisipkan metadata database ke prompt di rag_agent.py
if [ -f "$RAG_FILE" ]; then
  echo -e "${CYAN}🧠 Menyuntikkan metadata dokumentasi ke prompt sistem...${NC}"
  if ! grep -q "psycopg.connect" "$RAG_FILE"; then
    sed -i '1a\
import psycopg\
import os' "$RAG_FILE"

    sed -i '/SYSTEM_PROMPT =/i\
# ===== Auto-added metadata block =====\
db_url = os.getenv("DATABASE_URL")\
doc_count, chunk_count = 0, 0\
try:\
    with psycopg.connect(db_url) as conn:\
        with conn.cursor() as cur:\
            cur.execute("SELECT COUNT(*), (SELECT COUNT(*) FROM chunks) FROM documents;")\
            doc_count, chunk_count = cur.fetchone()\
except Exception as e:\
    print(f"[WARN] Tidak bisa membaca metadata DB: {e}")\
' "$RAG_FILE"

    sed -i 's/SYSTEM_PROMPT = f"""/SYSTEM_PROMPT = f"""\nSaat ini terdapat {doc_count} dokumen dan {chunk_count} potongan teks dalam basis pengetahuan.\n/' "$RAG_FILE"
  fi
  echo -e "${GREEN}✅ Prompt RAG Agent diperbarui.${NC}"
fi

echo -e "${GREEN}🎉 Semua patch berhasil diterapkan!${NC}"
echo -e "${CYAN}Sekarang jalankan:${NC}"
echo -e "   uv run python cli.py"
