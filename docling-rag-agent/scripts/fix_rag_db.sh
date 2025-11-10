#!/bin/bash
# fix_rag_db.sh
# Menyalakan ulang database & sinkronisasi env untuk CLI RAG

echo "🧠 Memperbaiki koneksi database RAG Agent..."

PROJECT_DIR="$HOME/docling-rag-demo/ottomator-agents/docling-rag-agent"

cd "$PROJECT_DIR"

# Jalankan Docker jika mati
if ! docker ps | grep -q "postgres-pgvector"; then
  echo "🐳 Menyalakan Docker container..."
  cd ~/docling-rag-demo
  docker-compose up -d
fi

# Load environment
export $(grep -v '^#' .env | xargs)

# Tes koneksi
echo "🔌 Menguji koneksi ke database di $DATABASE_URL..."
psql "$DATABASE_URL" -c "\conninfo" >/dev/null 2>&1

if [ $? -eq 0 ]; then
  echo "✅ Database terhubung dengan baik!"
else
  echo "❌ Gagal konek ke database. Periksa Docker atau file .env"
fi
