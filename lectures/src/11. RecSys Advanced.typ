#import "conf.typ": config
#import "@preview/touying:0.6.1": *
#import "@preview/fontawesome:0.6.0": *
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#import "@preview/wrap-it:0.1.1": wrap-content
#import fletcher.shapes: house, hexagon
#import themes.metropolis: *

#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  footer: self => self.info.institution,
  config-info(
    title: [10. LightFM и двухэтапные архитектуры],
    subtitle: [Продвинутые подходы в рекомендательных системах],
    author: config.author,
    date: "2026",
    institution: config.institution,
    logo: config.logo,
  ),
)

#let diagram = touying-reducer.with(reduce: fletcher.diagram, cover: fletcher.hide)

#set text(lang: "ru")

#set par(justify: true)

#show link: underline

#title-slide()

= Outline <touying:hidden>

#outline(title: "Содержание" + emoji.prints.paw, indent: 1em, depth: 2)

= Летучка #emoji.airplane

= Введение #emoji.rocket

== Что мы уже знаем? #emoji.checkmark

*Из предыдущего занятия:*
- Домен рекомендательных систем
- Основные модели: itemKNN, SVD
- Работа с sparse матрицами
- Матричные разложения

#pause

*Сегодня мы рассмотрим:*
- LightFM - гибридная модель
- Двухэтапные архитектуры
- Нейронные сети для эмбеддингов

= LightFM #emoji.sun

== Что такое LightFM? #emoji.star

*LightFM* - библиотека для гибридных рекомендательных систем, комбинирующая:
- Collaborative filtering
- Content-based filtering
- Дополнительные признаки пользователей и товаров

#pause

*Особенности:*
- Работает с разреженными матрицами
- Поддерживает implicit и explicit feedback
- Быстрое обучение и предсказание
- Гибкая архитектура

== Как это выглядит #emoji.face.think

#figure(image("/assets/image-18.png"))

== Пример

#figure(image("/assets/image-19.png"))

== Плюсы LightFM #emoji.ballotbox

*Преимущества:*

#align(center)[
    #table(
        columns: (auto, auto),
        [✅], [*Преимущество*],

        [🎯], [*Гибридность* - использует коллаборативную и контентную информацию одновременно],
        [🚀], [*Масштабируемость* - эффективная работа с большими sparse матрицами], 
        [📊], [*Поддержка признаков* - user features, item features],
        [🔥], [*Разные лоссы* - BPR, WARP, Logistic, Regression],
        [🔍], [*Интерпретируемость* - можно анализировать важность признаков],
    )
]

#pause

*Идеально подходит для:*
- Каталогов с богатым описанием товаров
- Систем с большим количеством пользователей  
- Задач с разреженными данными

== Как работает LightFM? #emoji.cooking

*Основная идея:* Factorization Machine + Content-based features

#pause

*Математическая модель:*
$ hat(r)_"ui" = b_u + b_i +  chevron.l PP_u, QQ_i chevron.r +  chevron.l PP_u, QQ_i chevron.r_F$

Где:
- $b_u, b_i$ - bias для пользователя и товара
- $chevron.l PP_u, QQ_i chevron.r$ - коллаборативная часть
- $chevron.l PP_u, QQ_i chevron.r_F$ - content-based часть

== Архитектура модели #emoji.builder

```python
# LightFM архитектура
from lightfm import LightFM

# Создание модели
model = LightFM(
    no_components=30,      # размерность эмбеддингов
    loss='bpr',            # функция потерь
    learning_rate=0.05,
    user_alpha=0.01,       # регуляризация
    item_alpha=0.01
)

# Обучение
model.fit(
    interactions=sparse_matrix,  # матрица взаимодействий
    sample_weight=None,
    user_features=user_features,  # признаки пользователей
    item_features=item_features,  # признаки товаров
    epochs=20,
    num_threads=4,
    verbose=True
)
```
== Доступные лоссы #emoji.fire

1. BPR (Bayesian Personalized Ranking)
- Для implicit feedback
- Максимизирует AUC
- Быстрый и стабильный (бесконечные ленты)

2. WARP (Weighted Approximate-Rank Pairwise)
- Для implicit feedback
- Фокусируется на неправильных ранжированиях
- Лучше для рекомендаций

3. Logistic
- Для explicit feedback
- Классическая бинарная классификация

4. Regression
- Для explicit feedback
- Прогноз точных значений

== Когда какой лосс использовать? #emoji.champagne

#align(center)[
#table(
  columns: (1fr, 1fr, 1fr, 1fr),
  inset: 10pt,
  align: center,
  [Критерий], [BPR], [WARP], [Logistic/Regression],
  [Скорость], [🚀 Быстрее], [🐌 Медленнее], [⚡ Средняя],
  [Качество], [✅ Хорошее], [🌟 Отличное], [✅ Хорошее], 
  [Точность], [📊 Умеренная], [🎯 Высокая], [📈 Высокая],
  [Память], [💾 Низкая], [🔥 Высокая], [💾 Средняя],
  [Данные], [Implicit], [Implicit], [Explicit],
)
]

== Рекомендации: #emoji.receipt

#align(center)[
#table(
  columns: (1fr, 2fr),
  inset: 10pt,
  align: left,
  table.header(
    "📋", [*Когда использовать*],
  ),
  "BPR", "Быстрый прототип, большие данные, implicit feedback",
  "WARP", "Финальная модель, высокое качество, важна точность ранжирования",
  "Logistic", "Explicit feedback, бинарная классификация",
  "Regression", "Explicit feedback, прогноз точных значений",
)
]

== Практический пример #emoji.laptop

```py
from lightfm import LightFM
from lightfm.data import Dataset
import numpy as np

# Создание датасета
dataset = Dataset()
dataset.fit(
    users=range(1000),      # 1000 пользователей
    items=range(500),       # 500 товаров
    user_features=['age', 'gender'],
    item_features=['category', 'price']
)

# Генерация данных
interactions = np.random.randint(0, 2, size=(1000, 500))
user_features = np.random.randint(0, 2, size=(1000, 2))
item_features = np.random.randint(0, 2, size=(500, 2))

# Обучение модели
model = LightFM(no_components=30, loss='bpr')
model.fit(interactions, epochs=20, num_threads=4)

# Получение рекомендаций
user_id = 42
scores = model.predict(user_id, np.arange(500))
top_items = np.argsort(-scores)[:10]  # топ-10 товаров
```
= Двухэтапные архитектуры #emoji.accordion

== Проблема масштабирования #emoji.scales

#focus-slide([Почему одна модель не всегда работает?])

- Качество - одна модель не может быть оптимальна для всех задач
- Разные цели - генерация кандидатов vs точное ранжирование
- Скорость - полный каталог может содержать миллионы товаров
#pause

*Решение*: Двухэтапная архитектура

== Архитектура двухэтапной системы #emoji.builder

// #set align(center)

// #diagram(
//   spacing: 8pt,
//   cell-size: (8mm, 10mm),
//   edge-stroke: 1pt,
//   edge-corner-radius: 5pt,
//   node((0, 0), [👤 Пользователь], shape: "hexagon", fill: "#3498db"),
//   edge("->", [Запрос]),
//   node((0, 1), [🔍 Генерация\n(100-1000 товаров)], shape: "house", fill: "#e74c3c"),
//   edge("->", [Ранжирование]),
//   node((0, 2), [📊 Реранжирование\n(точный порядок)], shape: "house", fill: "#2ecc71"),
//   node((0, 3), [🎯 Топ-N\nрезультат], shape: "hexagon", fill: "#f39c12"),
// )

#pause

*Преимущества архитектуры:*
- ⚡ Быстрая генерация из миллионов
- 🎯 Точное ранжирование сотен
- 🔧 Гибкость в выборе моделей
- 📈 Оптимизация под бизнес-цели

== Этап 1: Генерация кандидатов #emoji.speaker

*Задача*: Выбрать несколько сотен релевантных товаров из миллионов

#pause

*Цели*:

- Быстрое предсказание
- Высокий recall
- Широкий охват

#pagebreak()

*Модели* для генерации:

- iALS (implicit Alternating Least Squares)
    - Очень быстрая
    - Хорошо работает с sparse данными
    - Простая реализация


- LightFM
    - Использует признаки
    - Гибридный подход
    - Хороший баланс скорости и качества
== iALS для генерации кандидатов #emoji.leaf

*Идея*: Альтернирующий метод наименьших квадратов для implicit данных

#pause

*Особенности*:

- Максимизирует правдоподобие с регуляризацией
- Обучает user и item эмбеддинги отдельно
- Быстрый предсказание для всех пользователей

#pagebreak()

```py
from implicit.als import AlternatingLeastSquares

# Обучение iALS
model = AlternatingLeastSquares(
    factors=50,          # размерность эмбеддингов
    regularization=0.01, # регуляризация
    iterations=15,       # количество итераций
    use_gpu=False       # использовать GPU
)

model.fit(sparse_matrix)  # implicit feedback матрица

# Получение кандидатов
user_id = 42
candidates = model.recommend(
    user_id, 
    sparse_matrix[user_id], 
    N=100,  # 100 кандидатов
    filter_already_liked_items=True
)
```
== Этап 2: Реранжирование #emoji.shorts

*Задача*: Точно ранжировать отобранных кандидатов

*Цели*:
- Высокая precision
- Учет контекста
- Бизнес-метрики

#pagebreak()

*Подходы* для реранжирования:
- Gradient Boosting (XGBoost, LightGBM)
    - Использует богатые признаки
    - Интерпретируемость
    - Отличное качество

- Нейронные сети
    - Автоматическое извлечение признаков
    - Комплексные нелинейные зависимости
    - Гибкость

== Особенности двухэтапного подхода #emoji.sparkle

*Преимущества*:
- Скорость - быстрая генерация + точное ранжирование
- Гибкость - разные модели для разных этапов
- Качество - оптимизация под конкретные задачи

#pause

*Недостатки*:
- Сложность - нужно поддерживать две модели
- Пропуск кандидатов - хорошие товары могут не попасть в генерацию

== Пример двухэтапной системы #emoji.notebook

```py
# Этап 1: Генерация кандидатов с LightFM
candidate_model = LightFM(no_components=30, loss='bpr')
candidate_model.fit(interactions, epochs=20)

# Получение 200 кандидатов для пользователя
user_candidates = get_candidates(user_id, candidate_model, n_candidates=200)

# Этап 2: Реранжирование с XGBoost
import xgboost as xgb

# Подготовка данных для реранжирования
rerank_features = prepare_features(user_id, user_candidates)
rerank_targets = get_targets(user_id, user_candidates)

# Обучение модели реранжирования
rerank_model = xgb.XGBRanker(
    objective='rank:ndcg',
    n_estimators=100,
    learning_rate=0.1
)
rerank_model.fit(rerank_features, rerank_targets)

# Финальное ранжирование
final_scores = rerank_model.predict(rerank_features)
top_items = user_candidates[np.argsort(-final_scores)[:10]]
```
= Нейронные сети для эмбеддингов #emoji.brain

== Почему нейронные сети? #emoji.lightbulb

*Ограничения* классических моделей:

- Линейность - не учитывают сложные нелинейные зависимости
- Признаки - требуют ручной инженерии
- Представления - фиксированная размерность эмбеддингов

#pause

*Преимущества* нейронных сетей:
- Автоматическое извлечение признаков
- Нелинейные взаимодействия
- Гибкая архитектура
- Улучшение качества
== Архитектура нейронной сети #emoji.printer

// #align(center)[
//   #diagram(
//   node((0, 0), [User ID], shape: "rectangle", fill: "#9b59b6"),
//   node((0, -2), [Item ID], shape: "rectangle", fill: "#9b59b6", width: 100, height: 40, label: "🆔 Item ID"),
//   node((2, -2), [Item Embedding], shape: "circle", fill: "#e74c3c", width: 100, height: 100, label: "🔴 Item Embedding\n(вектор 64D)"),
//   node((2, 0), [🔵 User Embedding\n(вектор 64D)], shape: "circle", fill: "#3498db"),
//   node((2, -2), ["🔴 Item Embedding\n(вектор 64D)], shape: "circle", fill: "#e74c3c"),
//   node((4, -1), [🧠 MLP\n(нелинейные связи)], shape: "hexagon", fill: "#2ecc71"),
//   node((6, -1), [📈 Output\n(рейтинг/вероятность)], shape: "triangle", fill: "#f39c12"),

  
//   edge((0,0), (2,0), [User Embed], "--|>", bend: 130deg),
//   edge((0,-2), (2,-2), [Item Embed], "-|>", bend: -40deg),
//   edge((2,0), (4,-1), [$n$ нейронов], "-|>", bend: -40deg),
//   edge((2,-2), (4,-1), [$n$ нейронов], "-|>", bend: -40deg),
//   edge((4,-1), (6,-1), [$2n "нейронов" -> 1$], "-|>", bend: -40deg),
// )]
#pause

*Ключевые особенности:*
- Автоматическое извлечение признаков из ID
- Сложные нелинейные взаимодействия
- Гибкие функции потерь (BCE, MSE, RankNet)
- Автоматическая оптимизация под бизнес-метрики

== Как это работает? #emoji.gear

Процесс обучения нейронной сети:

- Входные данные - user_id, item_id, дополнительные признаки
#pause
- Эмбеддинги - преобразование ID в векторы
#pause
- Взаимодействие - объединение эмбеддингов
#pause
- MLP - многослойный перцептрон для нелинейных преобразований
- Выход - предсказание рейтинга/вероятности

== Пример реализации на PyTorch #emoji.fire

```py
import torch
import torch.nn as nn

class NeuralRec(nn.Module):
    def __init__(self, num_users, num_items, embedding_dim=64):
        super().__init__()
        
        # Эмбеддинги
        self.user_embedding = nn.Embedding(num_users, embedding_dim)
        self.item_embedding = nn.Embedding(num_items, embedding_dim)
        
        # Нейронная сеть
        self.network = nn.Sequential(
            nn.Linear(2 * embedding_dim, 128),
            nn.ReLU(),
            nn.Dropout(0.3),
            nn.Linear(128, 64),
            nn.ReLU(),
            nn.Dropout(0.3),
            nn.Linear(64, 1)
        )
        
    def forward(self, user_ids, item_ids):
        # Получение эмбеддингов
        user_emb = self.user_embedding(user_ids)
        item_emb = self.item_embedding(item_ids)
        
        # Объединение
        concat = torch.cat([user_emb, item_emb], dim=1)
        
        # Предсказание
        output = self.network(concat)
        return torch.sigmoid(output)  # для бинарной классификации
```

#focus-slide([Практика!])

= Сравнение подходов #emoji.baguette

== Сводная таблица

#align(center)[
    #table(
        columns: (auto, auto, auto, auto, auto),
        inset: 8pt,
        align: center,
        "Модель", "Скорость", "Качество", "Сложность", "Признаки",
        "ItemKNN", "🚀🚀🚀🚀🚀", "⭐⭐⭐", "🟢 Низкая", "🔗 Только взаимодействия",
        "SVD", "🚀🚀🚀", "⭐⭐⭐⭐", "🟡 Средняя", "🔗 Только взаимодействия", 
        "LightFM", "🚀🚀🚀🚀", "⭐⭐⭐⭐", "🟡 Средняя", "👥 Пользователи + товары",
        "iALS + XGBoost", "🚀🚀🚀", "⭐⭐⭐⭐⭐", "🔴 Высокая", "📊 Богатые признаки",
        "Нейронные сети", "🚀🚀", "⭐⭐⭐⭐⭐", "🔴🔴 Очень высокая", "🤖 Автоматические признаки",
    )
]

= Практические советы #emoji.toolbox

== Когда что использовать? #emoji.map

*Рекомендации* по выбору подхода:
- Быстрый прототип - ItemKNN, LightFM
- Средний масштаб - iALS + LightFM
- Большой бизнес - Двухэтапная архитектура
- Максимум качества - Нейронные сети
#pause

== Факторы выбора #emoji.factory

*Объем данных:*
- Малые данные (< 10k пользователей): ItemKNN, SVD
- Средние данные (10k-1M пользователей): LightFM, iALS  
- Большие данные (> 1M пользователей): Двухэтапные архитектуры
- Огромные данные (> 10M пользователей): Нейронные сети

#pause

*Требования к скорости:*
- Реальное время (< 100ms): ItemKNN, LightFM
- Батчевое время (< 1s): iALS, простые модели
- Офлайн обучение (< 1 час): Двухэтапные системы
- Глубокое обучение (> 1 час): Нейронные сети

= Итоги #emoji.trophy

== Что мы узнали? #emoji.brain

*LightFM:*
- Гибридная модель с поддержкой признаков
- Разные функции потерь для разных задач
- Отличный баланс скорости и качества

#pause

*Двухэтапные архитектуры:*
- Генерация кандидатов + реранжирование
- Оптимальное решение для больших каталогов
- Гибкость в выборе моделей для разных этапов

#pause

*Нейронные сети:*
- Автоматическое извлечение признаков
- Сложные нелинейные зависимости
- Наивысшее качество при достаточных ресурсах

== Эволюция подходов #emoji.clock

#align(center)[
#table(
  columns: (1fr, 1fr, 1fr, 1fr),
  inset: 8pt,
  align: center,
  "Этап", "Модель", "Скорость", "Качество",
  "🌱 Простой", "ItemKNN", "🚀🚀🚀🚀🚀", "⭐⭐⭐",
  "🌿 Средний", "LightFM", "🚀🚀🚀🚀", "⭐⭐⭐⭐", 
  "🌳 Сложный", "Двухэтапная", "🚀🚀🚀", "⭐⭐⭐⭐⭐",
  "🌐 Продвинутый", "Нейронные сети", "🚀🚀", "⭐⭐⭐⭐⭐",
)
]

#pause

#text(size: 20pt, weight: "bold")[Выбор подхода зависит от ваших конкретных задач и ресурсов!]

#focus-slide([Вопросы? #emoji.face.think])

#focus-slide([Спасибо за внимание! #emoji.face.hug])
