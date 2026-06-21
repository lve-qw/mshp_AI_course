#import "conf.typ": config
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.1": *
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
    title: [7. Data Preprocessing],
    subtitle: [Обработка категориальных признаков, Нормализация, Селекция признаков],
    author: config.author,
    date: "25.03.2026",
    institution: config.institution,
    logo: config.logo,
  ),
)

#show: codly-init.with()

#let diagram = touying-reducer.with(reduce: fletcher.diagram, cover: fletcher.hide)

#set text(lang: "ru")

#set par(
  justify: true
)

#show link: underline

#title-slide()

= Outline <touying:hidden>

#outline(title: "Содержание" + emoji.prints.paw, indent: 1em, depth: 1)

#focus-slide("Почему это так важно?")

= Зачем нужна предобработка? #emoji.face.angry

== Проблема

Как машинное обучение обрабатывает данные?

#pause

*Очень чувствительно!*
- Пропущенные значения (NaN) $arrow$ ошибки
- Категориальные признаки $arrow$ текст невозможно подать на вход модели
- Числовые признаки разных масштабов $arrow$ неравномерное влияние на модель
- Выбросы (outliers) $arrow$ искажают обучение
- Ненужные признаки $arrow$ шум в данных

#pause

#align(center)[*Не обработаешь данные $arrow$ не будет модели!*]

= Заполнение пропущенных значений (NaN) #emoji.watermelon

== Стратегии заполнения

#pause

*1. Удаление (Removal)*
- Удаляем строки или столбцы с NaN
- Просто, но теряем данные

#pause

*2. Заполнение константой (Constant)*
- Средним (mean) - для нормального распределения
- Медианой (median) - устойчиво к выбросам
- Модой (mode) - для категориальных признаков

#pause

*3. Forward Fill (ffill)*
- Берем значение из предыдущей строки
- Хорошо для временных рядов

#pause

*4. Backward Fill (bfill)*
- Берем значение из следующей строки

== Продвинутые методы

*5. Интерполяция (Interpolation)*
- Линейная, полиномиальная, кубическая
- Отлично для временных рядов

#pause

*6. K-Nearest Neighbors (KNN)*
- Используем значения K ближайших соседей
- Сложнее, но точнее

#pause

*7. Multiple Imputation by Chained Equations (MICE)*
- Прогнозируем NaN на основе других признаков
- Итеративный алгоритм

#pause

*8. Deep Learning методы*
- Используем нейросети для предсказания пропущенных значений
- Самый сложный способ

== Рекомендации

#columns(2, gutter: 1.5em)[
  #text(size: 16pt, green)[
    Что делать:
  ]
  #text(size: 16pt)[
  - Тщательно проанализировать причину NaN
  - Проверить процент пропусков
  - Использовать медиану для числовых данных
  - Использовать моду для категориальных
  - Для временных рядов - интерполяция
  ]

  #colbreak()

  #text(size: 18pt, red)[
    Чего избегать:
  ]
  #text(size: 18pt)[
    - Заполнять одной константой все колонки
    - Использовать mean без проверки выбросов
    - Игнорировать закономерности в NaN
    - Заполнять после split на train/test
    - Использовать тестовые данные для вычисления статистики
  ]
]

= Обработка категориальных признаков #emoji.rainbow

== Вызов

Что это за данные?

```python
df['city'] = ['Moscow', 'SPB', 'Moscow', 'Ekaterinburg']
df['color'] = ['red', 'blue', 'red', 'green']
df['age'] = [25, 30, 25, 28]
```

#pause

Модели работают с *числами*, а не со строками!

#align(center)[*Нужно закодировать категории в числа*]

== Метод 1: Label Encoding

*Идея*: каждой категории присвоить целое число

#pause

*Пример*:
```
moscow    → 0
spb       → 1
ekaterinburg → 2
```

#pause

*Реализация*:
```python
from sklearn.preprocessing import LabelEncoder
le = LabelEncoder()
df['city_encoded'] = le.fit_transform(df['city'])
```

#pagebreak()

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Простой метод
  - Быстрый
  - Занимает мало памяти
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Вводит ложный порядок (0 < 1 < 2)
  - Модель может подумать что есть иерархия
  - Плохо для деревьев и линейных моделей
  ]
]

#pause

*Когда использовать*:
- Целевая переменная (таргет) - ВСЕГДА!
- Признаки: только если есть естественный порядок (размер: S < M < L)

#pagebreak()

== Метод 2: One-Hot Encoding

*Идея*: создать булевой столбец для каждой категории

#pause

*Пример*:
```
                  is_moscow, is_spb, is_ekaterinburg
moscow:               1         0           0
spb:                  0         1           0
ekaterinburg:         0         0           1
```

#pause

*Реализация*:
```python
df_encoded = pd.get_dummies(df['city'], prefix='city')
# или
from sklearn.preprocessing import OneHotEncoder
ohe = OneHotEncoder(sparse_output=False)
df_encoded = ohe.fit_transform(df[['city']])
```

#pause

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Не вводит ложный порядок
  - Отлично для линейных моделей
  - Хорошо для деревьев
  - Интерпретируемо
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Увеличивает размерность данных
  - Много памяти для высокомерных категорий
  - Проблема: колинеарность N категорий → N-1 столбцов
  ]
]

#pause

*Проблема многомерности*:
- N категорий → N столбцов (или N-1 для drop='first')
- Если категория 50 → 50 столбцов $arrow$ медленнее

#pagebreak()

== Метод 3: Target Encoding (Mean Encoding)

*Идея*: заменить категорию на среднее значение таргета в этой категории

#pause

*Пример*:
```
moscow:        средний доход москвичей = 80000
spb:           средний доход петербуржцев = 75000
ekaterinburg:  средний доход екатеринцев = 70000
```

#pause

*Реализация*:
```python
target_means = df.groupby('city')['income'].mean()
df['city_target_encoded'] = df['city'].map(target_means)
# sklearn.preprocessing.TargetEncoder
```

#pagebreak()

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Уменьшает размерность
  - Кодирует информацию о таргете
  - Очень быстрая обработка
  - Один столбец вместо N
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Риск переобучения!
  - Нужно быть осторожнее с малыми категориями
  - Должны использовать только train данные
  - Может быть смещение
  ]
]



*Осторожно с переобучением*:
- Не используйте тестовые данные для вычисления среднего!
- Для малых категорий используйте smoothing: $ ("count" * "mean" + "global_mean") / ("count" + "smoothing") $

#pagebreak()

== Метод 4: Ordinal Encoding (Порядковое кодирование)

*Идея*: как Label Encoding, но более контролируемо, с указанием порядка

#pause

*Пример*:
```python
from sklearn.preprocessing import OrdinalEncoder

categories = [['S', 'M', 'L', 'XL']]
# S=0, M=1, L=2, XL=3 (указываем порядок явно)
oe = OrdinalEncoder(categories=categories)
df['size_encoded'] = oe.fit_transform(df[['size']])
```

#pagebreak()

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Явно указываем порядок
  - Модель понимает что есть градация
  - Хорошо для деревьев
  - Просто и быстро
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Все равно вводит числовой порядок
  - Нужно знать порядок заранее
  - Не подходит для номинальных переменных
  ]
]

*Когда использовать*:
- Только когда есть естественный порядок (размер, качество, уровень)

#pagebreak()

== Метод 5: Frequency Encoding

*Идея*: закодировать категорию частотой её появления

#pause

*Пример*:
```python
freq = df['city'].value_counts(normalize=True)
df['city_freq'] = df['city'].map(freq)
```

```
moscow: 0.40 (встречается в 40% данных)
spb:    0.30
ekaterinburg: 0.30
```

#pause

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Один столбец (как target encoding)
  - Сохраняет информацию о частоте
  - Быстрый способ
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Теряется различие между категориями с одинаковой частотой
  - Меньше информации чем target encoding
  ]
]

#pagebreak()

== Метод 6: Binary Encoding

*Идея*: кодируем категории в двоичное представление

#pause

*Пример*:
```
moscow:        000 (0 в двоичной)
spb:           001 (1)
ekaterinburg:  010 (2)
```

#pause

*Реализация*:
```python
import category_encoders as ce
be = ce.BinaryEncoder()
df['city_binary'] = be.fit_transform(df['city'])
```

#pause

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Очень компактное представление
  - log2(N) столбцов для N категорий
  - Хорошо для высокомерных категорий
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Интерпретируемость низкая
  - Сложнее для человека понять
  - Может быть медленнее
  ]
]

*Когда использовать*:
- Когда категорий > 10 и хотим уменьшить размерность
- Когда память критична

#pagebreak()

== Метод 7: Hashing (Feature Hashing)

*Идея*: используем хеш-функцию для кодирования категорий

#pause

*Пример*:
```python
from sklearn.feature_extraction import FeatureHasher
hasher = FeatureHasher(n_features=256)
hashed = hasher.transform(df[['city']])
```

#pause

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Фиксированный размер выхода
  - Работает со строками напрямую
  - Быстро обрабатывает новые категории
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Hash collisions (столкновения)
  - Невозможно декодировать обратно
  - Интерпретируемость очень низкая
  ]
]

*Когда использовать*:
- Когда категорий очень много и постоянно появляются новые
- Текстовые данные, URL, IDs

#pagebreak()

== Метод 8: Embedding (для нейросетей)

*Идея*: каждую категорию кодируем вектором чисел (как в NLP)

#pause

*Пример*:
```python
from tensorflow.keras.layers import Embedding

embedding = Embedding(input_dim=3, output_dim=8)
# moscow: [0.2, -0.1, 0.5, ...]  (8D вектор)
# spb:    [0.1, 0.3, -0.2, ...]
# ekaterinburg: [-0.1, 0.2, 0.4, ...]
```

#pagebreak()

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Изучается в процессе обучения
  - Близкие категории будут рядом в пространстве
  - Очень мощный способ
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Требует нейросети
  - Нужны данные для обучения
  - Менее интерпретируемо
  ]
]

*Когда использовать*:
- Deep Learning модели
- Когда хотим, чтобы модель сама научилась кодировать

#pagebreak()

== Сравнительная таблица

#table(
  columns: (2fr, 1fr, 1fr, 1fr, 1fr),
  align: (left, center, center, center, center),
  [*Метод*], [*Размерность*], [*Скорость*], [*Интерпретируемо*], [*Переобучение*],
  [Label], [1], [+++], [-], [Да],
  [One-Hot], [N], [++], [+++], [Нет],
  [Target], [1], [+++], [++], [Да],
  [Ordinal], [1], [+++], [+], [Да],
  [Frequency], [1], [+++], [+], [Нет],
  [Binary], [log2(N)], [++], [-], [Нет],
  [Hashing], [Fixed], [+++], [--], [Нет],
  [Embedding], [Variable], [+], [-], [Нет],
)

== Рекомендации по выбору

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  *Для деревьев* (XGBoost, RandomForest):
  - Label Encoding
  - Ordinal Encoding
  - Frequency Encoding
  - Они не чувствительны к величине чисел
  ]

  #colbreak()

  #text(size: 16pt)[
  *Для линейных моделей* (Logistic Regression, Linear):
  - One-Hot Encoding ← *ЛУЧШИЙ ВЫБОР*
  - Target Encoding
  - Embedding
  ]
]

#pause

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  *Для нейросетей*:
  - Embedding (встроенный слой)
  - One-Hot Encoding
  ]

  #colbreak()

  #text(size: 16pt)[
  *Если категорий > 50*:
  - Target Encoding
  - Binary Encoding
  - Hashing
  ]
]

= Нормализация числовых признаков #emoji.alembic

== Зачем нужна нормализация?

#pause

Проблема: признаки имеют разные масштабы

#pause

*Пример*:
```
height:     150-200 см
weight:     50-120 кг
age:        18-80 лет
income:     30000-200000 руб
```

#pause

Модель будет:
- Переоценивать влияние income (большие числа)
- Недооценивать влияние age (маленькие числа)
- Медленнее обучаться (градиенты нестабильны)

#focus-slide("Нужно привести всё к одному масштабу!")

#pagebreak()

== Метод 1: Standardization (Стандартизация)

*Идея*: привести к среднему 0 и дисперсии 1

$ x' = (x - mu) / sigma $

где $mu$ - среднее, $sigma$ - стандартное отклонение

*Пример*:
```python
from sklearn.preprocessing import StandardScaler
scaler = StandardScaler()
X_scaled = scaler.fit_transform(X)
```

#pagebreak()

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Стандартный метод
  - Работает хорошо для нормального распределения
  - Интерпретируемо (в сигмах)
  - Не ограничена область значений
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Уязвима к выбросам
  - Требует знать $mu$ и $sigma$
  - Нужно сохранить параметры для теста
  ]
]

#pause

*Когда использовать*:
- Линейные модели (Linear, Logistic)
- Нейросети (часто используется)
- Если данные распределены нормально

#pagebreak()

== Метод 2: Min-Max Scaling (Нормализация)

*Идея*: привести к диапазону [0, 1]

$ x' = (x - x_"min") / (x_"max" - x_"min") $

#pause

*Пример*:
```python
from sklearn.preprocessing import MinMaxScaler
scaler = MinMaxScaler()
X_scaled = scaler.fit_transform(X)
```

#pagebreak()

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Ограниченный диапазон [0, 1]
  - Простая интерпретация
  - Хорошо для нейросетей
  - Сохраняет форму распределения
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Очень уязвима к выбросам!
  - Одна новая точка может изменить диапазон
  - На тесте может выйти за [0, 1]
  ]
]

#pause

*Когда использовать*:
- Нейросети
- Когда знаете точные границы данных
- Когда выбросов нет

#pagebreak()

== Метод 3: Robust Scaling

*Идея*: использовать медиану и квартили (устойчиво к выбросам)

$ x' = (x - "median") / ("Q3" - "Q1") $

где "Q1" - 25-й процентиль, "Q3" - 75-й процентиль

#pause

*Пример*:
```python
from sklearn.preprocessing import RobustScaler
scaler = RobustScaler()
X_scaled = scaler.fit_transform(X)
```

#pagebreak()

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Устойчива к выбросам
  - Хороша для данных с выбросами
  - Интерпретируемо (в IQR)
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Может быть в больших диапазонах
  - Менее известна чем Standardization
  ]
]

#pause

*Когда использовать*:
- Данные содержат выбросы
- Линейные модели с выбросами
- Когда стабильность важнее ограничений

#pagebreak()

== Метод 4: Log Transformation

*Идея*: применить логарифм к признакам (работает для положительных значений)

$ x' = log(x) $

#pause

*Пример*:
```python
import numpy as np
X_log = np.log(X)  # для положительных значений
X_log = np.log1p(X)  # для X >= 0 (log(1+x))
```

#pagebreak()

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Обрабатывает экспоненциальные распределения
  - Уменьшает выбросы
  - Приближает к нормальному распределению
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Работает только для x > 0
  - Меняет интерпретацию
  - Теряется информация о 0
  ]
]

#pause

*Когда использовать*:
- Экспоненциальные распределения (income, цены)
- Данные с большим размахом (1-1000000)
- Когда есть выбросы справа

#pagebreak()

== Метод 5: Box-Cox и Yeo-Johnson трансформации

*Идея*: автоматически найти оптимальное преобразование

Box-Cox: $ x' = cases((x^lambda - 1) / lambda "если" lambda != 0, ln(x) "если" lambda = 0) $

#pagebreak()

*Пример*:
```python
from scipy.stats import boxcox
X_transformed, lambda_param = boxcox(X)

# Или используя scikit-learn
from sklearn.preprocessing import PowerTransformer
pt = PowerTransformer(method='box-cox')
X_transformed = pt.fit_transform(X)
```

#pagebreak()

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Автоматический выбор параметра
  - Эффективна для нормализации
  - Научно обоснована
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Только для положительных данных (Box-Cox)
  - Сложнее в использовании
  ]
]

*Когда использовать*:
- Когда хотите автоматическую оптимизацию
- Данные явно не нормальны
- Важна нормальность распределения

#pagebreak()

== Сравнение методов нормализации

#table(
  columns: (2fr, 1.5fr, 1.5fr, 1.5fr),
  align: (left, center, center, center),
  [*Метод*], [*Диапазон*], [*Выбросы*], [*Интерпретация*],
  [Standardization], [(-∞, +∞)], [Уязвима], [сигмы],
  [Min-Max], [(0, 1)], [Уязвима], [%],
  [Robust], [(-∞, +∞)], [Устойчива], [IQR],
  [Log], [(0, +∞)], [Хороша], [другая],
  [Box-Cox], [зависит], [Хороша], [оптимальная],
)

== Рекомендации

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  *Для деревьев*:
  ✗ Не нужна вообще!
  
  (XGBoost, RandomForest на них не чувствительны)
  ]

  #colbreak()

  #text(size: 16pt)[
  *Для линейных моделей*:
  ✓ Standardization (если выбросов нет)
  ✓ Robust (если выбросы есть)
  ]
]

#pause

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  *Для нейросетей*:
  ✓ Standardization ← РЕКОМЕНДУЕТСЯ
  ✓ Min-Max если [0,1]
  ✓ RobustScaler при выбросах
  ]

  #colbreak()

  #text(size: 16pt)[
  *Для KNN, SVM, Clustering*:
  ✓ Standardization (важно!)
  ✓ Min-Max (если граница важна)
  ]
]

#pagebreak()

== Нормализация таргета

Нужна ли нормализация для таргета (y)?

#pause

*Для регрессии:*

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  Обычно *ДА*:
  - Улучшает обучение
  - Стабилизирует градиенты
  - Помогает инициализации весов
  ]

  #colbreak()

  #text(size: 16pt)[
  ```python
  scaler = StandardScaler()
  y_train_scaled = scaler.fit_transform(
    y_train.reshape(-1, 1)
  )
  # Обучаем на y_scaled
  # При предсказании:
  y_pred = scaler.inverse_transform(y_pred)
  ```
  ]
]

#pause

*Для классификации:*

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  *НЕТ*:
  - Таргет уже категориален (0, 1, 2...)
  - Метки классов не имеют масштаба
  - Softmax/Sigmoid сами нормализуют
  ]

  #colbreak()

  #text(size: 16pt)[
  ```python
  # Не трогаем y!
  model.fit(X_scaled, y)  # y остается как есть
  # 0, 1, 2 - это просто метки классов
  ```
  ]
]

#pagebreak()

== Важное замечание о train/test split

*КРИТИЧНО*:
1. Сначала делим на train/test
2. Потом fit_transform на ТОЛЬКО train
3. transform на test используя параметры train

```python
from sklearn.model_selection import train_test_split

X_train, X_test, y_train, y_test = train_test_split(X, y)

# ✓ ПРАВИЛЬНО:
scaler = StandardScaler()
X_train_scaled = scaler.fit_transform(X_train)  # fit on train
X_test_scaled = scaler.transform(X_test)  # transform with train params

# ✗ НЕПРАВИЛЬНО:
X_scaled = scaler.fit_transform(X)  # fit на всех данных!
X_train_scaled = X_scaled[:len(X_train)]  # утечка информации
X_test_scaled = X_scaled[len(X_train):]
```

#pagebreak()

*Почему так важно*:
- Иначе тестовые данные "видны" при масштабировании
- Оцена качества будет завышена
- В реальности на новых данных будет хуже

= Работа с выбросами (Outliers) #emoji.bomb

== Что это такое?

*Выброс* - значение, которое сильно отличается от остальных данных

#pause

*Пример*:
```
Heights: [170, 175, 172, 168, 173, 175, 500, 169]
                                        ↑↑↑ ВЫБРОС!
```

#pause

Выбросы возникают из-за:
- Ошибки измерения
- Ошибки ввода данных
- Редкие но легитимные случаи
- Мошеннические операции

#pagebreak()

== Методы обнаружения

*1. Z-Score*:
$ z = (x - mu) / sigma $

Если $|z| > 3$ → выброс

```python
from scipy import stats
z_scores = np.abs(stats.zscore(X))
outliers = z_scores > 3
```

#pagebreak()

*2. IQR метод (Межквартильный размах)*:
- IQR = Q3 - Q1
- Выброс если x < Q1 - 1.5*IQR или x > Q3 + 1.5*IQR

```python
Q1 = X.quantile(0.25)
Q3 = X.quantile(0.75)
IQR = Q3 - Q1
outliers = (X < Q1 - 1.5*IQR) | (X > Q3 + 1.5*IQR)
```

#pagebreak()

*3. Isolation Forest (для высокомерных данных)*:
```python
from sklearn.ensemble import IsolationForest
iso_forest = IsolationForest(contamination=0.1)
outliers = iso_forest.fit_predict(X) == -1
```

== Что делать с выбросами?

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✗ *Удалить* (если редкий шум):
  ```python
  X_clean = X[~outliers]
  y_clean = y[~outliers]
  ```
  
  Но теряем данные!
  ]

  #colbreak()

  #text(size: 16pt)[
  ✓ *Сохранить* (если легитимные):
  ```python
  # Просто оставляем как есть
  # Robust методы устойчивы к выбросам
  ```
  ]
]

#pause

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ⚠️ *Capping/Flooring*:
  
  Заменить на квантиль
  ```python
  X_capped = X.clip(
    lower=X.quantile(0.05),
    upper=X.quantile(0.95)
  )
  ```
  ]

  #colbreak()

  #text(size: 16pt)[
  🔧 *Трансформация*:
  
  Log, Box-Cox (уменьшают влияние)
  ```python
  X_log = np.log1p(X)
  ```
  ]
]

= Селекция признаков (Feature Selection) #emoji.suit.spade

== Зачем нужна селекция?

Проблема: много признаков = много проблем

#pause

*Почему*:
- Шум в данных (не все признаки полезны)
- Переобучение (модель запоминает шум)
- Медленнее обучается и предсказывает
- Сложнее интерпретировать модель

#pause

#align(center)[Нужны только *самые информативные* признаки!]

#pagebreak()

== Метод 1: Univariate Statistics

*Идея*: смотрим как каждый признак связан с таргетом

#pause

*Для регрессии*: F-statistic (ANOVA)
```python
from sklearn.feature_selection import f_regression
scores, p_values = f_regression(X, y)
# Берем признаки с высоким score
# p_values <= 0.05
```

#pause

*Для классификации*: Chi-square, F-statistic
```python
from sklearn.feature_selection import chi2
scores, p_values = chi2(X, y)
# Берем признаки с высоким score
# p_values <= 0.05
```

#pagebreak()

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Очень быстро
  - Легко понять
  - Работает независимо
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Не видит взаимодействие признаков
  - Может пропустить сложные зависимости
  ]
]

#pagebreak()

== Метод 2: Feature Importance (из моделей)

*Идея*: спросим у модели какие признаки важнее

#pause

*Для деревьев* (важна фишка для split):
```python
from sklearn.ensemble import RandomForestRegressor
model = RandomForestRegressor()
model.fit(X_train, y_train)
importance = model.feature_importances_
```

#pause

*Для линейных моделей* (коэффициенты):
```python
from sklearn.linear_model import LinearRegression
model = LinearRegression()
model.fit(X_train_scaled, y_train)
importance = np.abs(model.coef_)
```

#pagebreak()

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Видит взаимодействие признаков
  - Точнее чем univariate
  - Встроено в модель
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Зависит от модели
  - Может быть смещена
  - Медленнее
  ]
]

#pagebreak()

== Метод 3: RFE (Recursive Feature Elimination)

*Идея*: итеративно удаляем самый неважный признак и переучиваем

#pause

```python
from sklearn.feature_selection import RFE
from sklearn.linear_model import LinearRegression

model = LinearRegression()
rfe = RFE(model, n_features_to_select=10)
X_selected = rfe.fit_transform(X, y)

print(rfe.support_)  # какие признаки выбрали
print(rfe.ranking_)  # рейтинг признаков
```

#pause

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Учитывает взаимодействие
  - Итеративная оптимизация
  - Рассматривает подмножества
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Дорого вычислительно
  - Зависит от порядка
  - Медленнее других методов
  ]
]

#pagebreak()

== Метод 4: SelectKBest / SelectPercentile

*Идея*: берем K лучших признаков по скору

#pause

```python
from sklearn.feature_selection import SelectKBest, f_regression

selector = SelectKBest(score_func=f_regression, k=10)
X_selected = selector.fit_transform(X, y)

# Или по процентилю
from sklearn.feature_selection import SelectPercentile
selector = SelectPercentile(f_regression, percentile=50)
```

#pause

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Очень быстро
  - Просто использовать
  - Контролируемо (знаем K)
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Не видит взаимодействие
  - Фиксированное K
  ]
]

#pagebreak()

== Метод 5: L1 регуляризация (Lasso)

*Идея*: некоторые коэффициенты модели обнуляются

#pause

```python
from sklearn.linear_model import Lasso

# L1 регуляризация обнуляет неважные признаки
lasso = Lasso(alpha=0.1)
lasso.fit(X_train_scaled, y_train)

# Коэффициенты которые != 0 - это выбранные признаки
selected = np.abs(lasso.coef_) > 0
X_selected = X[:, selected]
```

#pause

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Автоматическая селекция
  - Встроено в обучение
  - Работает во время training
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Работает только для линейных моделей
  - Нужно выбирать alpha
  ]
]

#pagebreak()

== Метод 6: Permutation Importance

*Идея*: как ухудшится качество если случайно перемешать значения признака?

#pause

```python
from sklearn.inspection import permutation_importance

model.fit(X_train, y_train)
perm_importance = permutation_importance(
  model, X_test, y_test, n_repeats=10
)

importance = perm_importance.importances_mean
```

#pause

#columns(2, gutter: 1.5em)[
  #text(size: 16pt)[
  ✓ Плюсы:
  - Модель-агностичная (любая модель)
  - Интерпретируемая (на валидации)
  - Видит реальное влияние
  ]

  #colbreak()

  #text(size: 16pt)[
  ✗ Минусы:
  - Медленнее других методов
  - Зависит от модели и данных
  ]
]

#pagebreak()

== Сравнение методов селекции

#table(
  columns: (2fr, 1fr, 1fr, 1fr),
  align: (left, center, center, center),
  [*Метод*], [*Скорость*], [*Качество*], [*Сложность*],
  [Univariate], [+++], [+], [Простая],
  [Feature Importance], [++], [+++], [Средняя],
  [RFE], [+], [+++], [Сложная],
  [SelectKBest], [+++], [++], [Простая],
  [L1 Regression], [++], [+++], [Средняя],
  [Permutation], [+], [+++], [Сложная],
)

== Рекомендуемый pipeline

1. *Быстрая оценка*: Univariate Statistics
2. *Уточнение*: Feature Importance от RandomForest
3. *Финальная селекция*: RFE или Permutation Importance

```python
# Шаг 1: быстрая проверка
from sklearn.feature_selection import SelectKBest, f_regression
selector = SelectKBest(f_regression, k=50)
X_quick = selector.fit_transform(X, y)

# Шаг 2: важность
from sklearn.ensemble import RandomForestRegressor
rf = RandomForestRegressor()
rf.fit(X_quick, y)
top_features = np.argsort(rf.feature_importances_)[-20:]

# Шаг 3: RFE для финала
from sklearn.feature_selection import RFE
rfe = RFE(RandomForestRegressor(), n_features_to_select=15)
X_final = rfe.fit_transform(X_quick[:, top_features], y)
```

#focus-slide([Практика!])

== Золотые правила

1. *Split первым делом* - сначала train/test, потом всё остальное
2. *Fit только на train* - параметры вычисляются только на train
3. *Transform на test* - используем параметры train для преобразования test
4. *Сохраняем трансформеры* - нужны для предсказания на новых данных
5. *Документируем* - какие методы использовали и почему

#pause

#align(center)[*Хорошая предобработка = 80% успеха!*]

#focus-slide([Спасибо за внимание! #emoji.face.hug \ Вопросы?])
