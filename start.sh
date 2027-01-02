#!/bin/bash
set -e
mkdir -p /app/hls
cd /app
# --- Blocos do Matheus via Catbox (link permanente) ---
# Se baixar/normalizar falhar, o canal segue sem aquele bloco.
prep_catbox(){
  local url="$1" out="$2" label="$3" tmp="/app/${out}.original.tmp"
  if [ -s "/app/$out" ]; then return 0; fi
  # Cache persistente (Railway Volume em /data, se existir):
  # convertido guardado la e reutilizado sem baixar/converter de novo.
  # Nome inclui hash da URL: se o link mudar, nao pega cache velho.
  local cache=""
  if [ -d /data ] && mkdir -p /data/giroo-cache 2>/dev/null && [ -w /data/giroo-cache ]; then
    local hash
    hash=$(printf '%s' "$url" | sha256sum | cut -c1-12)
    cache="/data/giroo-cache/${out%.mp4}-${hash}-logoembaixo.mp4"
    if [ -s "$cache" ]; then
      if ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of csv=p=0 "$cache" | grep -q .; then
        echo "cache: $label reutilizado de $cache (sem baixar/converter)"
        ln -f "$cache" "/app/$out" 2>/dev/null || cp "$cache" "/app/$out"
        return 0
      fi
      echo "AVISO: cache de $label invalido, removendo e refazendo"
      rm -f "$cache"
    fi
  fi
  if curl -fL --connect-timeout 15 --max-time 300 --retry 2 -o "$tmp" "$url" \
     && ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of csv=p=0 "$tmp" | grep -q .; then
    # Logo nova (contorno branco transparente) vem no repo: logo-giroo.png
    if ffprobe -v error -select_streams a:0 -show_entries stream=codec_name -of csv=p=0 "$tmp" | grep -q .; then
      AUDIO_IN=(); AUDIO_MAP=(-map 0:a:0); LOGO_IDX=1
    else
      AUDIO_IN=(-f lavfi -i anullsrc=channel_layout=stereo:sample_rate=44100); AUDIO_MAP=(-map 1:a:0); LOGO_IDX=2
    fi
    if ffmpeg -y -loglevel error -i "$tmp" "${AUDIO_IN[@]}" -loop 1 -i /app/logo-giroo.png \
        -filter_complex "[0:v]scale=640:360:force_original_aspect_ratio=decrease,pad=640:360:(ow-iw)/2:(oh-ih)/2,fps=24000/1001,setsar=1,format=yuv420p[base];[$LOGO_IDX:v]scale=140:-1,format=rgba,colorchannelmixer=aa=0.9[logo];[base][logo]overlay=W-w-12:H-h-10:shortest=1[v]" \
        -map "[v]" "${AUDIO_MAP[@]}" -shortest \
        -c:v libx264 -profile:v high -preset veryfast -b:v 250k -maxrate 250k -bufsize 500k -g 48 \
        -c:a aac -ac 2 -ar 44100 -b:a 64k "/app/${out}.tmp.mp4"; then
      mv "/app/${out}.tmp.mp4" "/app/$out"
      if [ -n "$cache" ]; then
        if cp "/app/$out" "${cache}.tmp" 2>/dev/null && mv "${cache}.tmp" "$cache"; then
          echo "cache: $label guardado em $cache"
        else
          echo "AVISO: nao consegui guardar cache de $label em /data"
          rm -f "${cache}.tmp"
        fi
      fi
    else
      echo "AVISO: normalizacao de $label falhou, seguindo sem ele"
      rm -f "/app/${out}.tmp.mp4"
    fi
  else
    echo "AVISO: download de $label falhou, seguindo sem ele"
  fi
  rm -f "$tmp"
  return 0
}
# --- Grade facil: nome e link vem do grade.txt (editar no GitHub) ---
# Uma linha por bloco:  Nome no EPG | link do video
# Trocar so o nome nao baixa o video de novo: o arquivo interno
# depende do link, nao do nome. Os 6 blocos atuais mantem os
# nomes de arquivo antigos p/ aproveitar o cache em /data.
arquivo_do_bloco(){
  case "$1" in
    "https://files.catbox.moe/wkoe4f.mp4") echo "magic-mess-academy.mp4" ;;
    "https://files.catbox.moe/g96p33.mp4") echo "magic-mess-academy-ep2.mp4" ;;
    "https://files.catbox.moe/qcq94h.mp4") echo "kurogane.mp4" ;;
    "https://files.catbox.moe/qe6s9p.mp4") echo "kurogane-ep2.mp4" ;;
    "https://files.catbox.moe/9l8he3.mp4") echo "kurogane-ep3.mp4" ;;
    "https://drive.usercontent.google.com/download?id=1t6Hn-nc2sDeGCihXR9JvQvZgYG2YpFb3&export=download&confirm=t") echo "armadilha-desejo-t1e1.mp4" ;;
    *) echo "bloco-$(printf '%s' "$1" | sha256sum | cut -c1-12).mp4" ;;
  esac
}
aparar(){
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}
dur(){
  ffprobe -v error -show_entries format=duration -of csv=p=0 "$1" | cut -d. -f1
}

GRADE_TXT="${GRADE_TXT:-/app/grade.txt}"
# Se o grade.txt nao vier junto (publicacao incompleta), usa a
# grade atual embutida p/ o canal nao ficar sem nada.
if [ ! -s "$GRADE_TXT" ]; then
  echo "AVISO: grade.txt nao encontrado, usando grade embutida"
  GRADE_TXT=/app/grade-embutida.txt
  cat > "$GRADE_TXT" <<'GRADEEOF'
Magic Mess Academy - Episodio 1 | https://files.catbox.moe/wkoe4f.mp4
Magic Mess Academy - Episodio 2 | https://files.catbox.moe/g96p33.mp4
黒鉄：最後の契約 | https://files.catbox.moe/qcq94h.mp4
黒鉄：最後の契約 - Episódio 2 | https://files.catbox.moe/qe6s9p.mp4
黒鉄：最後の契約 - Episódio 3 | https://files.catbox.moe/9l8he3.mp4
Uma Armadilha Chamada Desejo - T1 E1 | https://drive.usercontent.google.com/download?id=1t6Hn-nc2sDeGCihXR9JvQvZgYG2YpFb3&export=download&confirm=t
GRADEEOF
fi

NOMES=(); ARQUIVOS=(); DURACOES=()
while IFS= read -r linha || [ -n "$linha" ]; do
  linha="${linha%$'\r'}"
  linha_aparada="$(aparar "$linha")"
  case "$linha_aparada" in ""|'#'*) continue ;; esac
  case "$linha" in
    *'|'*) ;;
    *) echo "AVISO: linha da grade sem | , ignorando: $linha"; continue ;;
  esac
  nome="$(aparar "${linha%|*}")"
  url="$(aparar "${linha##*|}")"
  case "$url" in
    http://*|https://*) ;;
    *) echo "AVISO: link invalido na grade p/ '$nome', ignorando"; continue ;;
  esac
  if [ -z "$nome" ]; then nome="Giroo"; fi
  out="$(arquivo_do_bloco "$url")"
  prep_catbox "$url" "$out" "$nome"
  if [ -s "/app/$out" ]; then
    NOMES+=("$nome")
    ARQUIVOS+=("$out")
    DURACOES+=("$(dur "/app/$out")")
  else
    echo "AVISO: bloco '$nome' nao entrou (download/conversao falhou)"
  fi
done < "$GRADE_TXT"

echo "grade: ${#ARQUIVOS[@]} bloco(s) no ar"
for i in "${!ARQUIVOS[@]}"; do
  echo "grade: $((i+1)). ${NOMES[$i]} (${DURACOES[$i]}s)"
done

# sem nenhum bloco nao ha grade: sai p/ Railway reiniciar e tentar de novo
if [ "${#ARQUIVOS[@]}" -eq 0 ]; then
  echo "ERRO: nenhum bloco baixou, reiniciando para tentar de novo"
  exit 1
fi

: > /app/playlist.txt
: > /app/grade-epg.tsv
for i in "${!ARQUIVOS[@]}"; do
  echo "file '/app/${ARQUIVOS[$i]}'" >> /app/playlist.txt
  printf '%s\t%s\n' "${NOMES[$i]//$'\t'/ }" "${DURACOES[$i]}" >> /app/grade-epg.tsv
done

python3 - <<'PYEOF2'
import datetime
from xml.sax.saxutils import escape
grade=[]
for linha in open('/app/grade-epg.tsv', encoding='utf-8'):
    nome, dur = linha.rstrip('\n').rsplit('\t', 1)
    grade.append((nome, int(dur)))
inicio=datetime.datetime.now(datetime.timezone.utc)
def fmt(t): return t.strftime("%Y%m%d%H%M%S +0000")
linhas=['<?xml version="1.0" encoding="UTF-8"?>','<tv>','<channel id="giroo"><display-name>Giroo</display-name></channel>']
t=inicio
fim=inicio+datetime.timedelta(days=7)
while t<fim:
    for nome,dur in grade:
        ini=t; t=t+datetime.timedelta(seconds=dur)
        linhas.append(f'<programme start="{fmt(ini)}" stop="{fmt(t)}" channel="giroo"><title lang="pt">{escape(nome)}</title></programme>')
linhas.append('</tv>')
open('/app/hls/epg.xml','w',encoding='utf-8').write("\n".join(linhas))
PYEOF2
ffmpeg -re -stream_loop -1 -f concat -safe 0 -i /app/playlist.txt -c copy -f hls -hls_time 4 -hls_list_size 6 -hls_flags delete_segments -hls_segment_filename /app/hls/stream%d.ts /app/hls/stream.m3u8 &
cp -f /app/logo-giroo.png /app/hls/logo.png 2>/dev/null || true
printf '#EXTM3U x-tvg-url="https://giroo-railway-production.up.railway.app/epg.xml"\n#EXTINF:-1 tvg-id="giroo" tvg-name="Giroo" tvg-logo="https://giroo-railway-production.up.railway.app/logo.png",Giroo\nhttps://giroo-railway-production.up.railway.app/stream.m3u8\n' > /app/hls/lista.m3u
cd /app/hls
exec python3 - <<'PYEOF3'
import http.server, os
class H(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, HEAD, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "*")
        super().end_headers()
    def do_OPTIONS(self):
        self.send_response(204)
        self.end_headers()
http.server.ThreadingHTTPServer(("", int(os.environ.get("PORT", "8080"))), H).serve_forever()
PYEOF3
