FROM node:22-bookworm-slim AS bgutil
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates python3 make g++ && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch 2.0.2 https://github.com/Brainicism/bgutil-ytdlp-pot-provider.git /src
WORKDIR /src/server
RUN npm install && npx tsc && npm prune --omit=dev
FROM python:3.12-slim
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg ca-certificates unzip && rm -rf /var/lib/apt/lists/*
COPY --from=bgutil /usr/local/bin/node /usr/local/bin/node
COPY --from=bgutil /src/server/build /opt/bgutil/build
COPY --from=bgutil /src/server/node_modules /opt/bgutil/node_modules
COPY --from=bgutil /src/server/package.json /opt/bgutil/package.json
RUN pip install --no-cache-dir --pre "yt-dlp[default]" "bgutil-ytdlp-pot-provider==2.0.2"
WORKDIR /app
COPY reza-cutter-server.zip /tmp/
RUN unzip -o /tmp/reza-cutter-server.zip -d /app
CMD ["sh","start.sh"]
