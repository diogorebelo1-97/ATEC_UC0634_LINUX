#!/bin/bash

# ==================================================
# Testes de conectividade
#
# Para usar:
# source lib/log.sh
# source lib/testes_rede.sh
# ==================================================

# Testa se a interface está ativa
# Uso: testar_interface_ativa interface
testar_interface_ativa() {
	local estado
	estado=$(nmcli -g GENERAL.STATE device show "$1")
	if [[ $estado == *"(connected)"* ]];then
		log_ok "A interface $1 está ativa"
		return 0
	fi
	log_erro "A interface $1 não está ativa (estado: $estado)"
	return 1
}

# Testa se a interface tem o IP pedido
# Uso: testar_endereco interface ip mascara   (ex: testar_endereco ens33 192.168.171.50 24)
testar_endereco() {
	if ip -4 addr show dev "$1" | grep -q "inet $2/$3 ";then
		log_ok "A interface $1 tem o endereço $2/$3"
		return 0
	fi
	log_erro "A interface $1 não tem o endereço $2/$3"
	return 1
} 
