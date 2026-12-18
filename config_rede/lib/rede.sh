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
