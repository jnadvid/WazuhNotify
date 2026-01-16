# Ejemplos de Configuración

## Configuración para Diferentes Escenarios

### 1. Servidor Web en Producción

```bash
# /etc/wazuh-notify/config.conf
ALERT_LEVEL=10
NTFY_ENABLED=true
NTFY_SERVER=https://ntfy.example.com  # Servidor propio
NTFY_TOPIC=prod-web-server-alerts
EMAIL_ENABLED=true
EMAIL_SMTP_HOST=smtp.gmail.com
EMAIL_SMTP_PORT=587
EMAIL_FROM=alertas@empresa.com
EMAIL_TO=soc@empresa.com,admin@empresa.com
EMAIL_USE_TLS=off
EMAIL_USE_STARTTLS=on
```

**Notificaciones esperadas:**
- Intentos de fuerza bruta
- Fallos de autenticación múltiples
- Cambios en archivos críticos
- Intentos de explotación de vulnerabilidades

### 2. Entorno de Desarrollo

```bash
ALERT_LEVEL=5
NTFY_ENABLED=true
NTFY_SERVER=https://ntfy.sh
NTFY_TOPIC=dev-wazuh-testing
EMAIL_ENABLED=false
```

**Uso:**
- Monitoreo detallado durante desarrollo
- Testing de reglas personalizadas
- Debugging de integraciones

### 3. Servidor de Base de Datos Crítica

```bash
ALERT_LEVEL=12
NTFY_ENABLED=true
NTFY_SERVER=https://ntfy.empresa.com
NTFY_TOPIC=db-critical-alerts-$(openssl rand -hex 8)
EMAIL_ENABLED=true
EMAIL_TO=dba@empresa.com,ciso@empresa.com
```

**Notificaciones esperadas:**
- Solo incidentes críticos
- Intentos de acceso no autorizado
- Cambios en configuración de DB
- Actividad sospechosa de usuarios privilegiados

### 4. Múltiples Servidores (Centralizado)

```bash
# Servidor 1 (Web)
NTFY_TOPIC=alerts-web-01

# Servidor 2 (DB)
NTFY_TOPIC=alerts-db-01

# Servidor 3 (App)
NTFY_TOPIC=alerts-app-01

# Topic general (todos)
NTFY_TOPIC=alerts-all
```

## Configuración de Email por Proveedor

### Gmail Corporativo (G Suite / Workspace)

```bash
EMAIL_SMTP_HOST=smtp.gmail.com
EMAIL_SMTP_PORT=587
EMAIL_SMTP_USER=alertas@tudominio.com
EMAIL_SMTP_PASSWORD=xxxx-xxxx-xxxx-xxxx  # App password
EMAIL_FROM=alertas@tudominio.com
EMAIL_TO=soc@tudominio.com
EMAIL_USE_TLS=off
EMAIL_USE_STARTTLS=on
```

### Microsoft 365 / Outlook

```bash
EMAIL_SMTP_HOST=smtp.office365.com
EMAIL_SMTP_PORT=587
EMAIL_SMTP_USER=alertas@empresa.com
EMAIL_SMTP_PASSWORD=TuPassword123
EMAIL_FROM=alertas@empresa.com
EMAIL_TO=equipo@empresa.com
EMAIL_USE_TLS=off
EMAIL_USE_STARTTLS=on
```

### SendGrid

```bash
EMAIL_SMTP_HOST=smtp.sendgrid.net
EMAIL_SMTP_PORT=587
EMAIL_SMTP_USER=apikey
EMAIL_SMTP_PASSWORD=SG.xxxxxxxxxxxx  # API Key
EMAIL_FROM=noreply@empresa.com
EMAIL_TO=alertas@empresa.com
EMAIL_USE_TLS=off
EMAIL_USE_STARTTLS=on
```

### Servidor SMTP Propio (con TLS)

```bash
EMAIL_SMTP_HOST=mail.empresa.local
EMAIL_SMTP_PORT=465
EMAIL_SMTP_USER=wazuh@empresa.local
EMAIL_SMTP_PASSWORD=SecurePassword123
EMAIL_FROM=wazuh@empresa.local
EMAIL_TO=soc@empresa.local
EMAIL_USE_TLS=on
EMAIL_USE_STARTTLS=off
```

### Amazon SES

```bash
EMAIL_SMTP_HOST=email-smtp.us-east-1.amazonaws.com
EMAIL_SMTP_PORT=587
EMAIL_SMTP_USER=AKIAIOSFODNN7EXAMPLE  # SMTP username
EMAIL_SMTP_PASSWORD=wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
EMAIL_FROM=alertas@empresa.com
EMAIL_TO=soc@empresa.com
EMAIL_USE_TLS=off
EMAIL_USE_STARTTLS=on
```

## Ejemplos de Reglas Personalizadas

### Crear alertas personalizadas en Wazuh

Archivo: `/var/ossec/etc/rules/local_rules.xml`

```xml
<!-- Alerta personalizada: Múltiples fallos SSH desde misma IP -->
<group name="custom_ssh,">
  <rule id="100100" level="10">
    <if_sid>5710</if_sid>
    <same_source_ip />
    <description>Múltiples intentos SSH fallidos desde $(srcip)</description>
    <group>authentication_failed,pci_dss_10.2.4,pci_dss_10.2.5,</group>
  </rule>
</group>

<!-- Alerta: Cambio en archivo crítico -->
<group name="custom_integrity,">
  <rule id="100200" level="12">
    <if_sid>550</if_sid>
    <match>/etc/passwd|/etc/shadow|/etc/sudoers</match>
    <description>Cambio detectado en archivo crítico del sistema</description>
    <group>pci_dss_11.5,hipaa_164.312.c.1,</group>
  </rule>
</group>

<!-- Alerta: Comando sudo sospechoso -->
<group name="custom_sudo,">
  <rule id="100300" level="12">
    <if_sid>5402</if_sid>
    <match>rm -rf /|dd if=|mkfs|fdisk</match>
    <description>Comando sudo potencialmente destructivo ejecutado</description>
    <mitre>
      <id>T1485</id>
    </mitre>
  </rule>
</group>

<!-- Alerta: Escaneo de puertos detectado -->
<group name="custom_network,">
  <rule id="100400" level="10" frequency="10" timeframe="60">
    <if_group>firewall</if_group>
    <same_source_ip />
    <description>Posible escaneo de puertos desde $(srcip)</description>
    <mitre>
      <id>T1046</id>
    </mitre>
  </rule>
</group>

<!-- Alerta: Login fuera de horario laboral -->
<group name="custom_time,">
  <rule id="100500" level="8">
    <if_sid>5501</if_sid>
    <time>8 pm - 6 am</time>
    <description>Login SSH fuera de horario laboral</description>
  </rule>
</group>
```

### Aplicar reglas personalizadas

```bash
# Editar reglas
sudo nano /var/ossec/etc/rules/local_rules.xml

# Verificar sintaxis
sudo /var/ossec/bin/wazuh-logtest

# Reiniciar Wazuh
sudo systemctl restart wazuh-manager
```

## Filtrado Avanzado de Alertas

### Excluir alertas específicas

Editar `/var/ossec/etc/ossec.conf`:

```xml
<!-- No notificar alertas de regla 5402 (sudo normal) -->
<integration>
  <name>custom-ntfy</name>
  <hook_url>local</hook_url>
  <level>10</level>
  <rule_id>5402</rule_id>
  <alert_format>json</alert_format>
  <skip>yes</skip>
</integration>
```

### Notificar solo grupos específicos

```xml
<!-- Solo alertas de SSH y FTP -->
<integration>
  <name>custom-email</name>
  <hook_url>local</hook_url>
  <level>10</level>
  <group>sshd,ftp</group>
  <alert_format>json</alert_format>
</integration>
```

### Notificar solo de agentes específicos

```xml
<!-- Solo del servidor web -->
<integration>
  <name>custom-ntfy</name>
  <hook_url>local</hook_url>
  <level>10</level>
  <agent_id>001</agent_id>
  <alert_format>json</alert_format>
</integration>
```

## Scripts de Automatización

### Backup automático de configuración

```bash
#!/bin/bash
# /usr/local/bin/wazuh-notify-backup.sh

BACKUP_DIR="/var/backups/wazuh-notify"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p "$BACKUP_DIR"

# Backup de configuración
cp -r /etc/wazuh-notify "$BACKUP_DIR/config-$DATE"
cp /var/ossec/etc/ossec.conf "$BACKUP_DIR/ossec-$DATE.conf"
cp /var/ossec/integrations/custom-* "$BACKUP_DIR/" 2>/dev/null

# Comprimir
tar -czf "$BACKUP_DIR/wazuh-notify-backup-$DATE.tar.gz" \
    -C "$BACKUP_DIR" "config-$DATE" "ossec-$DATE.conf"

# Limpiar backups antiguos (más de 30 días)
find "$BACKUP_DIR" -name "*.tar.gz" -mtime +30 -delete

echo "Backup completado: $BACKUP_DIR/wazuh-notify-backup-$DATE.tar.gz"
```

### Agregar a crontab:

```bash
# Backup diario a las 2 AM
0 2 * * * /usr/local/bin/wazuh-notify-backup.sh
```

### Monitoreo de salud del sistema

```bash
#!/bin/bash
# /usr/local/bin/wazuh-notify-health.sh

# Verificar que Wazuh está corriendo
if ! systemctl is-active --quiet wazuh-manager; then
    echo "ERROR: Wazuh Manager no está corriendo"
    exit 1
fi

# Verificar que los integradores existen
if [ ! -f /var/ossec/integrations/custom-ntfy ]; then
    echo "ERROR: Integrador ntfy no encontrado"
    exit 1
fi

# Verificar últimas alertas
LAST_ALERT=$(stat -c %Y /var/ossec/logs/alerts/alerts.json 2>/dev/null)
NOW=$(date +%s)
DIFF=$((NOW - LAST_ALERT))

if [ $DIFF -gt 3600 ]; then
    echo "WARNING: No hay alertas en la última hora"
fi

echo "Sistema OK"
```

## Integración con Otros Sistemas

### Webhook a Slack

Modificar `/var/ossec/integrations/custom-ntfy`:

```bash
# Agregar al final del script
SLACK_WEBHOOK="https://hooks.slack.com/services/T00000000/B00000000/XXXXXXXXXXXX"

curl -s -X POST "$SLACK_WEBHOOK" \
    -H 'Content-Type: application/json' \
    -d "{
        \"text\": \"$TITLE\",
        \"attachments\": [{
            \"color\": \"danger\",
            \"text\": \"$MESSAGE\"
        }]
    }"
```

### Integración con PagerDuty

```bash
PAGERDUTY_KEY="tu-integration-key"

curl -s -X POST "https://events.pagerduty.com/v2/enqueue" \
    -H 'Content-Type: application/json' \
    -d "{
        \"routing_key\": \"$PAGERDUTY_KEY\",
        \"event_action\": \"trigger\",
        \"payload\": {
            \"summary\": \"$TITLE\",
            \"severity\": \"error\",
            \"source\": \"$AGENT_NAME\"
        }
    }"
```

### Envío a Elasticsearch

```bash
ES_URL="http://localhost:9200"
ES_INDEX="wazuh-alerts"

curl -s -X POST "$ES_URL/$ES_INDEX/_doc" \
    -H 'Content-Type: application/json' \
    -d "$INPUT_JSON"
```

## Optimización de Rendimiento

### Reducir carga en servidor

```bash
# Limitar frecuencia de notificaciones
# Editar /var/ossec/integrations/custom-ntfy

LAST_NOTIFICATION_FILE="/tmp/last_wazuh_notification"
CURRENT_TIME=$(date +%s)

if [ -f "$LAST_NOTIFICATION_FILE" ]; then
    LAST_TIME=$(cat "$LAST_NOTIFICATION_FILE")
    TIME_DIFF=$((CURRENT_TIME - LAST_TIME))
    
    # Solo enviar si han pasado más de 60 segundos
    if [ $TIME_DIFF -lt 60 ]; then
        exit 0
    fi
fi

echo "$CURRENT_TIME" > "$LAST_NOTIFICATION_FILE"
```

### Agrupar notificaciones

```bash
# Buffer de alertas (enviar cada 5 minutos)
BUFFER_FILE="/tmp/wazuh_alert_buffer"
echo "$TITLE" >> "$BUFFER_FILE"

# Usar cron para enviar buffer
# */5 * * * * /usr/local/bin/send-buffered-alerts.sh
```

## Testing y Validación

### Generar alertas de prueba

```bash
# Alerta nivel 5
logger -p auth.info "Test alert level 5"

# Alerta nivel 10 (múltiples intentos SSH)
for i in {1..6}; do
    logger -p auth.info "sshd: Failed password for test from 192.168.1.1"
    sleep 1
done

# Alerta nivel 12 (sudo root)
sudo su -c "echo test"
```

### Verificar delivery de notificaciones

```bash
# Ver últimas alertas procesadas
sudo tail -20 /var/ossec/logs/alerts/alerts.json | jq .

# Ver logs de integración
sudo tail -50 /var/ossec/logs/ossec.log | grep integrat

# Probar integrador manualmente
sudo /var/ossec/integrations/custom-ntfy \
    /var/ossec/logs/alerts/.alert.tmp
```
