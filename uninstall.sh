#!/bin/bash
# Wazuh Notification System - Uninstaller
# Versión: 1.0

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${YELLOW}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

if [ "$EUID" -ne 0 ]; then
    log_error "Este script debe ejecutarse como root"
    exit 1
fi

echo -e "${RED}"
echo "╔════════════════════════════════════════════════════════╗"
echo "║                                                        ║"
echo "║    WAZUH NOTIFICATION SYSTEM - DESINSTALADOR           ║"
echo "║                                                        ║"
echo "╚════════════════════════════════════════════════════════╝"
echo -e "${NC}"
echo ""

read -p "¿Estás seguro de desinstalar el sistema de notificaciones? (s/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Ss]$ ]]; then
    echo "Desinstalación cancelada"
    exit 0
fi

log_info "Iniciando desinstalación..."

# Backup de ossec.conf si no existe
if [ ! -f /var/ossec/etc/ossec.conf.before-notify ]; then
    log_info "Creando backup de ossec.conf..."
    cp /var/ossec/etc/ossec.conf /var/ossec/etc/ossec.conf.before-notify
fi

# Eliminar integradores
log_info "Eliminando integradores..."
rm -f /var/ossec/integrations/custom-ntfy
rm -f /var/ossec/integrations/custom-email
log_success "Integradores eliminados"

# Eliminar configuración ntfy/email de ossec.conf
log_info "Limpiando ossec.conf..."
sed -i '/<integration>/,/<\/integration>/d' /var/ossec/etc/ossec.conf
log_success "ossec.conf limpiado"

# Eliminar configuración del sistema
log_info "Eliminando configuración..."
rm -rf /etc/wazuh-notify
log_success "Configuración eliminada"

# Eliminar configuración msmtp
if [ -f /etc/msmtprc ]; then
    log_info "Eliminando configuración msmtp..."
    rm -f /etc/msmtprc
    rm -f /var/log/msmtp.log
    log_success "msmtp eliminado"
fi

# Eliminar comando de gestión
log_info "Eliminando comando wazuh-notify..."
rm -f /usr/local/bin/wazuh-notify
log_success "Comando eliminado"

# Reiniciar Wazuh
log_info "Reiniciando Wazuh Manager..."
systemctl restart wazuh-manager
sleep 5

if systemctl is-active --quiet wazuh-manager; then
    log_success "Wazuh Manager reiniciado"
else
    log_error "Error al reiniciar Wazuh Manager"
fi

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                                                        ║${NC}"
echo -e "${GREEN}║   DESINSTALACIÓN COMPLETADA                            ║${NC}"
echo -e "${GREEN}║                                                        ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════╝${NC}"
echo ""
log_info "Backup guardado en: /var/ossec/etc/ossec.conf.before-notify"
echo ""
