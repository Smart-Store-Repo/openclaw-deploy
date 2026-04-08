FROM ghcr.io/openclaw/openclaw:latest

USER root

# Install system dependencies for skills
RUN apt-get update -qq && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      gh \
      jq \
      ripgrep \
      ffmpeg \
      python3-pip && \
    pip3 install --break-system-packages yt-dlp && \
    rm -rf /var/lib/apt/lists/*

# Install Node.js-based skill CLIs
RUN npm install -g clawhub @steipete/summarize @anthropic-ai/claude-code

USER node
