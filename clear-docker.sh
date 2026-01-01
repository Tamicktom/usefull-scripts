#!/bin/bash
# ============================================================
# 🧹 Docker Clean Script
# Limpa cache, imagens, containers, volumes e diretórios do Docker
# Compatível com: Linux (Manjaro, Ubuntu, Fedora, etc.)
# ============================================================

# Cores para saída
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # Sem cor

echo -e "${CYAN}==========================================="
echo -e "     🧹 DOCKER CLEAN - LIMPEZA GERAL"
echo -e "===========================================${NC}"

echo -e "\nEscolha o tipo de limpeza:"
echo -e "1) Limpeza leve (mantém imagens e volumes usados)"
echo -e "2) Limpeza completa (remove absolutamente tudo)"
read -p "Digite 1 ou 2 e pressione ENTER: " option

if [ "$option" == "1" ]; then
    echo -e "\n${YELLOW}Executando limpeza leve...${NC}"
    docker container prune -f
    docker image prune -a -f
    docker volume prune -f
    docker network prune -f
    docker builder prune -a -f
    echo -e "${GREEN}✔ Limpeza leve concluída.${NC}"

elif [ "$option" == "2" ]; then
    echo -e "\n${RED}⚠ ATENÇÃO: isso vai remover TODOS os dados do Docker!"
    echo -e "Imagens, containers, volumes e cache serão apagados.${NC}"
    read -p "Deseja continuar? (digite 'SIM' para confirmar): " confirm
    if [ "$confirm" == "SIM" ]; then
        echo -e "${YELLOW}Parando serviço Docker...${NC}"
        sudo systemctl stop docker docker.socket 2>/dev/null

        echo -e "${YELLOW}Limpando todos os recursos Docker...${NC}"
        docker system prune -a --volumes -f 2>/dev/null
        docker builder prune -a -f 2>/dev/null

        echo -e "${YELLOW}Removendo diretórios de dados...${NC}"
        sudo rm -rf ~/.docker
        sudo rm -rf /var/lib/docker
        sudo rm -rf /var/lib/docker-desktop

        echo -e "${YELLOW}Reiniciando Docker...${NC}"
        sudo systemctl start docker 2>/dev/null

        echo -e "${GREEN}✔ Limpeza completa concluída com sucesso.${NC}"
    else
        echo -e "${RED}❌ Operação cancelada.${NC}"
    fi
else
    echo -e "${RED}Opção inválida.${NC}"
fi

echo -e "\n${CYAN}Espaço em disco após limpeza:${NC}"
docker system df
echo -e "${CYAN}===========================================${NC}"
