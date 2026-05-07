FROM debian:bookworm AS builder

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    ca-certificates \
    git \
    build-essential \
    zlib1g-dev \
    perl && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp
RUN git clone --depth 1 https://github.com/BenLangmead/bowtie.git
WORKDIR /tmp/bowtie
RUN make -j"$(nproc)"

FROM debian:bookworm-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    ca-certificates \
    libstdc++6 \
    zlib1g \
    perl && \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /tmp/bowtie/bowtie /usr/local/bin/
COPY --from=builder /tmp/bowtie/bowtie-* /usr/local/bin/

WORKDIR /data
ENTRYPOINT ["/usr/local/bin/bowtie"]
CMD ["--help"]
