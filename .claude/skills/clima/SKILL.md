---
name: clima
description: Consulta el clima actual (temperatura, sensación térmica, humedad, viento, condición) y el pronóstico de una ciudad usando APIs públicas sin API key, desde la terminal. Úsala cuando el usuario pida el clima, la temperatura, el pronóstico o el tiempo de cualquier lugar — por ejemplo "¿qué temperatura hace en Bello?", "clima de Medellín", "pronóstico para mañana en Bogotá".
---

# Clima

Obtiene datos meteorológicos con `curl` desde el shell local. No requiere API key ni registro.

## Uso rápido

```bash
.claude/skills/clima/clima.sh "Bello, Antioquia"      # clima actual
.claude/skills/clima/clima.sh "Medellín" --pronostico  # + pronóstico 3 días
```

Sin argumento usa `Bello, Antioquia` por defecto.

## Fuentes

Se usan dos APIs porque tienen frescuras distintas:

- **Open-Meteo** (`api.open-meteo.com`) — fuente principal. Actualiza cada ~15 min, devuelve JSON, permite pedir campos exactos. Necesita lat/lon, que se resuelven con su API de geocodificación.
- **wttr.in** — respaldo de una línea, legible por humanos, soporta `lang=es`. Cachea por ~1 hora, así que **no sirve para muestreos frecuentes**: dos consultas seguidas devuelven el mismo dato.

## Recetas directas

Clima actual por nombre de ciudad (una línea, en español):

```bash
curl -s --max-time 15 'https://wttr.in/Bello,Antioquia?format=%l:+%t+%f+%h+%C&lang=es'
# Bello,Antioquia: +28°C +27°C 35% Soleado
#                  temp  sensación humedad condición
```

Geocodificar una ciudad a lat/lon:

```bash
curl -s 'https://geocoding-api.open-meteo.com/v1/search?name=Bello&count=1&language=es&format=json'
```

Clima actual con Open-Meteo (JSON, dato de los últimos 15 min):

```bash
curl -s 'https://api.open-meteo.com/v1/forecast?latitude=6.34&longitude=-75.56&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code&timezone=America/Bogota'
```

Pronóstico diario (máx/mín y probabilidad de lluvia):

```bash
curl -s 'https://api.open-meteo.com/v1/forecast?latitude=6.34&longitude=-75.56&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max&forecast_days=3&timezone=America/Bogota'
```

## Cómo reportar el resultado

Responde en español, con unidades métricas (°C, km/h, %), e incluye la hora local de la observación. Si el usuario pide lecturas repetidas, avísale que espaciarlas menos de ~15 min no aporta datos nuevos: la estación no reporta más seguido.

## Notas

- Sin red (offline o sandbox sin salida), `curl` falla; dilo explícitamente en vez de inventar un valor.
- Coordenadas de referencia: Bello 6.34, -75.56 · Medellín 6.25, -75.56 · Bogotá 4.61, -74.08.
- Los `weather_code` de Open-Meteo siguen la tabla WMO (0 despejado, 1-3 nublado parcial, 45/48 niebla, 51-67 llovizna/lluvia, 80-82 chubascos, 95-99 tormenta).
