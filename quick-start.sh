#!/bin/bash
# Wazuh Notification System - Quick Start / Testing Script
# Para testing rápido y validación

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[TEST]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }

echo -e "${BLUE}"
echo "╔════════════════════════════════════════════════════════╗"
echo "║                                                        ║"
echo "║    WAZUH NOTIFICATION - QUICK START                    ║"
echo "║    Testing & Validation Script                         ║"
echo "║                                                        ║"
echo "╚════════════════════════════════════════════════════════╝"
echo -e "${NC}"
echo ""

# Quick install con configuración mínima para testing
echo "Este script configura Wazuh Notifications para testing rápido"
echo ""
echo "Configuración predeterminada:"
echo "  - ntfy: Habilitado (ntfy.sh público)"
echo "  - Email: Deshabilitado"
echo "  - Nivel: 7 (para generar alertas fácilmente)"
echo ""
read -p "¿Continuar? (s/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Ss]$ ]]; then
    exit 0
fi

# Verificar root
if [ "$EUID" -ne 0 ]; then
    echo "Error: Ejecutar como root"
    exit 1
fi

# Verificar Wazuh
if [ ! -d /var/ossec ]; then
    echo "Error: Wazuh no está instalado"
    exit 1
fi

log_info "Instalando dependencias..."
apt-get update -qq
apt-get install -y curl jq > /dev/null 2>&1

log_info "Configurando sistema de notificaciones..."

# Crear directorio de configuración
mkdir -p /etc/wazuh-notify

# Configuración rápida
TOPIC="wazuh-quicktest-$(date +%s)"
cat > /etc/wazuh-notify/config.conf << EOF
ALERT_LEVEL=7
NTFY_ENABLED=true
NTFY_SERVER=https://ntfy.sh
NTFY_TOPIC=$TOPIC
EMAIL_ENABLED=false
EOF

log_success "Configuración creada"

# Crear integrador ntfy
log_info "Creando integrador..."
cat > /var/ossec/integrations/custom-ntfy << 'EOF'
#!/bin/bash
CONFIG_FILE="/etc/wazuh-notify/config.conf"
source "$CONFIG_FILE"

ALERT_FILE="$1"
INPUT_JSON=$(cat "$ALERT_FILE")

ALERT_LEVEL=$(echo "$INPUT_JSON" | jq -r '.rule.level // "0"')
ALERT_ID=$(echo "$INPUT_JSON" | jq -r '.rule.id // "unknown"')
ALERT_DESC=$(echo "$INPUT_JSON" | jq -r '.rule.description // "Sin descripción"')
AGENT_NAME=$(echo "$INPUT_JSON" | jq -r '.agent.name // "unknown"')
TIMESTAMP=$(echo "$INPUT_JSON" | jq -r '.timestamp // "unknown"')
FULL_LOG=$(echo "$INPUT_JSON" | jq -r '.full_log // ""')

if [ "$ALERT_LEVEL" -ge 12 ]; then
    PRIORITY="urgent"; EMOJI="🔴"
elif [ "$ALERT_LEVEL" -ge 10 ]; then
    PRIORITY="high"; EMOJI="🟠"
elif [ "$ALERT_LEVEL" -ge 7 ]; then
    PRIORITY="default"; EMOJI="🟡"
else
    PRIORITY="low"; EMOJI="🔵"
fi

TITLE="$EMOJI [Nivel $ALERT_LEVEL] $ALERT_DESC"
MESSAGE="Agente: $AGENT_NAME
Regla: $ALERT_ID
Tiempo: $TIMESTAMP

${FULL_LOG:0:300}"

curl -s -m 5 \
    -H "Title: $TITLE" \
    -H "Priority: $PRIORITY" \
    -H "Tags: warning,wazuh,test" \
    -d "$MESSAGE" \
    "$NTFY_SERVER/$NTFY_TOPIC" > /dev/null 2>&1
EOF

chmod 750 /var/ossec/integrations/custom-ntfy
chown root:wazuh /var/ossec/integrations/custom-ntfy

log_success "Integrador creado"

# Configurar ossec.conf
log_info "Configurando Wazuh..."
cp /var/ossec/etc/ossec.conf /var/ossec/etc/ossec.conf.backup.quicktest
sed -i '/<integration>/,/<\/integration>/d' /var/ossec/etc/ossec.conf
sed -i 's|</ossec_config>|  <integration>\n    <name>custom-ntfy</name>\n    <hook_url>local</hook_url>\n    <level>7</level>\n    <alert_format>json</alert_format>\n  </integration>\n\n</ossec_config>|' /var/ossec/etc/ossec.conf

log_success "Wazuh configurado"

# Reiniciar
log_info "Reiniciando Wazuh Manager..."
systemctl restart wazuh-manager
sleep 5

log_success "Sistema configurado"

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                                                        ║${NC}"
echo -e "${GREEN}║   QUICK START COMPLETADO                               ║${NC}"
echo -e "${GREEN}║                                                        ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${YELLOW}Suscríbete a las notificaciones:${NC}"
echo "  URL: https://ntfy.sh/$TOPIC"
echo ""
echo "Desde tu móvil:"
echo "  1. Instala la app ntfy"
echo "  2. Añade topic: $TOPIC"
echo ""
echo "Desde tu navegador:"
echo "  Abre: https://ntfy.sh/$TOPIC"
echo ""

# Generar alertas de prueba
echo -e "${YELLOW}Generando alertas de prueba...${NC}"
echo ""

log_info "Alerta 1: Instalación de paquete (nivel 7)"
apt-get install -y figlet > /dev/null 2>&1
sleep 3

log_info "Alerta 2: Comando sudo (nivel 3)"
sudo echo "test" > /dev/null
sleep 3

log_info "Alerta 3: Intento SSH (nivel 5)"
logger -p auth.info "sshd: Failed password for testuser from 10.0.0.1"
sleep 3

echo ""
echo -e "${GREEN}✓ Alertas generadas${NC}"
echo ""
echo "Verifica tu topic en: https://ntfy.sh/$TOPIC"
echo ""
echo "Comandos útiles:"
echo "  - Generar más alertas: logger -p auth.info 'test alert'"
echo "  - Ver alertas Wazuh: sudo tail -f /var/ossec/logs/alerts/alerts.json"
echo "  - Ver estado: sudo systemctl status wazuh-manager"
echo ""
echo "Para instalación completa con email, ejecuta:"
echo "  sudo ./wazuh-notify-installer.sh"
echo ""
