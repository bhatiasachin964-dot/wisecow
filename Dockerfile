FROM debian:bookworm-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends fortune-mod fortunes-min cowsay netcat-openbsd \
 && rm -rf /var/lib/apt/lists/*
# fortune and cowsay are installed in /usr/games
ENV PATH="/usr/games:${PATH}"
RUN useradd --uid 10001 --create-home wisecow
WORKDIR /app
COPY --chown=10001:10001 wisecow.sh .
RUN sed -i 's/\r$//' wisecow.sh && chmod +x wisecow.sh && chown 10001:10001 /app
USER 10001
EXPOSE 4499
CMD ["./wisecow.sh"]
