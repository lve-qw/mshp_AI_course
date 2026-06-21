#import "conf.typ": config
#import "@preview/touying:0.6.1": *
#import "@preview/fontawesome:0.6.0": *
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#import "@preview/wrap-it:0.1.1": wrap-content
#import "@preview/codly:1.3.0": *
#import fletcher.shapes: house, hexagon
#import themes.metropolis: *

#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  footer: self => self.info.institution,
  config-info(
    title: [7. Unsupervised Learning],
    subtitle: [Кластеризация, NA, Imbalanced],
    author: config.author,
    date: datetime.today().display(),
    institution: config.institution,
    logo: config.logo,
  ),
)

#let diagram = touying-reducer.with(reduce: fletcher.diagram, cover: fletcher.hide)

#set text(lang: "ru")

#set par(
  justify: true
)

#show link: underline

#title-slide()

= Outline <touying:hidden>

#outline(title: "Содержание" + emoji.rocket, indent: 1em, depth: 1)

= Вопросы

== Темы
#text(size: 30pt)[*Вопросы к лекции:*]

- Что такое Unsupervised Learning и зачем он нужен?
- Кластеризация: методы и метрики
- Работа с NA: методы и лучшие практики
- Imbalanced Learning: SMOTE и его друзья
- Наивный Байес: теория и применение

= Unsupervised Learning #emoji.detective

== Что это? #emoji.quest

Unsupervised Learning (обучение без учителя) — это когда у нас *нет целевой переменной* $y$.

#pause

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Задача*], [*Цель*],
    ),
    "Кластеризация", "Найти скрытые группы в данных",
    "Понижение размерности", "Упростить данные, сохранив информацию",
    "Поиск аномалий", "Найти выбросы",
    "Ассоциативные правила", "Найти связи между признаками"
  )
]

== Зачем это нужно? #emoji.rocket

- *EDA*: понять структуру данных до обучения моделей
- *FE*: создать новые признаки (кластер как фича)
- *Аномалии*: fraud, поломки, ошибки
- *Кластеризация*: customer segmentation, таргетинг
- *Предобработка*: упрощение данных перед моделью

= Кластеризация #emoji.glass.clink

== Что такое кластеризация? #emoji.pizza

Задача: разделить объекты на группы так, чтобы:
- Объекты внутри группы были похожи
- Объекты между группами были непохожи

#focus-slide("Без меток — мы сами решаем, что такое 'похожесть'")

== Методы кластеризации #emoji.toolbox

=== K-Means

- *Идея*: центры кластеров = средние точки групп
- *Как работает*: итеративно переназначаем точки ближайшему центру
- *Плюсы*: быстро, просто
- *Минусы*: нужно знать K, чувствителен к выбросам, только шарообразные кластеры

#pause

=== DBSCAN

- *Идея*: плотность вокруг точки определяет кластер
- *Плюсы*: не нужно K, находит кластеры неправильной формы, находит выбросы
- *Минусы*: чувствителен к параметрам (eps, min_samples), плохо на разреженных данных

#pause

=== Hierarchical Clustering

- *Идея*: строит дерево слияния/разделения
- *Плюсы*: визуализация (дендрограмма), не нужно K
- *Минусы*: медленно на больших данных

#pagebreak()

#focus-slide[*Главный вопрос*: Как выбрать оптимальное число кластеров K?]

== Метрики кластеризации #emoji.clock.timer

=== Внешние метрики (если есть истинные метки)

- *Adjusted Rand Index (ARI)*: схожесть пар объектов (от -1 до 1)
- *Normalized Mutual Information (NMI)*: взаимная информация

=== Внутренние метрики (без истинных меток)

- *Silhouette Score*: насколько точка ближе к своему кластеру, чем к другим
  - Значение: [-1, 1], чем ближе к 1 — тем лучше
  - Плюсы: интуитивны, работают без меток
  - Минусы: вычислительно дорогие

- *Calinski-Harabasz Score*: отношение межкластерной дисперсии к внутрикластерной
  - Чем больше, тем лучше

- *Davies-Bouldin Index*: отношение расстояний внутри/между кластерами
  - Чем меньше, тем лучше

#align(center)[
  #text(size: 20pt)[*Silhouette = золотой стандарт для оценки без меток*]
]

== Пример: K-Means в коде #emoji.notebook

```python
from sklearn.cluster import KMeans
from sklearn.metrics import silhouette_score
import matplotlib.pyplot as plt

# Эксперимент с K
silhouette_scores = []
K_range = range(2, 11)

for k in K_range:
    kmeans = KMeans(n_clusters=k, random_state=42, n_init=10)
    labels = kmeans.fit_predict(X)
    
    score = silhouette_score(X, labels)
    silhouette_scores.append(score)

# Визуализация
plt.plot(K_range, silhouette_scores, marker='o')
plt.xlabel('K')
plt.ylabel('Silhouette Score')
plt.title('Оптимальное K')
```

#focus-slide[*Правило*: Используйте Silhouette + логику задачи для выбора K]

= Работа с пропусками (NA) #emoji.sponge

== Что делать с NA? #emoji.quest

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Метод*], [*Когда использовать*],
    ),
    "Удалить строки", "Если NA < 5% и случайны",
    "Константа", "Если NA = отдельный смысл (например, нет информации)",
    "Медиана/Мода", "Быстрый базовый вариант",
    "KNN-imputer", "Есть зависимость между признаками",
    "IterativeImputer", "Сложные взаимосвязи (дорого)",
    "Модель", "Когда NA — целевая переменная в подзадаче"
  )
]

== Методы #emoji.gear

=== KNN-Imputer

- *Идея*: NA заменяется средним по k ближайшим соседям
- *Плюсы*: учитывает структуру данных
- *Минусы*: медленно на больших данных, требует масштабирования

=== IterativeImputer

- *Идея*: каждый признак — целевая переменная для модели, которая предсказывает NA
- *Плюсы*: очень точный
- *Минусы*: вычислительно дорогой

=== Модели

- CatBoost/LightGBM/XGBoost: умеют работать с NA из коробки
- *Важно*: проверить, как именно они их обрабатывают

#focus-slide[*Совет*: Всегда создавайте флаг пропуска `is_na` — это сигнал!]

== Пример: KNN-Imputer + флаги #emoji.crocodile

```python
from sklearn.impute import KNNImputer
import pandas as pd

# Флаги пропусков
for col in df.columns:
    df[f'{col}_is_na'] = df[col].isna().astype(int)

# Заполнение KNN
imputer = KNNImputer(n_neighbors=5)
df_filled = pd.DataFrame(
    imputer.fit_transform(df),
    columns=df.columns,
    add_indicator=True # !!!
)

# Проверка
print(df_filled.isna().sum())
```

= Imbalanced Learning #emoji.scales

== Проблема дисбаланса #emoji.warning

Когда классы распределены неравномерно (например, 95% vs 5%):

- Accuracy врёт (95% можно достичь, ничего не предсказывая)
- Модель игнорирует редкий класс
- Метрики: Precision, Recall, F1, ROC-AUC, PR-AUC

#pause

#align(center)[
  #text(size: 28pt)[*Как бороться?*]
]

== Методы борьбы #emoji.swords

=== Downsampling (уменьшение мажоритарного)

- Оставить только часть мажоритарного класса
- *Плюсы*: просто, быстро
- *Минусы*: теряем данные

=== Upsampling (увеличение миноритарного)

- Дублировать примеры миноритарного класса
- *Плюсы*: не теряем данные
- *Минусы*: переобучение на дубликатах

=== SMOTE (Synthetic Minority Over-sampling Technique)

- *Идея*: создаем новые синтетические примеры, интерполируя между соседями
- *Как работает*: берем точку миноритарного класса, находим k соседей, генерируем новую точку на отрезке
- *Плюсы*: меньше переобучения, чем простой upsampling
- *Минусы*: шум, не работает на категориальных данных

=== ADASYN (Adaptive Synthetic Sampling)

- SMOTE + адаптация: генерирует больше сложных примеров (где мажоритарный класс близко)

=== Borderline-SMOTE

- SMOTE только на границе раздела классов

#pagebreak()

== Библиотека imbalanced-learn #emoji.package

```python
from imblearn.over_sampling import SMOTE, ADASYN, BorderlineSMOTE
from imblearn.under_sampling import RandomUnderSampler
from imblearn.pipeline import Pipeline

# SMOTE
smote = SMOTE(random_state=42, k_neighbors=5)
X_res, y_res = smote.fit_resample(X_train, y_train)

# В pipeline
pipeline = Pipeline([
    ('smote', SMOTE(random_state=42)),
    ('classifier', RandomForestClassifier())
])

# Комбинированный подход
from imblearn.combine import SMOTETomek
combo = SMOTETomek(random_state=42)  # SMOTE + удаление мажоритарных рядом с миноритарными
```

#focus-slide[*Важно*: SMOTE применяется ТОЛЬКО к трейну! Никогда к тесту/валидации!]

== Метрики при дисбалансе #emoji.clock.timer

- *Precision*: сколько предсказанных положительных — реально положительные
- *Recall*: сколько реальных положительных — предсказаны
- *F1-score*: гармоническое среднее Precision и Recall
- *ROC-AUC*: площадь под ROC-кривой
- *PR-AUC*: площадь под Precision-Recall кривой (лучше при сильном дисбалансе)

```python
from sklearn.metrics import classification_report, roc_auc_score, average_precision_score

print(classification_report(y_true, y_pred))
print(roc_auc_score(y_true, y_proba))
print(average_precision_score(y_true, y_proba))  # PR-AUC
```

#focus-slide[*Правило*: Используйте PR-AUC при сильном дисбалансе (редкий класс)] 

= Наивный Байес #emoji.fist.raised

== Что это? #emoji.brain

Наивный Байес — вероятностный классификатор, основанный на теореме Байеса + **наивное** предположение о независимости признаков.

#pause

== Теорема Байеса #emoji.hash

$ P(y | x_1, x_2, ..., x_n) = P(y) dot product_(i=1)^n P(x_i | y) / P(x_i) $

Где:
- $P(y)$ — априорная вероятность класса
- $P(x_i | y)$ — вероятность признака при классе
- $P(y | x)$ — апостериорная вероятность (что мы предсказываем)

#pause

*Наивность*: $x_1, x_2, ..., x_n$ независимы при условии $y$

== Почему "наивный"? #emoji.face.think

Предположение о независимости часто не выполняется в реальности, но:
- Работает хорошо для многих задач (особенно текст)
- Упрощает вычисления
- Не требует большого объема данных

== Варианты Байеса #emoji.brain

=== GaussianNB (Нормальное распределение)

- Для непрерывных признаков
- Предполагает, что каждый признак распределен нормально
- *Пример*: измерения, температура, рост

=== MultinomialNB

- Для частот/	count-векторов
- *Пример*: текст, TF-IDF, bag-of-words

=== BernoulliNB

- Для бинарных признаков
- *Пример*: наличие/отсутствие слова

#pagebreak()

#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Тип*], [*Данные*], [*Пример*],
    ),
    "GaussianNB", "Непрерывные", "Измерения",
    "MultinomialNB", "Текст/Count", "Классификация новостей",
    "BernoulliNB", "Бинарные", "Наличие признаков"
  )
]

== Пример: Классификация текста #emoji.notebook

```python
from sklearn.naive_bayes import MultinomialNB
from sklearn.feature_extraction.text import CountVectorizer
from sklearn.pipeline import Pipeline

# Pipeline
model = Pipeline([
    ('vec', CountVectorizer(max_features=5000, ngram_range=(1, 2))),
    ('clf', MultinomialNB(alpha=1.0))  # alpha — сглаживание Лапласа
])

model.fit(X_train_text, y_train)
preds = model.predict(X_test_text)

# Вероятности
probas = model.predict_proba(X_test_text)
```

== Плюсы и минусы #emoji.checkmark.box

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Плюсы*], [*Минусы*],
    ),
    "Очень быстро", "Наивность = ошибки",
    "Мало данных", "Не учитывает корреляции",
    "Интерпретируемо", "Часто проще других моделей",
    "Хорошо для текста", "Для сложных данных — baseline"
  )
]

#focus-slide[*Идея*: Наивный Байес — быстрый baseline для текста и категориальных данных]

= Практика #emoji.fire

== Что запомнить #emoji.brain

- *Кластеризация*: K-Means (K + Silhouette), DBSCAN (плотность)
- *NA*: Флаги + KNN/Iterative + модели из коробки
- *Imbalanced*: SMOTE (только на трейне) + PR-AUC
- *Байес*: Текст/Count/Быстрый baseline

#focus-slide([*Совет*: Все методы — инструменты. Главное — понимать, ЗАЧЕМ ты их используешь!])

= Итоги #emoji.camera.flash

== Сумап #emoji.checkmark

- Разобрали Unsupervised Learning и его применение
- Научились кластеризовать и оценивать качество
- Поняли, как работать с NA и дисбалансом
- Познакомились с Наивным Байесом

#focus-slide([Вопросы?])

#focus-slide([Спасибо за внимание! #emoji.face.hug])
