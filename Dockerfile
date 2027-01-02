FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y ffmpeg curl python3 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY start.sh grade.txt logo-giroo.png ./
RUN chmod +x start.sh
CMD ["bash","start.sh"]
