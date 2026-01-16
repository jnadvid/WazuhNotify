# Guía de Contribución

¡Gracias por tu interés en contribuir a Wazuh Notification System! Este documento te guiará en el proceso.

## Tabla de Contenidos

- [Código de Conducta](#código-de-conducta)
- [¿Cómo Puedo Contribuir?](#cómo-puedo-contribuir)
- [Reportar Bugs](#reportar-bugs)
- [Sugerir Mejoras](#sugerir-mejoras)
- [Pull Requests](#pull-requests)
- [Guía de Estilo](#guía-de-estilo)
- [Estructura del Proyecto](#estructura-del-proyecto)
- [Testing](#testing)

## Código de Conducta

Este proyecto adhiere a un código de conducta. Al participar, se espera que mantengas este código. Por favor reporta comportamientos inaceptables a [email].

## ¿Cómo Puedo Contribuir?

### Reportar Bugs

Los bugs se rastrean como [GitHub issues](https://github.com/tu-usuario/wazuh-notify/issues). Crea un issue y proporciona la siguiente información:

**Plantilla de Bug Report:**

```markdown
**Descripción del bug**
Una descripción clara y concisa del bug.

**Para Reproducir**
Pasos para reproducir el comportamiento:
1. Ejecutar comando '...'
2. Configurar '....'
3. Ver error

**Comportamiento esperado**
Qué esperabas que sucediera.

**Screenshots**
Si aplica, agrega capturas de pantalla.

**Entorno (completa la siguiente información):**
- SO: [e.g., Ubuntu 22.04]
- Versión de Wazuh: [e.g., 4.7.0]
- Versión del script: [e.g., 1.0.0]
- Configuración: [ntfy/email/ambos]

**Logs relevantes**
```bash
# Logs de Wazuh
sudo tail -50 /var/ossec/logs/ossec.log

# Logs de email (si aplica)
sudo tail -50 /var/log/msmtp.log
```

**Contexto adicional**
Cualquier otra información relevante.
```

### Sugerir Mejoras

Las mejoras también se rastrean como [GitHub issues](https://github.com/tu-usuario/wazuh-notify/issues).

**Plantilla de Feature Request:**

```markdown
**¿Tu solicitud está relacionada con un problema?**
Una descripción clara del problema. Ej. "Siempre me frustra cuando [...]"

**Describe la solución que te gustaría**
Una descripción clara de lo que quieres que suceda.

**Describe alternativas que has considerado**
Otras soluciones o características que has considerado.

**Contexto adicional**
Cualquier otro contexto o screenshots sobre la solicitud.
```

### Pull Requests

1. **Fork** el repositorio
2. **Crea una rama** desde `main`:
   ```bash
   git checkout -b feature/AmazingFeature
   ```
3. **Haz tus cambios** siguiendo la guía de estilo
4. **Añade tests** si aplica
5. **Actualiza documentación** si es necesario
6. **Commit** tus cambios:
   ```bash
   git commit -m 'Add some AmazingFeature'
   ```
7. **Push** a tu rama:
   ```bash
   git push origin feature/AmazingFeature
   ```
8. **Abre un Pull Request**

## Guía de Estilo

### Bash Scripts

```bash
#!/bin/bash
# Breve descripción del script
# Autor: Tu Nombre
# Versión: X.X

# Usar colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Funciones con nombres descriptivos
function_name() {
    # Comentarios explicativos
    local var="value"
    
    # Manejo de errores
    if [ $? -ne 0 ]; then
        log_error "Error message"
        return 1
    fi
    
    log_success "Success message"
}

# Variables en MAYÚSCULAS para configuración
CONFIG_FILE="/path/to/config"
DEBUG_MODE=false

# Variables locales en minúsculas
local_var="value"
```

### Commits

**Formato de mensajes de commit:**

```
<tipo>: <descripción corta>

<descripción detallada opcional>

<footer opcional>
```

**Tipos:**
- `feat`: Nueva característica
- `fix`: Bug fix
- `docs`: Cambios en documentación
- `style`: Formato, punto y coma, etc.
- `refactor`: Refactorización de código
- `test`: Añadir tests
- `chore`: Mantenimiento

**Ejemplos:**

```
feat: agregar soporte para Discord

Implementa integrador para enviar notificaciones a Discord
usando webhooks. Incluye configuración en menú interactivo.

Closes #123
```

```
fix: corregir lectura de JSON en integrador

El integrador leía stdin vacío. Ahora lee correctamente
desde el archivo temporal pasado como argumento $1.

Fixes #45
```

### Documentación

- Usa Markdown para toda la documentación
- Incluye ejemplos de código cuando sea posible
- Mantén el README actualizado
- Documenta todos los parámetros de configuración
- Incluye capturas de pantalla para GUIs

### Código

- **Comentarios**: Código complejo debe tener comentarios explicativos
- **Funciones**: Una función = una responsabilidad
- **Variables**: Nombres descriptivos
- **Error handling**: Siempre manejar casos de error
- **Logging**: Usar las funciones log_info, log_success, log_error

## Estructura del Proyecto

```
wazuh-notify/
├── wazuh-notify-installer.sh    # Script principal de instalación
├── uninstall.sh                 # Script de desinstalación
├── quick-start.sh               # Testing rápido
├── README.md                    # Documentación principal
├── EXAMPLES.md                  # Ejemplos de configuración
├── CONTRIBUTING.md              # Esta guía
├── CHANGELOG.md                 # Historial de cambios
├── LICENSE                      # Licencia MIT
├── .github/
│   ├── ISSUE_TEMPLATE/
│   │   ├── bug_report.md
│   │   └── feature_request.md
│   └── workflows/
│       └── ci.yml              # CI/CD (futuro)
└── docs/
    ├── architecture.md         # Arquitectura del sistema
    ├── api.md                  # API docs (futuro)
    └── troubleshooting.md      # Guía de resolución de problemas
```

## Testing

### Testing Manual

Antes de enviar un PR, asegúrate de probar:

1. **Instalación limpia**:
   ```bash
   # En VM o contenedor limpio
   sudo ./wazuh-notify-installer.sh
   ```

2. **Generación de alertas**:
   ```bash
   # Alerta nivel 7
   sudo apt-get install -y figlet
   
   # Alerta nivel 10
   for i in {1..6}; do
       logger -p auth.info "sshd: Failed password from test"
       sleep 1
   done
   ```

3. **Cambio de configuración**:
   ```bash
   wazuh-notify level
   wazuh-notify status
   ```

4. **Desinstalación**:
   ```bash
   sudo ./uninstall.sh
   ```

### Checklist de Testing

- [ ] Script se ejecuta sin errores en Ubuntu 20.04/22.04
- [ ] Script se ejecuta sin errores en Debian 11/12
- [ ] Instalación detecta Wazuh correctamente
- [ ] Menú interactivo funciona correctamente
- [ ] Configuración ntfy funciona
- [ ] Configuración email funciona (Gmail, Outlook)
- [ ] Notificaciones llegan correctamente
- [ ] Comando `wazuh-notify` funciona
- [ ] Persistencia tras reinicio del servidor
- [ ] Desinstalación limpia todo correctamente
- [ ] Documentación actualizada

### Testing Automatizado (Futuro)

```bash
#!/bin/bash
# tests/integration-test.sh

# Setup
docker run -d --name wazuh-test wazuh/wazuh-manager:latest

# Run installer
docker exec wazuh-test /installer.sh << EOF
s
1
wazuh-test
n
10
EOF

# Generate alert
docker exec wazuh-test logger "Test alert"

# Verify
# ...

# Cleanup
docker rm -f wazuh-test
```

## Proceso de Revisión

### Para Maintainers

Al revisar un PR, verifica:

1. **Funcionalidad**:
   - [ ] El código hace lo que promete
   - [ ] No introduce bugs
   - [ ] Maneja errores apropiadamente

2. **Código**:
   - [ ] Sigue la guía de estilo
   - [ ] Está bien comentado
   - [ ] No tiene código duplicado

3. **Tests**:
   - [ ] Incluye tests si es feature nueva
   - [ ] Los tests existentes pasan
   - [ ] Se probó manualmente

4. **Documentación**:
   - [ ] README actualizado si es necesario
   - [ ] CHANGELOG actualizado
   - [ ] Ejemplos incluidos

5. **Commits**:
   - [ ] Mensajes de commit claros
   - [ ] Commits bien organizados

## Áreas que Necesitan Ayuda

### High Priority

- [ ] Dashboard web para configuración
- [ ] Tests automatizados
- [ ] CI/CD pipeline
- [ ] Soporte para Docker

### Medium Priority

- [ ] Soporte Discord/Telegram
- [ ] API REST
- [ ] Plantillas personalizables
- [ ] Filtros avanzados de alertas

### Low Priority

- [ ] Modo dark en documentación
- [ ] Más proveedores de email
- [ ] Integración con más SIEM
- [ ] Estadísticas de uso

## Desarrollo Local

### Setup

```bash
# Clonar repositorio
git clone https://github.com/tu-usuario/wazuh-notify.git
cd wazuh-notify

# Crear rama de desarrollo
git checkout -b dev/mi-feature

# Editar código
nano wazuh-notify-installer.sh

# Testing en VM
vagrant up  # Si usas Vagrant
# O
docker-compose up -d  # Si usas Docker
```

### Debugging

```bash
# Habilitar modo debug en bash
bash -x wazuh-notify-installer.sh

# Ver logs en tiempo real
sudo tail -f /var/ossec/logs/ossec.log

# Verificar sintaxis
shellcheck wazuh-notify-installer.sh

# Verificar formato
shfmt -d wazuh-notify-installer.sh
```

## Contacto

- **Issues**: https://github.com/tu-usuario/wazuh-notify/issues
- **Discussions**: https://github.com/tu-usuario/wazuh-notify/discussions
- **Email**: tu-email@ejemplo.com

## Reconocimientos

Todos los contribuidores serán reconocidos en:
- README.md
- CHANGELOG.md
- Releases notes

¡Gracias por contribuir! 🎉
