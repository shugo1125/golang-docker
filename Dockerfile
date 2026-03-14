# ---------------------------------------------------
# 1. 開発用ステージ (development)
# ---------------------------------------------------
    FROM golang:1.26-alpine AS development

    # コンテナ内の作業ディレクトリを決める
    WORKDIR /app
    
    # 依存関係をコピーしてインストールする
    COPY go.mod go.sum ./
    RUN go mod download
    
    # 「Air」をインストールする
    RUN go install github.com/air-verse/air@latest
    
    # ソースコードをコピー
    COPY . .
    
    # Airを実行
    CMD ["air", "-c", ".air.toml"]
    
    
    # ---------------------------------------------------
    # 2. ビルド用ステージ (builder)
    # ---------------------------------------------------
    FROM golang:1.26-alpine AS builder
    WORKDIR /app

    COPY go.mod go.sum ./
    RUN go mod download

    COPY . .
    RUN go build -o main .
    
    # ---------------------------------------------------
    # 3. 本番用ステージ (production)
    # ---------------------------------------------------
    FROM alpine:latest AS production
    WORKDIR /root/
    # ビルダーから実行ファイルだけを持ってくる
    COPY --from=builder /app/main .
    
    # 実行
    CMD ["./main"]