[![Review Assignment Due Date](https://classroom.github.com/assets/deadline-readme-button-22041afd0340ce965d47ae6ef1cefeee28c7c493a6346c4f15d667ab976d596c.svg)](https://classroom.github.com/a/kOqwghv0)
# ML Project — Предсказание крупных и потенциально опасных астероидов

**Студент:** Говорова Всеслава Евгеньевна

**Группа:** БИВ234


## Оглавление

1. [Описание задачи](#описание-задачи)
2. [Структура репозитория](#структура-репозитория)
3. [Запуски](#быстрый-старт)
4. [Данные](#данные)
5. [Результаты](#результаты)
7. [Отчёт](#отчёт)


## Описание задачи

<!-- Кратко опишите задачу: что предсказываем, какой датасет, метрика качества -->

**Задача:** Классификация

**Датасет:** [NASA - Nearest Earth Objects](https://www.kaggle.com/datasets/sameepvani/nasa-nearest-earth-objects?select=neo.csv)  
файл neo.csv

**Целевая метрика:** Recall (класс 1) + F2-score  


## Структура репозитория
Опишите структуру проекта, сохранив при этом верхнеуровневые папки. Можно добавить новые при необходимости.
```
.
├── data
│   ├── processed               # Очищенные и обработанные данные
│   └── raw                     # Исходные файлы
├── models                      # Сохранённые модели 
├── notebooks
│   ├── 01_eda.ipynb            # EDA
│   ├── 02_baseline.ipynb       # Baseline-модель
│   └── 03_experiments.ipynb    # Эксперименты и ablation study
├── presentation                # Презентация для защиты
├── report
│   ├── images                  # Изображения для отчёта
│   └── report.md               # Финальный отчёт
├── src
│   ├── preprocessing.py        # Предобработка данных
│   └── modeling.py             # Обучение и оценка моделей
├── tests
│   └── test.py                 # Тесты пайплайна
├── Dockerfile
├── docker-compose.yml
├── Makefile
├── requirements.txt
└── README.md
```

## Запуск

```bash
# 1. Клонировать репозиторий
git clone https://github.com/hsemlcourse/hseml-group-project-lliill1.git
cd hseml-group-project-lliill1
 
# 2. Создать виртуальное окружение
python -m venv .venv
source .venv/bin/activate   # Linux/macOS
# .venv\Scripts\activate    # Windows
 
# 3. Установить зависимости
pip install -r requirements.txt
 
# 4. Положить neo.csv в data/raw/neo.csv, затем запустить ноутбуки по порядку:
#    notebooks/01_eda.ipynb → notebooks/02_baseline.ipynb
```

## Docker
 
Воспроизводимая среда — все зависимости зафиксированы в образе.
 
```bash
# Собрать образ и запустить Jupyter
docker compose up
 
# Jupyter будет доступен по адресу: http://localhost:8888
# Данные монтируются с хоста — положите neo.csv в data/raw/ до запуска
```
 
Остановка:
 
```bash
docker compose down
```
 
## Линтер
 
Проект использует **flake8** для проверки стиля кода.
 
```bash
# Через Makefile (рекомендуется)
make lint        # запустить flake8
make format      # запустить autopep8 (авто-исправление)
 
# Напрямую
flake8 src/ tests/ --max-line-length=100 --exclude=.venv
 
# Проверить конкретный файл
flake8 src/preprocessing.py
```
 
Конфигурация flake8 находится в `setup.cfg`:
 
```ini
[flake8]
max-line-length = 100
exclude = .venv, __pycache__, .git
per-file-ignores =
    # E501 - длинные строки в конфигах допустимы
    setup.cfg:E501
```

## Данные
- `data/raw/` — исходные файлы
- `data/processed/` — предобработанные данные


## Результаты
Все эксперименты проводились на одном сплите (70% train / 15% val / 15% test, стратификация по таргету, `SEED=42`). Финальная оценка на test set, который не использовался ни при обучении, ни при подборе порога.
| Модель | Recall | F2 | ROC-AUC | Примечание |
|--------|-------:|---:|--------:|------------|
| Dummy (baseline) | 0.011 | 0.011 | 0.499 | Нижняя граница |
| Logistic Regression | 0.995 | 0.617 | 0.981 | threshold=0.75, balanced |
| KNN (k=15) | 0.984 | 0.634 | 0.979 | threshold=0.05, weights=distance |
| Decision Tree | 0.989 | 0.638 | 0.980 | threshold=0.01, max_depth=8 |
| LightGBM | 0.931 | 0.638 | 0.986 | threshold=0.25, early stopping |
| XGBoost | 0.963 | 0.646 | 0.987 | threshold=0.27, scale_pos_weight=71 |
| XGBoost + PCA(5) | 0.947 | 0.622 | 0.984 | 5 компонент = 95% дисперсии |
| LightGBM (tuned) | 0.963 | 0.661 | 0.989 | RandomizedSearchCV, n_iter=20 |
| VotingClassifier | 0.926 | 0.661 | 0.990 | soft, RF+XGB+LGBM |
| XGBoost (tuned) | 0.973 | 0.652 | 0.988 | RandomizedSearchCV, n_iter=20 |
| StackingClassifier | 0.910 | 0.664 | 0.990 | meta=LogisticRegression |
| Random Forest (tuned) | 0.963 | 0.672 | 0.990 | RandomizedSearchCV, n_iter=20 |
| **Random Forest (n=200)** | **0.851** | **0.676** | **0.990** | **лучший F2, выбран финальным** |

### Финальная модель — Random Forest (n=200), Test set
 
| Метрика | Значение |
|---------|:--------:|
| Recall (класс 1) | **0.856** |
| F2 | **0.664** |
| Precision (класс 1) | 0.350 |
| ROC-AUC | 0.989 |
| PR-AUC | 0.530 |


## Отчёт

Финальный отчёт: [`report/report.md`](report/report.md)
