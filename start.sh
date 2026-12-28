#!/bin/bash
set -e
mkdir -p /app/hls
cd /app
dl(){
  if [ ! -s "/app/$1" ]; then
    curl -fL --retry 3 -o "/app/$1.tmp" "$2"
    mv "/app/$1.tmp" "/app/$1"
  fi
}
dl steamboat-willie.mp4 "https://muse.ai/files/1590592750793665/1962091724776865/wwdtm6t55r1f7vniwebb7y7n/steamboat-willie.mp4"
dl vinheta.mp4 "https://muse.ai/files/1590592750793665/1203657415528254/vmhczraj9wrhynagw74k1s2g/vinheta.mp4"
printf "file '/app/steamboat-willie.mp4'
file '/app/vinheta.mp4'
" > /app/playlist.txt
python3 - <<'PYEOF'
import datetime
grade=[("Steamboat Willie (1928) - dominio publico",467)]
vinheta=5
inicio=datetime.datetime.now(datetime.timezone.utc)
def fmt(t): return t.strftime("%Y%m%d%H%M%S +0000")
linhas=['<?xml version="1.0" encoding="UTF-8"?>','<tv>','<channel id="giroo"><display-name>Giroo</display-name></channel>']
t=inicio
fim=inicio+datetime.timedelta(days=7)
while t<fim:
    for nome,dur in grade:
        ini=t; t=t+datetime.timedelta(seconds=dur+vinheta)
        linhas.append(f'<programme start="{fmt(ini)}" stop="{fmt(t)}" channel="giroo"><title lang="pt">{nome}</title></programme>')
linhas.append('</tv>')
open('/app/hls/epg.xml','w').write("\n".join(linhas))
PYEOF
ffmpeg -re -stream_loop -1 -f concat -safe 0 -i /app/playlist.txt -c copy -f hls -hls_time 4 -hls_list_size 6 -hls_flags delete_segments -hls_segment_filename /app/hls/stream%d.ts /app/hls/stream.m3u8 &
printf '#EXTM3U x-tvg-url="https://giroo-railway-production.up.railway.app/epg.xml"\n#EXTINF:-1 tvg-id="giroo" tvg-name="Giroo",Giroo\nhttps://giroo-railway-production.up.railway.app/stream.m3u8\n' > /app/hls/lista.m3u
cd /app/hls
exec python3 -m http.server ${PORT:-8080}
