#!/bin/bash

# ================================================
# Registo de mensagens do ecrã em ficheiro
#
# LOG_FICHEIRO="nome_do_ficheiro_de_logs.log"
#
# Para usar função:
# source lib/log.sh
# ================================================

# Ficheiro onde ficam os logs. Se o script principal não o defenir
# as mensagens ficam guardadas em "script.log"
LOG_FICHEIRO="${LOG_FICHEIRO:-script.log}"

# Cores das mensagens no ecrã, para ser mais fácil distinguir cada tipo
COR_OK="\e[32m"	# verde
COR_AVISO="\e[33m"	# amarelo
COR_ERRO="\e[31m"	# vermelho
COR_NORMAL="\e[0m"	# volta a cor normal do terminal

# Escreve uma linha no ficheiro de log, com data e hora
escrever_log() {
	echo "$(date) [$1] $2" 2> /dev/null >> "$LOG_FICHEIRO"
}

# Tipos de mensagens que vão ser guardadas no log e respetivas cores
log_info() {
	echo "[INFO] $1"
	escrever_log "INFO" "$1"
}

log_ok() {
	echo -e "${COR_OK}[ OK ]${COR_NORMAL} $1"
	escrever_log "OK" "$1"
}

log_aviso() {
	echo -e "${COR_AVISO}[ AVISO ]${COR_NORMAL} $1"
	escrever_log "AVISO" "$1"
}

log_erro() {
	echo -e "${COR_ERRO}[ ERRO ]${COR_NORMAL} $1" >&2
	escrever_log "ERRO" "$1"
}

# Executa um comando e se correr bem mostra OK se correr mal mostra ERRO
# O proprio comando e o seu output vai para os logs
executar() {
	local descricao="$1" 
	shift
	escrever_log "CMD" "$*"
	if "$@" >> "$LOG_FICHEIRO" 2>&1;then
		log_ok "$descricao"
		return 0
	else
		log_erro "$descricao (mais detalhes em $LOG_FICHEIRO)"
		return 1
	fi
}
