#!/usr/bin/env bash
# Clima actual (y pronóstico opcional) de una ciudad, vía Open-Meteo. Sin API key.
# Uso: clima.sh ["Ciudad, Región"] [--pronostico]
set -euo pipefail

CIUDAD="Bello, Antioquia"
PRONOSTICO=0
for arg in "$@"; do
  case "$arg" in
    --pronostico|-p) PRONOSTICO=1 ;;
    *) CIUDAD="$arg" ;;
  esac
done

# Geocodificación: se toma solo el primer término (antes de la coma) porque la API
# de Open-Meteo no acepta "Ciudad, Región" como una sola cadena.
NOMBRE="${CIUDAD%%,*}"
GEO=$(curl -s --max-time 15 --get \
  --data-urlencode "name=$NOMBRE" \
  'https://geocoding-api.open-meteo.com/v1/search?count=1&language=es&format=json')

LAT=$(printf '%s' "$GEO" | grep -o '"latitude":[-0-9.]*'  | head -1 | cut -d: -f2)
LON=$(printf '%s' "$GEO" | grep -o '"longitude":[-0-9.]*' | head -1 | cut -d: -f2)

if [ -z "${LAT:-}" ] || [ -z "${LON:-}" ]; then
  echo "No se pudo geocodificar '$CIUDAD' (¿sin red, o nombre desconocido?)" >&2
  exit 1
fi

CAMPOS='temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code'
URL="https://api.open-meteo.com/v1/forecast?latitude=$LAT&longitude=$LON&current=$CAMPOS&timezone=auto"
[ "$PRONOSTICO" -eq 1 ] && URL="$URL&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max&forecast_days=3"

echo "== $CIUDAD ($LAT, $LON) =="
curl -s --max-time 15 "$URL"
echo
