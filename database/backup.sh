#!/bin/bash
# ============================================================
# PETVIDA — backup.sh
# Tarefa 6: Script de backup com data no nome do arquivo
# ============================================================

DB_HOST="localhost"
DB_USER="root"
DB_NAME="petvida"
DATA=$(date +"%Y%m%d_%H%M%S")
ARQUIVO="backups/petvida_${DATA}.sql"

mkdir -p backups

echo "Iniciando backup do banco '$DB_NAME'..."

mysqldump -h "$DB_HOST" -u "$DB_USER" -p "$DB_NAME" \
    --single-transaction \
    --routines \
    --triggers \
    --add-drop-table \
    > "$ARQUIVO"

if [ $? -eq 0 ]; then
    echo "Backup salvo em: $ARQUIVO"
else
    echo "ERRO: Falha ao gerar backup."
    exit 1
fi
