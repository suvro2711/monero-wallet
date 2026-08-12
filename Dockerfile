FROM python:3.11-slim

WORKDIR /app

RUN apt-get update
RUN apt-get install -y wget tar bzip2 procps
RUN rm -rf /var/lib/apt/lists/*

# install monero cli
RUN wget https://downloads.getmonero.org/cli/linux64 -O monero-linux-x64.tar.bz2 \
    && tar -xvf monero-linux-x64.tar.bz2 -C /app \
    && rm monero-linux-x64.tar.bz2
ENV PATH="/app/monero-x86_64-linux-gnu-v0.18.4.5:$PATH"

COPY src/ ./src/
COPY backend/ ./backend/
COPY shortcuts.sh /usr/local/bin/shortcuts.sh

# Install backend requirements
RUN pip install --no-cache-dir -r backend/requirements.txt

RUN chmod +x /usr/local/bin/shortcuts.sh || true \
    && echo "source /usr/local/bin/shortcuts.sh" >> /root/.bashrc

# Expose ports
EXPOSE 8000 28080 28081 18083

# Create mount points for volumes
RUN mkdir -p /wallet_data_testnet /backend

# Define volumes to be mounted
VOLUME ["/wallet_data_testnet", "/backend"]

# Default command (can be changed as needed)
CMD ["python", "src/main.py"]