#!/bin/bash

DHCP_CONF="/etc/dhcp/dhcpd.conf"
RESERVA="reservas.txt"
BACKUP_DIR="/var/backups/dhcp"

atualizar_reservas() {
  if [[ ! -f "$DHCP_CONF" ]]; then
      echo "Configuração nao encontrada"
      exit 1
  fi

  cp "$DHCP_CONF" "$BACKUP_DIR/dhcpd.conf.$(date +%F_%H-%M-%S)"

  sed -i '/^[[:space:]]*host[[:space:]].*{/,/}/d' "$DHCP_CONF"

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

atualizar_reservas
