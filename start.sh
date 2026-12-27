#!/bin/bash
set -e
mkdir -p /app/hls /data
cd /app
dl(){
  if [ ! -s "/app/$1" ]; then
    curl -fL --retry 3 -o "/app/$1.tmp" "$2"
    mv "/app/$1.tmp" "/app/$1"
  fi
}
dl desenho.mp4 "https://muse.ai/files/1590592750793665/1225168293272291/a7vxh4g90tu9go91py2anc3v/desenho.mp4"
dl desenho2.mp4 "https://muse.ai/files/1590592750793665/4871712693059897/c1669zqheetoqi1aab9dg8u3/desenho2.mp4"
dl desenho3.mp4 "https://muse.ai/files/1590592750793665/1707942357538904/rek84gfhh37dvp2r3wb3w3zn/desenho3.mp4"
dl desenho4.mp4 "https://muse.ai/files/1590592750793665/2474823766385235/g3wzujiq24q7e30ojvn85it3/desenho4.mp4"
dl desenho5.mp4 "https://muse.ai/files/1590592750793665/2493873771380164/p7gdhn49pyndt8ev4r0n21z1/desenho5.mp4"
dl desenho6a.mp4 "https://muse.ai/files/1590592750793665/1722230892963333/buv7eteysndqm600r8yiz30r/desenho6a.mp4"
dl desenho6b.mp4 "https://muse.ai/files/1590592750793665/1196578832947464/18d6sv7m5c0xuu0dlzzhuqkd/desenho6b.mp4"
dl desenho7.mp4 "https://muse.ai/files/1590592750793665/2077231646986744/hehb6gtlzwjzri3rfw7eyxgy/desenho7.mp4"
dl vinheta.mp4 "https://muse.ai/files/1590592750793665/1941044657063561/fiqfhv1r83p52vmu6c9rp774/vinheta.mp4"
printf "file '/app/desenho.mp4'\nfile '/app/vinheta.mp4'\nfile '/app/desenho2.mp4'\nfile '/app/vinheta.mp4'\nfile '/app/desenho3.mp4'\nfile '/app/vinheta.mp4'\nfile '/app/desenho4.mp4'\nfile '/app/vinheta.mp4'\nfile '/app/desenho5.mp4'\nfile '/app/vinheta.mp4'\nfile '/app/desenho6a.mp4'\nfile '/app/desenho6b.mp4'\nfile '/app/vinheta.mp4'\nfile '/app/desenho7.mp4'\nfile '/app/vinheta.mp4'\n" > /app/playlist.txt
python3 - <<'PYEOF'
import datetime
grade=[("Violet Evergarden - Episodio 1",1469),("Violet Evergarden - Episodio 2",1462),("Violet Evergarden - Episodio 3",1453),("Spy x Family",1450),("Spy x Family",1450),("Miraculous",2988),("Especial Giroo",1597)]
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
