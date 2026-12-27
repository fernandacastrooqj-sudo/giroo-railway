#!/bin/bash
set -e
mkdir -p /app/hls
cd /app
dl(){ [ -s "$1" ] || curl -L -o "$1" "$2"; }
dl desenho.mp4 "https://muse.ai/files/1590592750793665/1989009028740208/v7mo661mrbbtonqt8hy7a3na/desenho.mp4"
dl desenho2.mp4 "https://muse.ai/files/1590592750793665/1521142166614758/1mv6d4ad5puz8owscwfud1ox/e6f76d06e6a42c1df490842e630c006ad832e46695592a1c876a681db53550b5.mp4"
dl desenho3.mp4 "https://muse.ai/files/1590592750793665/1022279923830368/vsfz9f3cg9bpkty48vbkp24a/fa07e1d59f714a8e857528067d9e6fcc8af8e775444271aa0aa5f971e0b5e790.mp4"
dl desenho4.mp4 "https://muse.ai/files/1590592750793665/2705766146503713/ihx5862vfzlu7wkm2d25faby/74aa43c62929d1247dcdb5852f40fc702667bcac60a389e0148482434dae23e9.mp4"
dl desenho5.mp4 "https://muse.ai/files/1590592750793665/1135811119444140/pxz4awrxlpktikrifhgowy7q/8f5e8e42304c8a07f1d3e3446149eda21592ea71775632809aca9c6f0e6484a1.mp4"
dl desenho6.mp4 "https://muse.ai/files/1590592750793665/1128548403535892/gkkj6h89hzm2uj219k6y7ger/250f5b1f3329073718df7921d12731e0c6810de518f2d7fbf0f855aae8d3265e.mp4"
dl desenho7.mp4 "https://muse.ai/files/1590592750793665/29637709969255975/wsw8kcywyd2xtp5cfg32qx8t/505c9414c83c9ba1a8eee80c6196d8c8e4fe8302727d40957dda3fee5d75ff65.mp4"
dl vinheta.mp4 "https://muse.ai/files/1590592750793665/1644638800679734/yaredg78pl9ky9diyocjgbab/vinheta-muda.mp4"
dl logo.jpg "https://muse.ai/files/1590592750793665/1629625999201660/dn8ydmbo7at5gncxkq9trbqj/logo-giroo.jpg"
for f in desenho.mp4 desenho2.mp4 desenho3.mp4 desenho4.mp4 desenho5.mp4 desenho6.mp4 desenho7.mp4 vinheta.mp4; do
  [ -s "$f" ] || continue
  h=$(ffprobe -v error -select_streams v:0 -show_entries stream=height -of csv=p=0 "$f")
  if [ "$h" != "360" ]; then
    ffmpeg -y -loglevel error -i "$f" -vf scale=640:360,fps=24000/1001,setsar=1 -c:v libx264 -preset ultrafast -b:v 600k -c:a aac -ac 2 -ar 44100 -b:a 96k "norm-$f" && mv "norm-$f" "$f"
  fi
done
printf "file 'desenho.mp4'\nfile 'vinheta.mp4'\nfile 'desenho2.mp4'\nfile 'vinheta.mp4'\nfile 'desenho3.mp4'\nfile 'vinheta.mp4'\nfile 'desenho4.mp4'\nfile 'vinheta.mp4'\nfile 'desenho5.mp4'\nfile 'vinheta.mp4'\nfile 'desenho6.mp4'\nfile 'vinheta.mp4'\nfile 'desenho7.mp4'\nfile 'vinheta.mp4'\n" > playlist.txt
ffmpeg -re -stream_loop -1 -f concat -safe 0 -i playlist.txt -loop 1 -i logo.jpg -filter_complex "[0:v]scale=640:360,fps=24,setsar=1[base];[1:v]chromakey=0x00FF00:0.15:0.1,scale=120:-1[logo];[base][logo]overlay=W-w-12:12" -af aresample=44100:async=1:first_pts=0,asetpts=N/SR/TB -c:v libx264 -preset ultrafast -b:v 600k -maxrate 600k -bufsize 1200k -c:a aac -ac 2 -b:a 96k -ar 44100 -f hls -hls_time 4 -hls_list_size 6 -hls_flags delete_segments hls/stream.m3u8 &
printf '#EXTM3U\n#EXTINF:-1,Giroo\nhttps://giroo-railway-production.up.railway.app/stream.m3u8\n' > hls/lista.m3u
cd /app/hls
exec python3 -m http.server ${PORT:-8080}
