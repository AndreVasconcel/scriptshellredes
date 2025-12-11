#!/bin/bash

if [[ $EUID -ne 0 ]]; then
   echo "Este script deve ser executado como root!"
   exit 1
fi

BACKUP="/etc/apt/sources.list.backup.$(date +%F-%H-%M)"
cp /etc/apt/sources.list "$BACKUP"

echo "Backup criado: $BACKUP"

cat <<EOF >/etc/apt/sources.list
deb https://deb.debian.org/debian/ trixie main contrib non-free non-free-firmware
deb https://security.debian.org/debian-security trixie-security main contrib non-free non-free-firmware
deb https://deb.debian.org/debian trixie-updates main contrib non-free non-free-firmware
EOF

echo "/etc/apt/sources.list atualizado com sucesso!"
echo "Atualizando lista de pacotes..."

apt update -y

echo "Processo concluído!"
