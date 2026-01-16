# Wazuh Notification System

Sistema completo de notificaciones en tiempo real para Wazuh SIEM que envía alertas de seguridad por **ntfy** y **Email**.

![Version](https://img.shields.io/badge/version-1.0-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)
![Wazuh](https://img.shields.io/badge/Wazuh-4.x-orange.svg)

## Características

✨ **Notificaciones Instantáneas**
- 📱 Notificaciones push a móviles Android/iOS vía [ntfy](https://ntfy.sh)
- 📧 Alertas por email con soporte Gmail, Outlook y SMTP personalizado
- 🎯 Configuración del nivel de alerta (3-15)
- 🚀 Instalación automatizada en un solo comando

🔧 **Gestión Sencilla**
- Menu interactivo de configuración
- Comando de gestión `wazuh-notify` integrado
- Persistente tras reinicios del servidor
- Compatible con Wazuh 4.x

🔒 **Seguridad**
- Credenciales almacenadas de forma segura
- Integración nativa con Wazuh
- Sin dependencias externas complejas

## Requisitos

- Ubuntu/Debian con Wazuh Manager instalado
- Acceso root
- Conexión a Internet

## Instalación Rápida

```bash
# Descargar el instalador
wget https://raw.githubusercontent.com/tu-usuario/wazuh-notify/main/wazuh-notify-installer.sh

# Dar permisos de ejecución
chmod +x wazuh-notify-installer.sh

# Ejecutar instalador
sudo ./wazuh-notify-installer.sh
```

El instalador te guiará paso a paso por la configuración.

## Configuración

### Opción 1: ntfy (Notificaciones Push)

1. **Servidor ntfy**:
   - Público (ntfy.sh) - Gratis, sin registro necesario
   - Servidor propio - Mayor privacidad

2. **Suscripción**:
   - **Móvil**: Descarga la app ntfy ([Android](https://play.google.com/store/apps/details?id=io.heckel.ntfy) / [iOS](https://apps.apple.com/app/ntfy/id1625396347))
   - **Web**: Abre `https://ntfy.sh/tu-topic` en el navegador

### Opción 2: Email

Proveedores soportados:

#### Gmail
1. Activa la verificación en 2 pasos
2. Genera una "Contraseña de aplicación" en https://myaccount.google.com/apppasswords
3. Usa esa contraseña en el instalador

#### Outlook/Office365
- Usuario: tu email completo
- Contraseña: tu contraseña normal

#### SMTP Personalizado
- Configura manualmente host, puerto y tipo de cifrado

### Niveles de Alerta

| Nivel | Descripción | Uso recomendado |
|-------|-------------|-----------------|
| 3 | Informativo | Desarrollo/Testing |
| 5 | Bajo | Monitoreo detallado |
| 7 | Medio | Eventos importantes |
| **10** | **Alto** | **Producción (recomendado)** |
| 12 | Crítico | Solo incidentes graves |
| 15 | Crítico severo | Ataques confirmados |

## Uso

### Comandos Disponibles

```bash
# Ver estado del sistema
wazuh-notify status

# Cambiar nivel de alertas
wazuh-notify level

# Enviar notificación de prueba
wazuh-notify test

# Reiniciar Wazuh Manager
wazuh-notify restart
```

### Ejemplos de Notificaciones

**Alerta de Fuerza Bruta SSH (Nivel 10)**
```
🟠 [Nivel 10] Fail2Ban: IP bloqueada por fuerza bruta SSH
Agente: servidor-web (192.168.1.100)
Regla: 100401
Tiempo: 2026-01-16T18:30:00

2026-01-16 18:29:58 fail2ban.actions: NOTICE [sshd] Ban 203.0.113.10
```

**Intento de Escalada de Privilegios (Nivel 12)**
```
🔴 [Nivel 12] Posible intento de escalada de privilegios
Agente: servidor-db (10.0.0.50)
Regla: 5402
Tiempo: 2026-01-16T19:15:00

sudo: usuario NO autorizado intenta ejecutar comando root
```

## Estructura de Archivos

```
/etc/wazuh-notify/
└── config.conf                    # Configuración del sistema

/var/ossec/integrations/
├── custom-ntfy                    # Integrador ntfy
└── custom-email                   # Integrador email

/usr/local/bin/
└── wazuh-notify                   # Comando de gestión

/var/ossec/etc/
└── ossec.conf                     # Configuración Wazuh (modificado)
```

## Arquitectura

```
┌─────────────────┐
│  Wazuh Manager  │
│   (analysisd)   │
└────────┬────────┘
         │
         ├─ Alerta nivel ≥ configurado
         │
    ┌────┴────┬──────────────┐
    │         │              │
    ▼         ▼              ▼
┌───────┐ ┌──────┐ ┌──────────────┐
│ ntfy  │ │Email │ │ integratord  │
│ push  │ │SMTP  │ │   (Wazuh)    │
└───────┘ └──────┘ └──────────────┘
```

## Troubleshooting

### Las notificaciones no llegan

```bash
# Verificar estado
wazuh-notify status

# Ver logs de Wazuh
sudo tail -f /var/ossec/logs/ossec.log | grep integrat

# Ver logs de email
sudo tail -f /var/log/msmtp.log

# Verificar integradores
ls -la /var/ossec/integrations/custom-*

# Probar manualmente
sudo /var/ossec/integrations/custom-ntfy /ruta/a/archivo/alerta.json
```

### Email no funciona (Gmail)

1. Verifica que usas una "Contraseña de aplicación", no tu contraseña normal
2. Comprueba que la verificación en 2 pasos está activa
3. Revisa `/var/log/msmtp.log` para errores específicos

### ntfy no llega

1. Verifica conectividad: `curl -d "test" https://ntfy.sh/tu-topic`
2. Comprueba que el topic es correcto
3. Verifica que la app está suscrita al topic correcto

### Cambiar configuración

```bash
# Reconfigurar todo
sudo ./wazuh-notify-installer.sh

# O editar manualmente
sudo nano /etc/wazuh-notify/config.conf
sudo systemctl restart wazuh-manager
```

## Seguridad

⚠️ **Consideraciones importantes**:

1. **Credenciales**: Almacenadas en `/etc/wazuh-notify/config.conf` con permisos 600
2. **ntfy público**: Los mensajes son públicos si alguien conoce tu topic. Para mayor privacidad, usa servidor propio
3. **Email**: Las contraseñas se almacenan en texto plano en `/etc/msmtprc`. Usa contraseñas de aplicación, no principales

### Recomendaciones

- Usa topics aleatorios largos para ntfy: `wazuh-alerts-$(openssl rand -hex 16)`
- Para producción, considera servidor ntfy propio: https://docs.ntfy.sh/install/
- Usa contraseñas de aplicación, nunca contraseñas principales
- Revisa periódicamente los logs: `/var/ossec/logs/`

## Desinstalación

```bash
# Eliminar integradores
sudo rm -f /var/ossec/integrations/custom-ntfy
sudo rm -f /var/ossec/integrations/custom-email

# Eliminar configuración
sudo rm -rf /etc/wazuh-notify

# Eliminar comando de gestión
sudo rm -f /usr/local/bin/wazuh-notify

# Restaurar ossec.conf (si tienes backup)
sudo cp /var/ossec/etc/ossec.conf.backup.TIMESTAMP /var/ossec/etc/ossec.conf

# Reiniciar Wazuh
sudo systemctl restart wazuh-manager
```

## Contribuir

Las contribuciones son bienvenidas. Por favor:

1. Fork el repositorio
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## Casos de Uso

### Empresa con equipo SOC

```bash
# Nivel alto, solo email para tickets
ALERT_LEVEL=10
EMAIL_ENABLED=true
NTFY_ENABLED=false
EMAIL_TO=soc@empresa.com
```

### Administrador individual

```bash
# Nivel medio, ntfy para móvil
ALERT_LEVEL=7
EMAIL_ENABLED=false
NTFY_ENABLED=true
```

### Modo paranoia

```bash
# Todo nivel 3+, ambos canales
ALERT_LEVEL=3
EMAIL_ENABLED=true
NTFY_ENABLED=true
```

## FAQ

**¿Puedo usar Gmail sin verificación en 2 pasos?**
No, Google requiere contraseñas de aplicación para apps de terceros.

**¿Los mensajes de ntfy son privados?**
En ntfy.sh público, cualquiera que conozca el topic puede suscribirse. Para privacidad, usa servidor propio.

**¿Funciona con Wazuh 3.x?**
Este script está probado con Wazuh 4.x. Puede funcionar en 3.x pero no está garantizado.

**¿Cuántas notificaciones puedo enviar?**
- ntfy.sh público: ~250 mensajes/día por IP
- Email: Depende de tu proveedor SMTP
- Servidor propio: Sin límites

**¿Puedo usar ambos (ntfy + email)?**
Sí, puedes habilitar ambos canales simultáneamente.

## Recursos Adicionales

- [Documentación Wazuh](https://documentation.wazuh.com)
- [Documentación ntfy](https://docs.ntfy.sh)
- [Wazuh Rules](https://documentation.wazuh.com/current/user-manual/ruleset/index.html)
- [MITRE ATT&CK](https://attack.mitre.org)

## Licencia

MIT License - Ver archivo [LICENSE](LICENSE)

## Autor

**Israel** - Especialista en Ciberseguridad OT/ICS
- 25+ años de experiencia en ciberseguridad
- Ex-CISO y Red Team specialist
- Instructor en Escuela Internacional de Gerencia

## Agradecimientos

- Equipo de Wazuh por el excelente SIEM
- Proyecto ntfy por las notificaciones push
- Comunidad de ciberseguridad

---

⭐ Si este proyecto te resulta útil, considera darle una estrella en GitHub

📧 Reporta bugs o sugiere mejoras en [Issues](https://github.com/tu-usuario/wazuh-notify/issues)
