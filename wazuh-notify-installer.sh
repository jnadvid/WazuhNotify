#!/bin/bash
# Wazuh Notification System - Instalador y Configurador
# Versión: 1.0
# Autor: Israel (Adaptado para producción)
# Descripción: Sistema completo de notificaciones para Wazuh vía ntfy y Email

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Directorios
WAZUH_DIR="/var/ossec"
INTEGRATIONS_DIR="$WAZUH_DIR/integrations"
CONFIG_DIR="/etc/wazuh-notify"
CONFIG_FILE="$CONFIG_DIR/config.conf"

# Funciones auxiliares
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

check_root() {
    if [ "$EUID" -ne 0 ]; then
        log_error "Este script debe ejecutarse como root"
        exit 1
    fi
}

check_wazuh() {
    if [ ! -d "$WAZUH_DIR" ]; then
        log_error "Wazuh no está instalado en $WAZUH_DIR"
        exit 1
    fi
    log_success "Wazuh detectado correctamente"
}

install_dependencies() {
    log_info "Instalando dependencias necesarias..."
    apt-get update -qq
    apt-get install -y curl jq msmtp msmtp-mta mailutils > /dev/null 2>&1
    log_success "Dependencias instaladas"
}

create_config_directory() {
    log_info "Creando directorio de configuración..."
    mkdir -p "$CONFIG_DIR"
    chmod 750 "$CONFIG_DIR"
    log_success "Directorio creado: $CONFIG_DIR"
}

load_config() {
    if [ -f "$CONFIG_FILE" ]; then
        source "$CONFIG_FILE"
        return 0
    fi
    return 1
}

save_config() {
    cat > "$CONFIG_FILE" << EOF
# Wazuh Notification System - Configuración
# Generado: $(date)

# Configuración General
ALERT_LEVEL=$ALERT_LEVEL

# Configuración ntfy
NTFY_ENABLED=$NTFY_ENABLED
NTFY_SERVER=$NTFY_SERVER
NTFY_TOPIC=$NTFY_TOPIC

# Configuración Email
EMAIL_ENABLED=$EMAIL_ENABLED
EMAIL_SMTP_HOST=$EMAIL_SMTP_HOST
EMAIL_SMTP_PORT=$EMAIL_SMTP_PORT
EMAIL_SMTP_USER=$EMAIL_SMTP_USER
EMAIL_SMTP_PASSWORD=$EMAIL_SMTP_PASSWORD
EMAIL_FROM=$EMAIL_FROM
EMAIL_TO=$EMAIL_TO
EMAIL_USE_TLS=$EMAIL_USE_TLS
EMAIL_USE_STARTTLS=$EMAIL_USE_STARTTLS
EOF
    chmod 600 "$CONFIG_FILE"
    log_success "Configuración guardada"
}

configure_ntfy() {
    echo ""
    echo -e "${BLUE}=== CONFIGURACIÓN NTFY ===${NC}"
    echo ""
    
    read -p "¿Habilitar notificaciones ntfy? (s/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Ss]$ ]]; then
        NTFY_ENABLED="false"
        return
    fi
    
    NTFY_ENABLED="true"
    
    echo ""
    echo "Servidor ntfy:"
    echo "  1) https://ntfy.sh (público, gratis)"
    echo "  2) Servidor personalizado"
    read -p "Selecciona opción [1]: " ntfy_option
    ntfy_option=${ntfy_option:-1}
    
    if [ "$ntfy_option" = "2" ]; then
        read -p "URL del servidor ntfy: " NTFY_SERVER
    else
        NTFY_SERVER="https://ntfy.sh"
    fi
    
    read -p "Nombre del topic [wazuh-alerts-$(hostname)]: " ntfy_topic
    NTFY_TOPIC=${ntfy_topic:-wazuh-alerts-$(hostname)}
    
    log_success "ntfy configurado"
    echo "URL de suscripción: $NTFY_SERVER/$NTFY_TOPIC"
}

configure_email() {
    echo ""
    echo -e "${BLUE}=== CONFIGURACIÓN EMAIL ===${NC}"
    echo ""
    
    read -p "¿Habilitar notificaciones por email? (s/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Ss]$ ]]; then
        EMAIL_ENABLED="false"
        return
    fi
    
    EMAIL_ENABLED="true"
    
    echo ""
    echo "Proveedor de email:"
    echo "  1) Gmail"
    echo "  2) Outlook/Office365"
    echo "  3) SMTP personalizado"
    read -p "Selecciona opción [1]: " email_provider
    email_provider=${email_provider:-1}
    
    case $email_provider in
        1)
            EMAIL_SMTP_HOST="smtp.gmail.com"
            EMAIL_SMTP_PORT="587"
            EMAIL_USE_TLS="off"
            EMAIL_USE_STARTTLS="on"
            echo ""
            echo -e "${YELLOW}IMPORTANTE:${NC} Para Gmail necesitas una 'Contraseña de aplicación'"
            echo "Guía: https://support.google.com/accounts/answer/185833"
            ;;
        2)
            EMAIL_SMTP_HOST="smtp.office365.com"
            EMAIL_SMTP_PORT="587"
            EMAIL_USE_TLS="off"
            EMAIL_USE_STARTTLS="on"
            ;;
        3)
            read -p "Servidor SMTP: " EMAIL_SMTP_HOST
            read -p "Puerto SMTP [587]: " port
            EMAIL_SMTP_PORT=${port:-587}
            read -p "¿Usar TLS? (s/n) [n]: " -n 1 -r
            echo
            EMAIL_USE_TLS=$([[ $REPLY =~ ^[Ss]$ ]] && echo "on" || echo "off")
            read -p "¿Usar STARTTLS? (s/n) [s]: " -n 1 -r
            echo
            EMAIL_USE_STARTTLS=$([[ $REPLY =~ ^[Ss]$ ]] && echo "on" || echo "off")
            ;;
    esac
    
    echo ""
    read -p "Email remitente: " EMAIL_FROM
    read -p "Contraseña/App password: " -s EMAIL_SMTP_PASSWORD
    echo
    EMAIL_SMTP_USER="${EMAIL_FROM}"
    
    read -p "Email destinatario (puede ser el mismo): " EMAIL_TO
    
    # Configurar msmtp
    configure_msmtp
    
    log_success "Email configurado"
}

configure_msmtp() {
    log_info "Configurando msmtp..."
    
    cat > /etc/msmtprc << EOF
# msmtp configuration for Wazuh notifications
defaults
auth           on
tls            $EMAIL_USE_TLS
tls_starttls   $EMAIL_USE_STARTTLS
tls_trust_file /etc/ssl/certs/ca-certificates.crt
logfile        /var/log/msmtp.log

account        wazuh
host           $EMAIL_SMTP_HOST
port           $EMAIL_SMTP_PORT
from           $EMAIL_FROM
user           $EMAIL_SMTP_USER
password       $EMAIL_SMTP_PASSWORD

account default : wazuh
EOF
    
    chmod 600 /etc/msmtprc
    touch /var/log/msmtp.log
    chmod 666 /var/log/msmtp.log
    
    log_success "msmtp configurado"
}

test_email() {
    log_info "Enviando email de prueba..."
    
    echo "Test de notificaciones Wazuh - $(date)" | mail -s "Wazuh Notification Test" "$EMAIL_TO" 2>&1
    
    if [ $? -eq 0 ]; then
        log_success "Email enviado correctamente a $EMAIL_TO"
    else
        log_error "Error al enviar email. Verifica /var/log/msmtp.log"
    fi
}

configure_alert_level() {
    echo ""
    echo -e "${BLUE}=== NIVEL DE ALERTAS ===${NC}"
    echo ""
    echo "Niveles de alerta comunes:"
    echo "  3  - Informativo (muchas alertas)"
    echo "  5  - Bajo"
    echo "  7  - Medio"
    echo "  10 - Alto (recomendado para producción)"
    echo "  12 - Crítico"
    echo ""
    read -p "Nivel mínimo de alerta [10]: " level
    ALERT_LEVEL=${level:-10}
    log_success "Nivel configurado: $ALERT_LEVEL"
}

create_ntfy_integrator() {
    if [ "$NTFY_ENABLED" != "true" ]; then
        return
    fi
    
    log_info "Creando integrador ntfy..."
    
    cat > "$INTEGRATIONS_DIR/custom-ntfy" << 'EOF'
#!/bin/bash
# Wazuh ntfy Integration
CONFIG_FILE="/etc/wazuh-notify/config.conf"

if [ ! -f "$CONFIG_FILE" ]; then
    exit 1
fi

source "$CONFIG_FILE"

if [ "$NTFY_ENABLED" != "true" ]; then
    exit 0
fi

# El JSON viene en un archivo temporal
ALERT_FILE="$1"

if [ ! -f "$ALERT_FILE" ]; then
    exit 1
fi

INPUT_JSON=$(cat "$ALERT_FILE")

# Extraer campos
ALERT_LEVEL=$(echo "$INPUT_JSON" | jq -r '.rule.level // "0"')
ALERT_ID=$(echo "$INPUT_JSON" | jq -r '.rule.id // "unknown"')
ALERT_DESC=$(echo "$INPUT_JSON" | jq -r '.rule.description // "Sin descripción"')
AGENT_NAME=$(echo "$INPUT_JSON" | jq -r '.agent.name // "unknown"')
AGENT_IP=$(echo "$INPUT_JSON" | jq -r '.agent.ip // "unknown"')
TIMESTAMP=$(echo "$INPUT_JSON" | jq -r '.timestamp // "unknown"')
FULL_LOG=$(echo "$INPUT_JSON" | jq -r '.full_log // ""')

# Determinar prioridad y emoji
if [ "$ALERT_LEVEL" -ge 12 ]; then
    PRIORITY="urgent"
    EMOJI="🔴"
elif [ "$ALERT_LEVEL" -ge 10 ]; then
    PRIORITY="high"
    EMOJI="🟠"
elif [ "$ALERT_LEVEL" -ge 7 ]; then
    PRIORITY="default"
    EMOJI="🟡"
else
    PRIORITY="low"
    EMOJI="🔵"
fi

# Construir mensaje
TITLE="$EMOJI [Nivel $ALERT_LEVEL] $ALERT_DESC"
MESSAGE="Agente: $AGENT_NAME ($AGENT_IP)
Regla: $ALERT_ID
Tiempo: $TIMESTAMP

${FULL_LOG:0:300}"

# Enviar a ntfy
curl -s -m 5 \
    -H "Title: $TITLE" \
    -H "Priority: $PRIORITY" \
    -H "Tags: warning,wazuh" \
    -d "$MESSAGE" \
    "$NTFY_SERVER/$NTFY_TOPIC" > /dev/null 2>&1

exit 0
EOF
    
    chmod 750 "$INTEGRATIONS_DIR/custom-ntfy"
    chown root:wazuh "$INTEGRATIONS_DIR/custom-ntfy"
    
    log_success "Integrador ntfy creado"
}

create_email_integrator() {
    if [ "$EMAIL_ENABLED" != "true" ]; then
        return
    fi
    
    log_info "Creando integrador email..."
    
    cat > "$INTEGRATIONS_DIR/custom-email" << 'EOF'
#!/bin/bash
# Wazuh Email Integration
CONFIG_FILE="/etc/wazuh-notify/config.conf"

if [ ! -f "$CONFIG_FILE" ]; then
    exit 1
fi

source "$CONFIG_FILE"

if [ "$EMAIL_ENABLED" != "true" ]; then
    exit 0
fi

ALERT_FILE="$1"

if [ ! -f "$ALERT_FILE" ]; then
    exit 1
fi

INPUT_JSON=$(cat "$ALERT_FILE")

# Extraer campos
ALERT_LEVEL=$(echo "$INPUT_JSON" | jq -r '.rule.level // "0"')
ALERT_ID=$(echo "$INPUT_JSON" | jq -r '.rule.id // "unknown"')
ALERT_DESC=$(echo "$INPUT_JSON" | jq -r '.rule.description // "Sin descripción"')
AGENT_NAME=$(echo "$INPUT_JSON" | jq -r '.agent.name // "unknown"')
AGENT_IP=$(echo "$INPUT_JSON" | jq -r '.agent.ip // "unknown"')
TIMESTAMP=$(echo "$INPUT_JSON" | jq -r '.timestamp // "unknown"')
FULL_LOG=$(echo "$INPUT_JSON" | jq -r '.full_log // ""')
MITRE_IDS=$(echo "$INPUT_JSON" | jq -r '.rule.mitre.id[]? // empty' | tr '\n' ', ')

# Construir email
SUBJECT="[Wazuh Alert - Nivel $ALERT_LEVEL] $ALERT_DESC"

BODY="WAZUH SECURITY ALERT
===============================================

Nivel de Alerta: $ALERT_LEVEL
Regla ID: $ALERT_ID
Descripción: $ALERT_DESC
Agente: $AGENT_NAME ($AGENT_IP)
Timestamp: $TIMESTAMP
MITRE ATT&CK: ${MITRE_IDS:-N/A}

Log completo:
$FULL_LOG

===============================================
Generado por Wazuh Notification System
"

# Enviar email
echo "$BODY" | mail -s "$SUBJECT" "$EMAIL_TO" 2>&1

exit 0
EOF
    
    chmod 750 "$INTEGRATIONS_DIR/custom-email"
    chown root:wazuh "$INTEGRATIONS_DIR/custom-email"
    
    log_success "Integrador email creado"
}

configure_ossec_conf() {
    log_info "Configurando ossec.conf..."
    
    # Backup
    cp "$WAZUH_DIR/etc/ossec.conf" "$WAZUH_DIR/etc/ossec.conf.backup.$(date +%s)"
    
    # Eliminar integraciones existentes de nuestro sistema
    sed -i '/<integration>/,/<\/integration>/d' "$WAZUH_DIR/etc/ossec.conf"
    
    # Preparar nuevas integraciones
    INTEGRATIONS=""
    
    if [ "$NTFY_ENABLED" = "true" ]; then
        INTEGRATIONS+="  <integration>
    <name>custom-ntfy</name>
    <hook_url>local</hook_url>
    <level>$ALERT_LEVEL</level>
    <alert_format>json</alert_format>
  </integration>

"
    fi
    
    if [ "$EMAIL_ENABLED" = "true" ]; then
        INTEGRATIONS+="  <integration>
    <name>custom-email</name>
    <hook_url>local</hook_url>
    <level>$ALERT_LEVEL</level>
    <alert_format>json</alert_format>
  </integration>

"
    fi
    
    # Insertar antes del cierre de ossec_config
    sed -i "s|</ossec_config>|$INTEGRATIONS</ossec_config>|" "$WAZUH_DIR/etc/ossec.conf"
    
    log_success "ossec.conf configurado"
}

restart_wazuh() {
    log_info "Reiniciando Wazuh Manager..."
    systemctl restart wazuh-manager
    sleep 5
    
    if systemctl is-active --quiet wazuh-manager; then
        log_success "Wazuh Manager reiniciado correctamente"
    else
        log_error "Error al reiniciar Wazuh Manager"
        exit 1
    fi
}

create_management_script() {
    log_info "Creando script de gestión..."
    
    cat > /usr/local/bin/wazuh-notify << 'EOFMGMT'
#!/bin/bash
# Wazuh Notification Management Script

CONFIG_FILE="/etc/wazuh-notify/config.conf"
WAZUH_CONF="/var/ossec/etc/ossec.conf"

show_status() {
    if [ ! -f "$CONFIG_FILE" ]; then
        echo "Sistema no configurado"
        return
    fi
    
    source "$CONFIG_FILE"
    
    echo "Estado del sistema de notificaciones:"
    echo ""
    echo "Nivel de alertas: $ALERT_LEVEL"
    echo ""
    echo "ntfy:"
    echo "  Habilitado: $NTFY_ENABLED"
    [ "$NTFY_ENABLED" = "true" ] && echo "  URL: $NTFY_SERVER/$NTFY_TOPIC"
    echo ""
    echo "Email:"
    echo "  Habilitado: $EMAIL_ENABLED"
    [ "$EMAIL_ENABLED" = "true" ] && echo "  Destinatario: $EMAIL_TO"
    echo ""
    echo "Wazuh Manager: $(systemctl is-active wazuh-manager)"
}

change_level() {
    if [ ! -f "$CONFIG_FILE" ]; then
        echo "Error: Sistema no configurado"
        exit 1
    fi
    
    read -p "Nuevo nivel de alerta [10]: " new_level
    new_level=${new_level:-10}
    
    sed -i "s/ALERT_LEVEL=.*/ALERT_LEVEL=$new_level/" "$CONFIG_FILE"
    sed -i "s|<level>[0-9]*</level>|<level>$new_level</level>|g" "$WAZUH_CONF"
    
    systemctl restart wazuh-manager
    echo "Nivel actualizado a: $new_level"
}

test_notifications() {
    logger -p auth.crit -t wazuh-test "Test de notificaciones Wazuh - $(date)"
    echo "Alerta de prueba generada. Verifica tus notificaciones en 10 segundos."
}

case "$1" in
    status)
        show_status
        ;;
    level)
        change_level
        ;;
    test)
        test_notifications
        ;;
    restart)
        systemctl restart wazuh-manager
        echo "Wazuh Manager reiniciado"
        ;;
    *)
        echo "Uso: wazuh-notify {status|level|test|restart}"
        echo ""
        echo "Comandos:"
        echo "  status  - Mostrar estado del sistema"
        echo "  level   - Cambiar nivel de alertas"
        echo "  test    - Enviar notificación de prueba"
        echo "  restart - Reiniciar Wazuh Manager"
        exit 1
        ;;
esac
EOFMGMT
    
    chmod +x /usr/local/bin/wazuh-notify
    log_success "Script de gestión creado: wazuh-notify"
}

show_summary() {
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║                                                        ║${NC}"
    echo -e "${GREEN}║   INSTALACIÓN COMPLETADA EXITOSAMENTE                  ║${NC}"
    echo -e "${GREEN}║                                                        ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${BLUE}Configuración:${NC}"
    echo "  Nivel de alertas: $ALERT_LEVEL"
    
    if [ "$NTFY_ENABLED" = "true" ]; then
        echo ""
        echo -e "${BLUE}ntfy configurado:${NC}"
        echo "  URL: $NTFY_SERVER/$NTFY_TOPIC"
        echo "  Suscríbete en tu móvil o navegador"
    fi
    
    if [ "$EMAIL_ENABLED" = "true" ]; then
        echo ""
        echo -e "${BLUE}Email configurado:${NC}"
        echo "  Destinatario: $EMAIL_TO"
    fi
    
    echo ""
    echo -e "${BLUE}Comandos disponibles:${NC}"
    echo "  wazuh-notify status   - Ver estado"
    echo "  wazuh-notify level    - Cambiar nivel"
    echo "  wazuh-notify test     - Probar notificaciones"
    echo "  wazuh-notify restart  - Reiniciar Wazuh"
    echo ""
    echo -e "${BLUE}Archivos de configuración:${NC}"
    echo "  $CONFIG_FILE"
    echo "  $WAZUH_DIR/etc/ossec.conf"
    echo ""
}

# MENÚ PRINCIPAL
main_menu() {
    clear
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════════════════════╗"
    echo "║                                                        ║"
    echo "║         WAZUH NOTIFICATION SYSTEM                      ║"
    echo "║         Instalador y Configurador v1.0                 ║"
    echo "║                                                        ║"
    echo "╚════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo ""
    
    check_root
    check_wazuh
    
    if load_config; then
        log_info "Configuración existente detectada"
        echo ""
        echo "1) Reconfigurar sistema"
        echo "2) Cambiar nivel de alertas"
        echo "3) Ver estado"
        echo "4) Salir"
        echo ""
        read -p "Selecciona opción: " option
        
        case $option in
            1)
                # Continuar con configuración completa
                ;;
            2)
                configure_alert_level
                save_config
                configure_ossec_conf
                restart_wazuh
                log_success "Nivel actualizado"
                exit 0
                ;;
            3)
                /usr/local/bin/wazuh-notify status
                exit 0
                ;;
            4)
                exit 0
                ;;
        esac
    fi
    
    # Configuración completa
    install_dependencies
    create_config_directory
    configure_alert_level
    configure_ntfy
    configure_email
    
    # Guardar configuración
    save_config
    
    # Crear integradores
    create_ntfy_integrator
    create_email_integrator
    
    # Configurar Wazuh
    configure_ossec_conf
    
    # Crear script de gestión
    create_management_script
    
    # Reiniciar Wazuh
    restart_wazuh
    
    # Test de email si está habilitado
    if [ "$EMAIL_ENABLED" = "true" ]; then
        echo ""
        read -p "¿Enviar email de prueba? (s/n): " -n 1 -r
        echo
        [[ $REPLY =~ ^[Ss]$ ]] && test_email
    fi
    
    # Resumen
    show_summary
}

# Ejecutar menú principal
main_menu
