#!/usr/bin/env bash
# Weather for Moga, Punjab, India.
# Primary source: Open-Meteo. Fallback: wttr.in. Last good payload is cached.
set -u
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
. "$DIR/lib.sh"

CITY="Moga, Punjab, India"
LAT="30.8165"
LON="75.1717"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/waybar"
CACHE="$CACHE_DIR/weather.json"
mkdir -p "$CACHE_DIR" 2>/dev/null || true

TEMP="" FEELS="" HUM="" WIND="" TMAX="" TMIN="" POP="" DESC="" ICON="" CLASS="" ISDAY="1"

wmo_text() {
  case "$1" in
    0) echo "Clear sky" ;;
    1) echo "Mainly clear" ;;
    2) echo "Partly cloudy" ;;
    3) echo "Overcast" ;;
    45|48) echo "Fog" ;;
    51) echo "Light drizzle" ;;
    53) echo "Drizzle" ;;
    55) echo "Dense drizzle" ;;
    56|57) echo "Freezing drizzle" ;;
    61) echo "Light rain" ;;
    63) echo "Rain" ;;
    65) echo "Heavy rain" ;;
    66|67) echo "Freezing rain" ;;
    71) echo "Light snow" ;;
    73) echo "Snow" ;;
    75) echo "Heavy snow" ;;
    77) echo "Snow grains" ;;
    80) echo "Light rain showers" ;;
    81) echo "Rain showers" ;;
    82) echo "Violent rain showers" ;;
    85) echo "Light snow showers" ;;
    86) echo "Snow showers" ;;
    95) echo "Thunderstorm" ;;
    96|99) echo "Thunderstorm with hail" ;;
    *) echo "Unknown conditions" ;;
  esac
}

wmo_icon() {
  case "$1" in
    0) if [ "${ISDAY:-1}" = "1" ]; then printf '%s' $'\uE30D'; else printf '%s' $'\uE32B'; fi ;;
    1|2) printf '%s' $'\uE312' ;;
    3) printf '%s' $'\uE312' ;;
    45|48) printf '%s' $'\uE313' ;;
    51|53|55|56|57) printf '%s' $'\uE318' ;;
    61|63|65|66|67) printf '%s' $'\uE318' ;;
    71|73|75|77|85|86) printf '%s' $'\uE31A' ;;
    80|81|82) printf '%s' $'\uE319' ;;
    95|96|99) printf '%s' $'\uE31D' ;;
    *) printf '%s' $'\uE312' ;;
  esac
}

wmo_class() {
  case "$1" in
    0|1) echo "clear" ;;
    2|3) echo "cloudy" ;;
    45|48) echo "fog" ;;
    51|53|55|56|57|61|63|65|66|67|80|81|82) echo "rain" ;;
    71|73|75|77|85|86) echo "snow" ;;
    95|96|99) echo "storm" ;;
    *) echo "cloudy" ;;
  esac
}

wwo_icon() {
  case "$1" in
    113) printf '%s' $'\uE30D' ;;
    116|119|122) printf '%s' $'\uE312' ;;
    143|248|260) printf '%s' $'\uE313' ;;
    176|185|263|266|281|284|293|296|299|302|305|308|311|314|353|356|359) printf '%s' $'\uE318' ;;
    179|182|227|230|317|320|323|326|329|332|335|338|350|362|365|368|371|374|377|392|395) printf '%s' $'\uE31A' ;;
    200|386|389) printf '%s' $'\uE31D' ;;
    *) printf '%s' $'\uE312' ;;
  esac
}

wwo_class() {
  case "$1" in
    113|116) echo "clear" ;;
    119|122) echo "cloudy" ;;
    143|248|260) echo "fog" ;;
    176|185|263|266|281|284|293|296|299|302|305|308|311|314|353|356|359) echo "rain" ;;
    179|182|227|230|317|320|323|326|329|332|335|338|350|362|365|368|371|374|377|392|395) echo "snow" ;;
    200|386|389) echo "storm" ;;
    *) echo "cloudy" ;;
  esac
}

fetch_open_meteo() {
  local url raw
  url="https://api.open-meteo.com/v1/forecast?latitude=${LAT}&longitude=${LON}&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,wind_speed_10m&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max&timezone=Asia%2FKolkata&forecast_days=1"
  raw="$(curl -fsSL --connect-timeout 5 --max-time 12 "$url" 2>/dev/null)" || return 1
  command -v jq >/dev/null 2>&1 || return 1

  TEMP="$(printf '%s' "$raw" | jq -r '.current.temperature_2m // empty' 2>/dev/null)"
  [ -n "${TEMP:-}" ] || return 1

  FEELS="$(printf '%s' "$raw" | jq -r '.current.apparent_temperature // empty' 2>/dev/null)"
  HUM="$(printf '%s' "$raw" | jq -r '.current.relative_humidity_2m // empty' 2>/dev/null)"
  WIND="$(printf '%s' "$raw" | jq -r '.current.wind_speed_10m // empty' 2>/dev/null)"
  ISDAY="$(printf '%s' "$raw" | jq -r '.current.is_day // 1' 2>/dev/null)"
  local code
  code="$(printf '%s' "$raw" | jq -r '.current.weather_code // 0' 2>/dev/null)"
  TMAX="$(printf '%s' "$raw" | jq -r '.daily.temperature_2m_max[0] // empty' 2>/dev/null)"
  TMIN="$(printf '%s' "$raw" | jq -r '.daily.temperature_2m_min[0] // empty' 2>/dev/null)"
  POP="$(printf '%s' "$raw" | jq -r '.daily.precipitation_probability_max[0] // empty' 2>/dev/null)"
  DESC="$(wmo_text "$code")"
  ICON="$(wmo_icon "$code")"
  CLASS="$(wmo_class "$code")"
  return 0
}

fetch_wttr() {
  local url raw code
  url="https://wttr.in/Moga?format=j1"
  raw="$(curl -fsSL --connect-timeout 5 --max-time 12 "$url" 2>/dev/null)" || return 1
  command -v jq >/dev/null 2>&1 || return 1

  TEMP="$(printf '%s' "$raw" | jq -r '.current_condition[0].temp_C // empty' 2>/dev/null)"
  [ -n "${TEMP:-}" ] || return 1

  FEELS="$(printf '%s' "$raw" | jq -r '.current_condition[0].FeelsLikeC // empty' 2>/dev/null)"
  HUM="$(printf '%s' "$raw" | jq -r '.current_condition[0].humidity // empty' 2>/dev/null)"
  WIND="$(printf '%s' "$raw" | jq -r '.current_condition[0].windspeedKmph // empty' 2>/dev/null)"
  DESC="$(printf '%s' "$raw" | jq -r '.current_condition[0].weatherDesc[0].value // "Unknown conditions"' 2>/dev/null)"
  TMAX="$(printf '%s' "$raw" | jq -r '.weather[0].maxtempC // empty' 2>/dev/null)"
  TMIN="$(printf '%s' "$raw" | jq -r '.weather[0].mintempC // empty' 2>/dev/null)"
  POP="$(printf '%s' "$raw" | jq -r '.weather[0].hourly[4].chanceofrain // empty' 2>/dev/null)"
  code="$(printf '%s' "$raw" | jq -r '.current_condition[0].weatherCode // empty' 2>/dev/null)"
  ICON="$(wwo_icon "$code")"
  CLASS="$(wwo_class "$code")"
  return 0
}

round0() { [ -n "${1:-}" ] && printf '%.0f' "$1" 2>/dev/null || true; }

if fetch_open_meteo; then
  :
elif fetch_wttr; then
  :
else
  if [ -s "$CACHE" ]; then
    cat "$CACHE"
  else
    json_out --text "" --tooltip "Weather unavailable for $CITY.\nCheck the network connection and try again."
  fi
  exit 0
fi

TEMP_R="$(round0 "$TEMP")"
FEELS_R="$(round0 "$FEELS")"
TMAX_R="$(round0 "$TMAX")"
TMIN_R="$(round0 "$TMIN")"
[ -n "$TEMP_R" ] || { json_empty; exit 0; }

text="$ICON ${TEMP_R}°C"

tooltip="<b>$CITY</b>"
tooltip+=$'\n'"$DESC"
line="${TEMP_R}°C"
[ -n "$FEELS_R" ] && line+=" · feels like ${FEELS_R}°C"
tooltip+=$'\n'"$line"
if [ -n "$TMAX_R" ] && [ -n "$TMIN_R" ]; then
  tooltip+=$'\n'"High ${TMAX_R}° / Low ${TMIN_R}°"
fi
if [ -n "${HUM:-}" ] || [ -n "${WIND:-}" ]; then
  parts=""
  [ -n "${HUM:-}" ]  && parts+="Humidity ${HUM}%"
  [ -n "${WIND:-}" ] && { [ -n "$parts" ] && parts+=" · "; parts+="Wind ${WIND} km/h"; }
  tooltip+=$'\n'"$parts"
fi
[ -n "${POP:-}" ] && tooltip+=$'\n'"Rain chance ${POP}%"
tooltip+=$'\n'"Updated $(date '+%H:%M')"

payload="$(json_out --text "$text" --tooltip "$tooltip" --class "$CLASS" --percentage "$TEMP_R")"
printf '%s\n' "$payload" > "$CACHE" 2>/dev/null || true
printf '%s\n' "$payload"
