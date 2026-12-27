#!/bin/bash
set -e
mkdir -p /app/hls /data
cd /app
dl(){
  if [ ! -s "/data/$1" ]; then
    curl -fL --retry 3 -o "/data/$1.tmp" "$2"
    mv "/data/$1.tmp" "/data/$1"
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
printf "file '/data/desenho.mp4'\nfile '/data/vinheta.mp4'\nfile '/data/desenho2.mp4'\nfile '/data/vinheta.mp4'\nfile '/data/desenho3.mp4'\nfile '/data/vinheta.mp4'\nfile '/data/desenho4.mp4'\nfile '/data/vinheta.mp4'\nfile '/data/desenho5.mp4'\nfile '/data/vinheta.mp4'\nfile '/data/desenho6a.mp4'\nfile '/data/desenho6b.mp4'\nfile '/data/vinheta.mp4'\nfile '/data/desenho7.mp4'\nfile '/data/vinheta.mp4'\n" > /data/playlist.txt
ffmpeg -re -stream_loop -1 -f concat -safe 0 -i /data/playlist.txt -c copy -f hls -hls_time 4 -hls_list_size 6 -hls_flags delete_segments -hls_segment_filename /app/hls/stream%d.ts /app/hls/stream.m3u8 &
printf '#EXTM3U\n#EXTINF:-1,Giroo\nhttps://giroo-railway-production.up.railway.app/stream.m3u8\n' > /app/hls/lista.m3u
cd /app/hls
exec python3 -m http.server ${PORT:-8080}
