# Stage 1: Build
FROM golang:1.23-alpine AS builder

WORKDIR /app

# Install dependencies
RUN apk add --no-cache git

# Copy go mod files first (layer caching)
COPY go.mod go.sum ./
RUN go mod download

# Copy source
COPY . .

# Build the API binary
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-w -s" -o /bin/api ./cmd/api

# Stage 2: Production image
FROM alpine:3.20

WORKDIR /app

# Add CA certs for HTTPS outbound calls
RUN apk add --no-cache ca-certificates tzdata

COPY --from=builder /bin/api .

EXPOSE 8080

CMD ["./api"]
