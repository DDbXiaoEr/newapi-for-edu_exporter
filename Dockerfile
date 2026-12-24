FROM debian:11

ARG TARGETARCH=amd64

WORKDIR /app

COPY bin/newapi-exporter-linux-${TARGETARCH} /app/newapi-exporter

EXPOSE 9090

ENTRYPOINT ["/app/newapi-exporter"]
CMD ["-config", "/app/config.yaml", "-serve", "0.0.0.0:9090"]
