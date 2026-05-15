# NASA NEO Asteroid Classification
# Воспроизводимая среда для запуска ноутбуков
#
# Сборка:  docker build -t neo-asteroids .
# Запуск:  docker compose up

FROM python:3.10-slim

LABEL maintainer="student@hse.ru"
LABEL description="NASA NEO Asteroid Classification — ML Project, HSE БИВ234"

# Системные зависимости для numpy/scipy
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Устанавливаем зависимости отдельным слоем — кэшируется при неизменном requirements.txt
COPY requirements.txt .
RUN pip install --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Копируем исходники
COPY src/       ./src/
COPY tests/     ./tests/
COPY notebooks/ ./notebooks/

# Заглушки для директорий, которые монтируются снаружи
RUN mkdir -p data/raw data/processed models report/images

# Фиксируем seed на уровне окружения
ENV PYTHONHASHSEED=42
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

EXPOSE 8888

CMD ["jupyter", "lab", \
     "--ip=0.0.0.0", \
     "--port=8888", \
     "--no-browser", \
     "--allow-root", \
     "--NotebookApp.token=''", \
     "--NotebookApp.password=''", \
     "--notebook-dir=/app/notebooks"]
