# Multi-stage build for a small final image

# 1) Build stage
FROM golang:1.27.5-alpine AS builder
WORKDIR /app

# For HTTPS requests inside the app
RUN apk add --no-cache ca-certificates

# Cache deps
COPY go.mod ./
RUN go mod download

# Copy source
COPY . .

# Build static binary
ENV CGO_ENABLED=0
RUN go build -o /server .

# 2) Run stage
FROM gcr.io/distroless/static-debian13
WORKDIR /app

# Copy binary and static files
COPY --from=builder /server /app/server
COPY public /app/public

ENV PORT=8080
EXPOSE 8080

CMD ["./server"]


