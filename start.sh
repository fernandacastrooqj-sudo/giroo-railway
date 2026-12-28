#!/bin/bash
# Giroo - subida rapida:
# 1) servidor HTTP + lista/EPG + tela preta tecnica sobem em segundos;
# 2) Magic ep1/ep2 e Kurogane baixam/convertem em background;
# 3) quando prontos, o stream troca sem reiniciar o servidor.
# Sem vinheta na grade. A tela preta e so placeholder tecnico, nao e programacao.
APP="${APP:-/app}"
PORT="${PORT:-8080}"
mkdir -p "$APP/hls/espera" "$APP/hls/grade"
cd "$APP"
log(){ echo "[$(date -u +%H:%M:%S)] $*"; }

# --- logo (embutida, sem download) ---
if [ ! -s "$APP/logo-giroo.png" ]; then
  base64 -d > "$APP/logo-giroo.png" <<'LOGOEOF'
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
QmCC
LOGOEOF
fi

# --- placeholder tecnico: tela preta muda, mesmos parametros da grade ---
if [ ! -s "$APP/espera.mp4" ]; then
  ffmpeg -y -loglevel error \
    -f lavfi -i color=c=black:s=640x360:r=24000/1001:d=5 \
    -f lavfi -i anullsrc=channel_layout=stereo:sample_rate=44100 \
    -shortest -c:v libx264 -profile:v high -preset ultrafast -b:v 250k -maxrate 250k -bufsize 500k -g 48 \
    -pix_fmt yuv420p -c:a aac -ac 2 -ar 44100 -b:a 64k "$APP/espera.mp4"
fi

# --- lista e EPG imediatos ---
# Duracoes iniciais conhecidas (magic1=1500s, kuro=1403s); magic2 e estimativa
# ate a preparacao medir a real e regenerar o EPG exato na troca do stream.
printf '#EXTM3U x-tvg-url="https://giroo-railway-production.up.railway.app/epg.xml"\n#EXTINF:-1 tvg-id="giroo" tvg-name="Giroo",Giroo\nhttps://giroo-railway-production.up.railway.app/stream.m3u8\n' > "$APP/hls/lista.m3u"

gen_epg(){ # $1=arquivo $2=inicio_epoch $3..= "Nome|duracao"
  local out="$1" inicio="$2"; shift 2
  INICIO="$inicio" GRADE="$(printf '%s\n' "$@")" python3 - <<'PYEOF'
import datetime, os
grade=[]
for linha in os.environ["GRADE"].splitlines():
    nome, dur = linha.rsplit("|", 1)
    grade.append((nome, int(dur)))
inicio = datetime.datetime.fromtimestamp(int(os.environ["INICIO"]), datetime.timezone.utc)
def fmt(t): return t.strftime("%Y%m%d%H%M%S +0000")
linhas = ['<?xml version="1.0" encoding="UTF-8"?>', '<tv>',
          '<channel id="giroo"><display-name>Giroo</display-name></channel>']
t = inicio
fim = inicio + datetime.timedelta(days=7)
while t < fim:
    for nome, dur in grade:
        ini = t; t = t + datetime.timedelta(seconds=dur)
        linhas.append(f'<programme start="{fmt(ini)}" stop="{fmt(t)}" channel="giroo"><title lang="pt">{nome}</title></programme>')
linhas.append('</tv>')
open(os.environ["EPG_OUT"], 'w').write("\n".join(linhas))
PYEOF
}
EPG_OUT="$APP/hls/epg.xml" gen_epg "$APP/hls/epg.xml" "$(date +%s)" \
  "Magic Mess Academy - Episodio 1|1500" \
  "Magic Mess Academy - Episodio 2|1500" \
  "Kurogane|1403"

echo espera > "$APP/hls/current"

# --- stream de espera (tela preta) no ar ja ---
ffmpeg -re -stream_loop -1 -i "$APP/espera.mp4" -c copy -f hls \
  -hls_time 2 -hls_list_size 6 -hls_flags delete_segments \
  -start_number "$(date +%s)" \
  -hls_segment_filename "$APP/hls/espera/stream%d.ts" \
  "$APP/hls/espera/stream.m3u8" >/dev/null 2>&1 &
ESPERA_PID=$!
# espera a playlist da espera existir p/ o primeiro play nao tomar 503
for i in $(seq 1 15); do [ -s "$APP/hls/espera/stream.m3u8" ] && break; sleep 1; done
log "canal no ar (espera tecnica), preparando grade em background"

# --- preparacao em background ---
(
  set +e
  dl(){ # $1=url $2=arquivo_original
    [ -s "$2" ] && return 0
    curl -fsSL --connect-timeout 15 --max-time 600 --retry 2 -o "$2.tmp" "$1" && mv "$2.tmp" "$2"
  }
  encode(){ # $1=original $2=saida $3=rotulo
    local tmp="$1" out="$2" label="$3"
    [ -s "$out" ] && return 0
    if ! ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of csv=p=0 "$tmp" | grep -q .; then
      log "AVISO: $label invalido, seguindo sem ele"; return 1
    fi
    if ffprobe -v error -select_streams a:0 -show_entries stream=codec_name -of csv=p=0 "$tmp" | grep -q .; then
      AUDIO_IN=(); AUDIO_MAP=(-map 0:a:0); LOGO_IDX=1
    else
      AUDIO_IN=(-f lavfi -i anullsrc=channel_layout=stereo:sample_rate=44100); AUDIO_MAP=(-map 1:a:0); LOGO_IDX=2
    fi
    log "convertendo $label"
    if ffmpeg -y -loglevel error -i "$tmp" "${AUDIO_IN[@]}" -loop 1 -i "$APP/logo-giroo.png" \
        -filter_complex "[0:v]scale=640:360:force_original_aspect_ratio=decrease,pad=640:360:(ow-iw)/2:(oh-ih)/2,fps=24000/1001,setsar=1,format=yuv420p[base];[base][$LOGO_IDX:v]overlay=W-w-12:12:shortest=1[v]" \
        -map "[v]" "${AUDIO_MAP[@]}" -shortest \
        -c:v libx264 -profile:v high -preset veryfast -b:v 250k -maxrate 250k -bufsize 500k -g 48 \
        -c:a aac -ac 2 -ar 44100 -b:a 64k "$out.tmp.mp4"; then
      mv "$out.tmp.mp4" "$out"; log "$label pronto"
    else
      log "AVISO: conversao de $label falhou, seguindo sem ele"; rm -f "$out.tmp.mp4"; return 1
    fi
  }
  dur(){ ffprobe -v error -show_entries format=duration -of csv=p=0 "$1" | cut -d. -f1; }

  # downloads em paralelo; conversao sequencial (CPU fraca, nao travar o stream)
  dl "${MAGIC1_URL:-https://files.catbox.moe/wkoe4f.mp4}" "$APP/magic1.original.mp4" & P1=$!
  dl "${MAGIC2_URL:-https://files.catbox.moe/g96p33.mp4}" "$APP/magic2.original.mp4" & P2=$!
  dl "${KURO_URL:-https://files.catbox.moe/qcq94h.mp4}"  "$APP/kuro.original.mp4"  & P3=$!

  wait $P1; encode "$APP/magic1.original.mp4" "$APP/magic-mess-academy.mp4"     "Magic Mess Academy Episodio 1"
  wait $P2; encode "$APP/magic2.original.mp4" "$APP/magic-mess-academy-ep2.mp4" "Magic Mess Academy Episodio 2"
  wait $P3; encode "$APP/kuro.original.mp4"   "$APP/kurogane.mp4"               "Kurogane"
  rm -f "$APP"/*.original.mp4

  : > "$APP/playlist.txt"
  GRADE_EPG=()
  if [ -s "$APP/magic-mess-academy.mp4" ]; then
    echo "file '$APP/magic-mess-academy.mp4'" >> "$APP/playlist.txt"
    GRADE_EPG+=("Magic Mess Academy - Episodio 1|$(dur "$APP/magic-mess-academy.mp4")")
  fi
  if [ -s "$APP/magic-mess-academy-ep2.mp4" ]; then
    echo "file '$APP/magic-mess-academy-ep2.mp4'" >> "$APP/playlist.txt"
    GRADE_EPG+=("Magic Mess Academy - Episodio 2|$(dur "$APP/magic-mess-academy-ep2.mp4")")
  fi
  if [ -s "$APP/kurogane.mp4" ]; then
    echo "file '$APP/kurogane.mp4'" >> "$APP/playlist.txt"
    GRADE_EPG+=("Kurogane|$(dur "$APP/kurogane.mp4")")
  fi

  if [ ! -s "$APP/playlist.txt" ]; then
    log "AVISO: nenhum bloco preparou; canal segue na espera tecnica"
    EPG_OUT="$APP/hls/epg.xml.tmp" gen_epg "$APP/hls/epg.xml.tmp" "$(date +%s)" "Giroo|3600" \
      && mv "$APP/hls/epg.xml.tmp" "$APP/hls/epg.xml"
    exit 0
  fi

  log "grade pronta: ${GRADE_EPG[*]}"
  INICIO_GRADE=$(date +%s)
  ffmpeg -re -stream_loop -1 -f concat -safe 0 -i "$APP/playlist.txt" -c copy -f hls \
    -hls_time 4 -hls_list_size 6 -hls_flags delete_segments+discont_start \
    -start_number "$INICIO_GRADE" \
    -hls_segment_filename "$APP/hls/grade/stream%d.ts" \
    "$APP/hls/grade/stream.m3u8" >/dev/null 2>&1 &
  GRADE_PID=$!

  # espera a grade ter segmentos antes de trocar (sem buraco pro player)
  for i in $(seq 1 30); do
    N=$(grep -c '\.ts$' "$APP/hls/grade/stream.m3u8" 2>/dev/null || echo 0)
    [ "$N" -ge 2 ] && break
    sleep 2
  done

  EPG_OUT="$APP/hls/epg.xml.tmp" gen_epg "$APP/hls/epg.xml.tmp" "$INICIO_GRADE" "${GRADE_EPG[@]}" \
    && mv "$APP/hls/epg.xml.tmp" "$APP/hls/epg.xml"
  echo grade > "$APP/hls/current.tmp" && mv "$APP/hls/current.tmp" "$APP/hls/current"
  log "stream trocado para a grade (sem reiniciar servidor)"
  sleep 15
  kill "$ESPERA_PID" 2>/dev/null
  wait "$GRADE_PID"
  # se o ffmpeg da grade cair, reinicia a grade (arquivos ja convertidos)
  while true; do
    log "AVISO: ffmpeg da grade terminou; reiniciando grade em 5s"
    sleep 5
    ffmpeg -re -stream_loop -1 -f concat -safe 0 -i "$APP/playlist.txt" -c copy -f hls \
      -hls_time 4 -hls_list_size 6 -hls_flags delete_segments+discont_start \
      -start_number "$(date +%s)" \
      -hls_segment_filename "$APP/hls/grade/stream%d.ts" \
      "$APP/hls/grade/stream.m3u8" >/dev/null 2>&1
  done
) &

# --- servidor HTTP (sobe ja; /stream.m3u8 segue o ponteiro current) ---
cd "$APP/hls"
exec python3 - <<'PYEOF'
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
    def do_GET(self):
        if self.path.split("?")[0] == "/stream.m3u8":
            try:
                cur = open("current").read().strip()
                body = open(os.path.join(cur, "stream.m3u8"), "rb").read().decode()
            except OSError:
                self.send_response(503)
                self.send_header("Cache-Control", "no-cache")
                self.end_headers()
                self.wfile.write(b"#EXTM3U\n")
                return
            body = "\n".join(
                f"{cur}/{linha}" if linha.endswith(".ts") else linha
                for linha in body.splitlines()) + "\n"
            data = body.encode()
            self.send_response(200)
            self.send_header("Content-Type", "application/vnd.apple.mpegurl")
            self.send_header("Content-Length", str(len(data)))
            self.send_header("Cache-Control", "no-cache")
            self.end_headers()
            self.wfile.write(data)
            return
        super().do_GET()
http.server.ThreadingHTTPServer(("", int(os.environ.get("PORT", "8080"))), H).serve_forever()
PYEOF
