# ---------- STAGE 1: build ----------
FROM golang:1.22-alpine AS build

WORKDIR /app

# Кэшируем зависимости (best practice)
COPY go.mod go.sum ./
RUN go mod download

# Копируем остальное
COPY . .

# Статическая сборка (best practice)
RUN CGO_ENABLED=0 GOOS=linux go build -o api ./cmd

# ---------- STAGE 2: runtime ----------
FROM gcr.io/distroless/base-debian12

WORKDIR /app

COPY --from=build /app/api .

# Healthcheck-friendly arguments
EXPOSE 8080

USER nonroot:nonroot

ENTRYPOINT ["./api"]
