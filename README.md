# Monitor de subdomain takeover

Reescritura de una herramienta propia. Descubre subdominios (Subfinder), busca posibles takeovers (Nuclei) y avisa por Telegram de los hallazgos nuevos.

## Uso
1. Instala `subfinder`, `nuclei`, `curl` y `flock`.
2. `cp .env.example .env`, rellénalo y ejecuta `chmod 600 .env`.
3. Crea `scope.txt` con un dominio autorizado por línea.
4. Ejecuta `./monitor.sh`.

## Ejecución diaria (cron)
    0 9 * * * /ruta/takeover-monitor/monitor.sh >> /ruta/takeover-monitor/monitor.log 2>&1

En WSL, cron solo funciona mientras la distribución está en marcha.

## Antes de reportar
Cada aviso es un posible positivo: comprueba el CNAME y el estado del servicio. No reclames recursos sin permiso del programa.
Respeta el alcance y las reglas sobre pruebas automatizadas.
