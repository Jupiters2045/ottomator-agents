#!/usr/bin/env python3
"""
Upgrade database schema for incremental ingestion support.
Adds:
  - file_hash TEXT column to documents table
  - idx_documents_file_hash index
Safe to run multiple times.
"""

import os
import asyncio
import asyncpg
from pathlib import Path

# Load .env manually (since we don't want full dependency load)
def load_env():
    env_path = Path(__file__).parent.parent / ".env"
    if env_path.exists():
        with open(env_path) as f:
            for line in f:
                if line.strip() and not line.startswith("#"):
                    key, val = line.strip().split("=", 1)
                    os.environ[key] = val.strip('"').strip("'")

async def upgrade_schema():
    load_env()
    database_url = os.getenv("DATABASE_URL")
    if not database_url:
        raise ValueError("DATABASE_URL not found in .env")

    print("🔍 Connecting to database...")
    conn = await asyncpg.connect(database_url)

    try:
        # 1. Tambah kolom file_hash jika belum ada
        print("✅ Checking/adding 'file_hash' column...")
        await conn.execute("""
            ALTER TABLE documents 
            ADD COLUMN IF NOT EXISTS file_hash TEXT;
        """)

        # 2. Buat indeks jika belum ada
        print("✅ Creating index 'idx_documents_file_hash'...")
        await conn.execute("""
            CREATE INDEX IF NOT EXISTS idx_documents_file_hash 
            ON documents (file_hash);
        """)

        # 3. Verifikasi struktur tabel
        row = await conn.fetchrow("""
            SELECT column_name 
            FROM information_schema.columns 
            WHERE table_name = 'documents' AND column_name = 'file_hash'
        """)
        if row:
            print("✅ Schema upgrade completed successfully!")
        else:
            print("❌ Upgrade failed: file_hash column not found.")
            return False

    finally:
        await conn.close()

    return True

if __name__ == "__main__":
    success = asyncio.run(upgrade_schema())
    exit(0 if success else 1)