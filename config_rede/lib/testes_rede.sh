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

# Faz 3 pings a um endereço
# Uso: testar_ping descrição endereço   (ex: testar_ping "gateway" 192.168.171.2)
testar_ping() {
	if ping -c 3 -W 2 "$2" >> "$LOG_FICHEIRO" 2>&1;then
		log_ok "Ping ao $1 com o ip $2 respondeu!"
		return 0
	fi
	log_erro "Ping ao $1 com o ip $2 não respondeu!"
	return 1
}

# Testa se o DNS consegue traduzir de nome para IP
# Uso: testar_dns nome  (ex: testar_dns www.google.com)
testar_dns() {
	local traducao
	traducao=$(getent ahostsv4 "$1" | head -n 1 | awk '{print $1}')
	if [ -n "$traducao" ];then
		log_ok "O DNS resolveu o nome $1 para o ip $traducao"
		return 0
	fi
	log_erro "O DNS não conseguiu resolver o nome $1"
	return 1
}
