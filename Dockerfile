# Build
FROM rust:1-bookworm AS build
WORKDIR /app
COPY . .
RUN cargo build --release --locked --bin server

# Final image: just the binary
FROM debian:bookworm-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /app/target/release/server /usr/local/bin/server
USER 10001
EXPOSE 3000
CMD ["server"]
