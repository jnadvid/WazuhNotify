# Changelog

Todos los cambios notables en este proyecto serán documentados en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/),
y este proyecto adhiere a [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-01-16

### Añadido
- Script de instalación automatizada con menú interactivo
- Soporte para notificaciones ntfy (push móvil)
- Soporte para notificaciones por email (Gmail, Outlook, SMTP)
- Configuración de nivel de alertas personalizable (3-15)
- Comando de gestión `wazuh-notify` con subcomandos:
  - `status` - Ver estado del sistema
  - `level` - Cambiar nivel de alertas
  - `test` - Enviar notificación de prueba
  - `restart` - Reiniciar Wazuh Manager
- Integradores nativos de Wazuh para ntfy y email
- Almacenamiento seguro de credenciales en `/etc/wazuh-notify/`
- Persistencia automática tras reinicios del servidor
- Script de desinstalación completo
- Detección automática de Wazuh instalado
- Instalación de dependencias automática
- Soporte para servidores ntfy personalizados
- Configuración msmtp para envío de emails
- Emojis contextuales según nivel de alerta (🔴🟠🟡🔵)
- Prioridades dinámicas en notificaciones ntfy
- Formato de alertas con información detallada:
  - Nivel y descripción de la alerta
  - Agente afectado (nombre e IP)
  - ID de regla
  - Timestamp
  - Log completo (primeros 300 caracteres)
- README.md completo con ejemplos y troubleshooting
- Documentación de ejemplos (EXAMPLES.md)
- Licencia MIT

### Características de Seguridad
- Permisos restrictivos (750/600) en archivos de configuración
- Almacenamiento de contraseñas con permisos 600
- Verificación de ejecución como root
- Backup automático de ossec.conf antes de modificaciones
- Validación de instalación de Wazuh antes de continuar

### Compatibilidad
- Ubuntu 20.04 LTS y superior
- Debian 10 y superior
- Wazuh Manager 4.x
- Soporte para Gmail con autenticación en 2 pasos
- Soporte para Office 365 / Outlook
- Soporte para servidores SMTP personalizados con TLS/STARTTLS

### Documentación
- Guía de instalación paso a paso
- Ejemplos de configuración para diferentes escenarios
- Guía de troubleshooting
- FAQ completo
- Ejemplos de reglas personalizadas Wazuh
- Integración con sistemas externos (Slack, PagerDuty, ES)

## [Unreleased]

### Por Añadir
- Soporte para notificaciones a Discord
- Soporte para notificaciones a Telegram
- Dashboard web de configuración
- API REST para gestión remota
- Plantillas de alertas personalizables
- Filtros avanzados de alertas por:
  - Agente específico
  - Grupo de reglas
  - Nivel de gravedad
  - Horario
- Agregación de alertas (rate limiting inteligente)
- Estadísticas de notificaciones enviadas
- Soporte para múltiples destinatarios email
- Integración con SIEM externos
- Soporte para Wazuh 5.x
- Contenedor Docker
- Playbook Ansible para despliegue automatizado
- Tests automatizados
- CI/CD con GitHub Actions

### Por Mejorar
- Optimización de rendimiento para entornos con >10k alertas/día
- Reducción de uso de memoria en integradores
- Caché de configuración para evitar lecturas repetidas
- Logs rotativos para debug
- Mejor manejo de errores de red (retry automático)
- Validación de configuración antes de aplicar cambios

### Conocido
- ntfy.sh público tiene límite de ~250 mensajes/día
- Gmail requiere contraseña de aplicación (no soporta contraseña normal)
- En sistemas con firewall estricto, verificar conectividad a ntfy.sh
- msmtp puede tener problemas con algunos servidores SMTP legacy

## [0.9.0-beta] - 2026-01-15

### Añadido
- Versión beta inicial para testing interno
- Integrador ntfy básico
- Configuración manual de ossec.conf

### Problemas Conocidos (Resueltos en 1.0.0)
- Integrador recibía JSON vacío (stdin vs archivo)
- Duplicación de configuración en ossec.conf
- Sin persistencia tras reinicios
- Configuración manual propensa a errores

## Roadmap Futuro

### Versión 1.1.0 (Q1 2026)
- [ ] Dashboard web de gestión
- [ ] Soporte Discord y Telegram
- [ ] API REST
- [ ] Múltiples destinatarios email

### Versión 1.2.0 (Q2 2026)
- [ ] Plantillas personalizables
- [ ] Filtros avanzados
- [ ] Agregación inteligente
- [ ] Estadísticas y reporting

### Versión 2.0.0 (Q3 2026)
- [ ] Reescritura en Python
- [ ] Interfaz gráfica completa
- [ ] Machine Learning para detección de patrones
- [ ] Integración bidireccional (respuesta a alertas)

---

## Notas de Migración

### De 0.9.0-beta a 1.0.0
1. Ejecutar script de desinstalación de versión anterior
2. Ejecutar nuevo instalador `wazuh-notify-installer.sh`
3. Reconfigurar nivel de alertas y credenciales
4. Probar con `wazuh-notify test`

No se requieren cambios en reglas personalizadas de Wazuh.

---

## Contribuyendo

Para reportar bugs o sugerir mejoras, por favor abre un issue en:
https://github.com/tu-usuario/wazuh-notify/issues

Para contribuir con código:
1. Fork del repositorio
2. Crea branch para tu feature
3. Haz commit de tus cambios
4. Push a tu branch
5. Abre un Pull Request

---

## Créditos

Gracias a todos los que han contribuido a este proyecto:
- Israel - Autor y mantenedor principal
- Comunidad Wazuh - Por el excelente SIEM
- Proyecto ntfy - Por las notificaciones push
- Testers beta - Por reportar bugs y sugerir mejoras

---

## Licencia

Este proyecto está licenciado bajo MIT License - ver archivo [LICENSE](LICENSE) para detalles.
