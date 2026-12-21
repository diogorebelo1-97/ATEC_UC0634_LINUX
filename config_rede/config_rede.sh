#!/bin/bash

# ============================================================================================
# Configuração automática de uma interface
#
# Uso: sudo ./config_rede.sh
#
# Este script so utiliza as funçoes criadas na pasta lib/, que podem ser reutilizadas
# noutros projetos.
# =============================================================================================

# Defenição das variaveis
PASTA="$(dirname "$(realpath "$0")")"
LOG_FICHEIRO="$PASTA/config_rede.log"
IP_EXTERNO="8.8.8.8"
NOME_DNS="www.google.com"

# Carregar as libs
source "$PASTA/lib/log.sh" || exit 1
source "$PASTA/lib/validacoes.sh" || exit 1
source "$PASTA/lib/rede.sh" || exit 1
source "$PASTA/lib/testes_rede.sh" || exit 1

# Inicializar o log para saber quem configurou a rede
log_info "======= Configuração de rede ======="
log_info "Executado por ${SUDO_USER:-$(whoami)} na máquina $(hostname)"

# Verificar se o user está em modo root
if ! e_root;then
	log_erro "Tens de executar o script em modo root: sudo $0"
	exit 1
fi
log_ok "A executar o script em modo root"

# Verificar se o nmcli esta instalado e ativo
if ! nmcli_ok;then
	log_erro "O nmcli não está instalado ou nao está ativo!"
	exit 1
fi
log_ok "O serviço nmcli está ativo"

# Escolher a interface para a configuração
echo
listar_interfaces
echo
pedir_valor "Interface a configurar" interface_valida || exit 1
INTERFACE="$resposta"

# Pedir as configrações
pedir_valor "Endereço IP (ex: 192.168.10.50)" ip_valido || exit 1
IP="$resposta"
pedir_valor "Máscara (ex: 24)" mascara_valida || exit 1
MASK="$resposta"
pedir_valor "Gateway (ex: 192.168.10.1)" ip_valido || exit 1
GATEWAY="$resposta"
pedir_valor "DNS primário (ex: 1.1.1.1)" ip_valido || exit 1
DNS1="$resposta"
pedir_valor "DNS secundário (ex: 8.8.8.8)" ip_valido || exit 1
DNS2="$resposta"

# Mostrar a configração que vai ser aplicada e pedir confimação para aplicar
echo
echo "Vai ser aplicada a seguinte configuração:"
echo "Interface: $INTERFACE"
echo "Endereço: $IP/$MASK"
echo "Gateway: $GATEWAY"
echo "DNS: $DNS1 e $DNS2"
read -r -p "Continuar com a configuração? (s/n): " confirmar
if [ "$confirmar" != "s" ];then
	log_aviso "Configração cancelada pelo user. Não houve qualquer alteração!"
	exit 0
fi
log_info "Configuração pedida: Interface: $INTERFACE | IP/MASK: $IP/$MASK | Gateway: $GATEWAY | DNS: $DNS1 e $DNS2" 

# Aplicar a configuração
echo
log_info "A aplicar a configuração..."
if ! aplicar_config "$INTERFACE" "$IP" "$MASK" "$GATEWAY" "$DNS1" "$DNS2";then
	log_erro "A configuração falhou a meio. Veja mais detalhes em $LOG_FICHEIRO"
	exit 1
fi

# Dar tempo a interface para ficar pronta
sleep 3

# Testar a conectividade
echo
log_info "A testar a conectividade..."
FALHAS=0
testar_interface_ativa "$INTERFACE" || FALHAS=$((FALHAS+1))
testar_endereco "$INTERFACE" "$IP" "$MASK" || FALHAS=$((FALHAS+1))
testar_ping "Gateway" "$GATEWAY" || FALHAS=$((FALHAS+1))
testar_ping "IP externo" "$IP_EXTERNO" || FALHAS=$((FALHAS+1))
testar_dns "$NOME_DNS" || FALHAS=$((FALHAS+1))

# Resumo dos testes
echo
echo "======= Resumo ======="
mostrar_config "$INTERFACE"
echo "Testes: $((5-FALHAS)) de 5 passaram"
if [ "$FALHAS" -eq 0 ];then
	log_ok "Configuração aplicada com sucesso!"
	exit 0
fi
log_aviso "Configuração aplicada mas $FALHAS testes falharam"
exit 2
