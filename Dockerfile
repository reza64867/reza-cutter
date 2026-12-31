FROM python:3.12-slim
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg nodejs unzip ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY reza-cutter-server.zip .
RUN unzip -o reza-cutter-server.zip -d /app/extracted && mkdir -p /app/server && APPDIR=$(dirname $(find /app/extracted -name app.py | head -n 1)) && cp -a "$APPDIR"/. /app/server/ && pip install --no-cache-dir yt-dlp && if [ -f /app/server/requirements.txt ]; then pip install --no-cache-dir -r /app/server/requirements.txt; fi
WORKDIR /app/server
ENV PORT=10000
CMD ["python", "app.py"]
