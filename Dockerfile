# ---------------------------------------------------------
# 1. 土台: 軽量かつ安定した Python 3.10 イメージを使用
# ---------------------------------------------------------
FROM python:3.10-slim

# 2. タイムゾーン設定などの対話型プロンプトを無効化
ENV DEBIAN_FRONTEND=noninteractive

# ---------------------------------------------------------
# 3. システム依存ライブラリのインストール
#    feabas（特に cvxopt）がコンパイル時に必要とするツール群
# ---------------------------------------------------------
RUN apt-get update && apt-get install -y \
    git \
    gcc \
    g++ \
    make \
    libglib2.0-0 \
    libfftw3-dev \
    libsuitesparse-dev \
    libgl1 \
    libxext6 \
    libxrender-dev \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------
# 4. 作業用ディレクトリの作成
# ---------------------------------------------------------
WORKDIR /workspace

# ---------------------------------------------------------
# 5. Pythonライブラリのインストール
# ---------------------------------------------------------
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip setuptools wheel && \
    pip install --no-cache-dir -r requirements.txt

# ---------------------------------------------------------
# 6. feabas 本体の導入とパスの設定
# ---------------------------------------------------------
RUN git clone --depth 1 https://github.com/YuelongWu/feabas.git /workspace/feabas
WORKDIR /workspace/feabas
RUN pip install -e .
ENV PYTHONPATH="/workspace/feabas"

# デフォルトの作業ディレクトリをワークスペースに戻す
WORKDIR /workspace