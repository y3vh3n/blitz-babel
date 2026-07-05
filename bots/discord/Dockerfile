FROM golang:1.22-bookworm AS build
WORKDIR /src
COPY go.mod .
RUN go mod download || true
COPY main.go .
RUN go mod tidy && CGO_ENABLED=0 go build -o /discord-bot .

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/*
COPY --from=build /discord-bot /usr/local/bin/discord-bot
ENTRYPOINT ["discord-bot"]
