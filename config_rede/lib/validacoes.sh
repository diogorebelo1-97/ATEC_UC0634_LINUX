#!/bin/bash

# =============================================================================
# Validação de valores 
#
# As funções de validação respondem 0 se forem validas ou 1 se forem invalidas
#
# Para usar função:
# source lib/log.sh
# source lib/verificacoes.sh
# =============================================================================

# Verifica se o script esta a correr como root
e_root() {
	[ "$EUID" -eq 0 ]
}

# Verifica se a interface existe, se for "lo" não conta porque e uma interface interna
interface_valida() {
	[ "$1" != "lo" ] && ip link show "$1" &> /dev/null
}

# Verifica se o ip contem 4 numeros de 0 a 255 separados por pontos
ip_valido() {
	local numero
	# primeiro verifica o formato do ip
	if [[ ! $1 =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]];then
		return 1
	fi

	# depois verifica se os numeros do ip nao passam de 255
	for numero in $(echo "$1" | tr '.' ' ');do
		if [ "$numero" -gt 255 ];then
			return 1
		fi
	done
	return 0
}

# Verifica se a mascara é valida, tem de ser um numero de 1 a 32
mascara_valida() {
	[[ $1 =~ ^[0-9]{1,2}$ ]] && [ "$1" -ge 1 ] && [ "$1" -le 32 ]
}

# Pede um valor e verifica com as funçoes de verificação se esse valor esta correto
# Se não estiver emite uma mensagem de erro e repete a pergunta
# Uso: pedir_valor "Pergunta" função_de_validacao
# A resposta válida fica guardada na variável "$resposta"
pedir_valor() {
	local pergunta="$1"
	local validacao="$2"
	while true;do
		read -r -p "$pergunta: " resposta || return 1
		if "$validacao" "$resposta"; then
			escrever_log "INFO" "$pergunta: $resposta"
			return 0
		fi
		log_erro "Valor inválido: '$resposta'. Tente novamente!"
	done
}
