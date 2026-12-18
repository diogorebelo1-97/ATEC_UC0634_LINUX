#!/bin/bash

# ============================================
#
# Verificar e configurar a rede com o nmcli
#
# Para usar:
# source lib/log.sh
# source lib/rede.sh
# ============================================

# Verificar se o nmcli esta instalado e a correr
nmcli_ok() {
	command -v nmcli &> /dev/null && systemctl is-active --quiet NetworkManager
}

# Lista todas as interfaces de rede menos a "lo", o estado de cada uma e o respetivo IP
listar_interfaces() {
	echo "Interfaces de rede disponiveis:"
	ip -br addr show | grep -v "^lo "
}

# Verifica qual a ligação que a interface usa
# Se nao tiver nenhuma, usa ou cria uma com o nome da interface
# O nome fica na variavél "$ligacao"
# Uso: obter_ligacao nome_da_interface
obter_ligacao() {
	ligacao=$(nmcli -g GENERAL.CONNECTION device show "$1")
	if [ -n "$ligacao" ];then
		log_info "A interface $1 usa a ligação '$ligacao'"
		return 0
	fi

	ligacao="$1"
	if nmcli -g NAME connection show | grep -qx "$ligacao";then
		log_info "A usar a ligação '$ligacao', que já existia"
		return 0
	fi

	executar "Criar a ligação '$ligacao'" nmcli connection add type ethernet ifname "$1" con-name "$ligacao"
}

# Aplica a configuração IPv4 a uma interface
# Uso: aplicar_config INTERFACE IP MASK GATEWAY DNS1 DNS2
aplicar_config() {
	local interface="$1"
	local ip="$2"
	local mask="$3"
	local gateway="$4"
	local dns1="$5"
	local dns2="$6"

	obter_ligacao "$interface" || return 1
	executar "Ativar a interface $interface" ip link set "$interface" up || return 1
	executar "Atribuir o endereço $ip/$mask" nmcli connection modify "$ligacao" ipv4.method manual ipv4.addresses "$ip/$mask" || return 1
	executar "Configurar o gateway $gateway" nmcli connection modify "$ligacao" ipv4.gateway "$gateway" || return 1
	executar "Configurar os DNS's $dns1 e $dns2" nmcli connection modify "$ligacao" ipv4.dns "$dns1 $dns2" || return 1
	executar "Aplicar a configuração a interface" nmcli connection up "$ligacao" || return 1
}

# Mostra a configuração atual da interface
# Uso: mostrar_config ens33
mostrar_config() {
    echo "Interface: $1"
    echo "Estado: $(nmcli -g GENERAL.STATE device show "$1")"
    echo "Ligação: $(nmcli -g GENERAL.CONNECTION device show "$1")"
    echo "Endereço: $(nmcli -g IP4.ADDRESS device show "$1")"
    echo "Gateway: $(nmcli -g IP4.GATEWAY device show "$1")"
    echo "DNS: $(nmcli -g IP4.DNS device show "$1")"
}
