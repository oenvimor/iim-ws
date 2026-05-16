FROM golang:1.22-alpine AS builder

WORKDIR /app

COPY iim-sdk/ /iim-sdk/
COPY iim-ws/go.mod iim-ws/go.sum ./
RUN go mod download

COPY iim-ws/ ./
RUN CGO_ENABLED=0 GOOS=linux go build -o iim-ws ./main.go

FROM alpine:latest

RUN apk --no-cache add tzdata

WORKDIR /app

COPY --from=builder /app/iim-ws .
COPY --from=builder /app/manifest ./manifest

RUN mkdir -p /app/log

EXPOSE 9000

CMD ["./iim-ws"]