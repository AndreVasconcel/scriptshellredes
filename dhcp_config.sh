#!/bin/bash

DHCP_CONF="/etc/dhcp/dhcpd.conf"
RESERVA="reservas.txt"
BACKUP_DIR="/var/backups/dhcp"
RANGE_INICIO="192.168.0.100"
RANGE_FIM="192.168.0.149"
DHCP_SERVICE="isc-dhcp-server"

mkdir -p "$BACKUP_DIR"

fazer_backup () {
    [ -f "$DHCP_CONF" ] && cp "$DHCP_CONF" "$BACKUP_DIR/dhcpd.conf.$(date +%F_%H-%M-%S)"
}

criar_config () {
    fazer_backup

    [ -f "$DHCP_CONF" ] && rm "$DHCP_CONF"
    touch "$DHCP_CONF"

    echo "ddns-update-style none;" >> "$DHCP_CONF"
    echo "default-lease-time 600;" >> "$DHCP_CONF"
    echo "max-lease-time 7200;" >> "$DHCP_CONF"
    echo "authoritative;" >> "$DHCP_CONF"
    echo "subnet 192.168.0.0 netmask 255.255.255.0 {" >> "$DHCP_CONF"
    echo "range $RANGE_INICIO $RANGE_FIM;" >> "$DHCP_CONF"
    echo "option routers 192.168.0.1;" >> "$DHCP_CONF"
    echo "option domain-name-servers 8.8.8.8,8.8.4.4;" >> "$DHCP_CONF"
    echo "option broadcast-address 192.168.0.255;" >> "$DHCP_CONF"
    echo "}" >> "$DHCP_CONF"

    while IFS="" read -r r_host || [ -n "$r_host" ]
    do
        name=$(echo $r_host | cut -f1 -d"," -)
        mac=$(echo $r_host | cut -f2 -d"," -)
        ip=$(echo $r_host | cut -f3 -d"," -)

        echo "host $name {" >> "$DHCP_CONF"
        echo "hardware ethernet $mac;" >> "$DHCP_CONF"
        echo "fixed-address $ip;" >> "$DHCP_CONF"
        echo "}" >> "$DHCP_CONF"
    done < "$RESERVA"
}

start () {
    echo "Iniciando DHCP"
    criar_config
    systemctl start $DHCP_SERVICE
}

stop () {
    echo "Parando DHCP..."
    systemctl stop $DHCP_SERVICE
}

restart () {
    echo "Reiniciando DHCP..."
    stop
    start
}

listar_reservas () {
    echo "---------- RESERVAS EXISTENTES -----------"
    awk '/^host[ \t]/ {host=$2} /hardware ethernet/ {mac=$3} /fixed-address/ {ip=$2; gsub(";", "", ip); print host, mac, ip}' "$DHCP_CONF"
    echo "------------------------------------------"
}

adicionar_reserva () {
    echo "Digite o nome da máquina:"
    read NAME
    echo "Digite o MAC:"
    read MAC
    echo "Digite o IP:"
    read IP

    echo "$NAME,$MAC,$IP" >> "$RESERVA"
    restart

    echo "Máquina adicionada"
}

atualizar_faixa () {
    echo "Início:"
    read RANGE_INICIO
    echo "Fim:"
    read RANGE_FIM
    restart

    echo "Faixa atualizada"
}

menu () {
    while true; do
        clear
        echo "======= CONFIGURAR DHCP ======="
        echo "1) Atualizar faixa de IP"
        echo "2) Adicionar máquina com IP reservado"
        echo "3) Listar reservas existentes"
        echo "4) start"
        echo "5) stop"
        echo "6) restart"
        echo "7) Sair"
        echo "==============================="
        read -p "Escolha uma opção: " OP

        case $OP in
            1) atualizar_faixa; read -p "Pressione Enter" ;;
            2) adicionar_reserva; read -p "Pressione Enter" ;;
            3) listar_reservas; read -p "Pressione Enter" ;;
            4) start; read -p "Pressione Enter" ;;
            5) stop; read -p "Pressione Enter" ;;
            6) restart; read -p "Pressione Enter" ;;
            7) exit 0 ;;
            *) echo "Opção inválida!"; sleep 1 ;;
        esac
    done
}

menu
