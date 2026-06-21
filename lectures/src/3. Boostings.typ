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
    title: [1. Бустинги],
    subtitle: [XGBoost, LightGBM, CatBoost],
    author: config.author,
    date: "22.10.2025",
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

#outline(title: "Содержание" + emoji.prints.paw, indent: 1em, depth: 1)

= Летучка #emoji.airplane

= Что такое бустинг? #emoji.rocket

== Gradient Boosting Machines #emoji.chart.down

Бустинг — это метод ансамблирования деревьев решений, где модели строятся последовательно. Каждая новая модель исправляет ошибки предыдущих.

#figure(
  box(
    image("/assets/image-1.png"),
    height: 15cm,
    clip: true,
    radius: 20pt
  )
)

#focus-slide("Какие еще ансамбли знаем?")

#focus-slide("Слушаем доклад!")

= XGBoost #emoji.fire

== Intro #emoji.car

XGBoost (Extreme Gradient Boosting, 27 марта 2014) изначально стартовал как исследовательский проект Тяньцзи Чена (Tianqi Chen) как часть сообщества распределенного глубинного машинного обучения. После победы в Higgs Machine Learning Challenge, он стал хорошо известен в соревновательный кругах по машинному обеспечению. Вскоре после этого были созданы пакеты для Python и R, и теперь у него есть пакеты для многих других языков, таких как Julia, Scala, Java и т. д. Это принесло библиотеке больше разработчиков и сделало ее популярной среди сообщества, где она использовалось для большого количества соревнований. Программное обеспечение разработано по методологии SCRUM. 

== Как строится?

- Первоначальные прогнозы 0.5
#pause
- Дополнительная регуляризацию весов (всегда включена!)
#pause
- Более глубокие деревья (глубина $>=$ 3) с листьями 8-32 элемента
#pause
- Целевая функция разложена в ряд Тейлора для быстрых подсчетов
#pause
- Каждому листу придается вес значимости. Если лист незначим - отбрасываем


== Математика

// Целевая функция на шаге t
$ L^(t) = sum_(i=1)^(n) l(y_i, hat(y)_i^(t)) + sum_(k=1)^(t) Omega(f_k) $

// Регуляризационный член для одного дерева
$ Omega(f) = gamma * T + (lambda / 2) * ||w||^2 $

// Аддитивное обновление модели
$ hat(y)_i^(t) = hat(y)_i^(t-1) + f_t(x_i) $

// Приближение целевой функции через градиент (g) и гессиан (h)
$ L^(t) ~= sum_(i=1)^(n) [l(y_i, hat(y)_i^(t-1)) + g_i f_t(x_i) + (1/2) h_i f_t(x_i)^2] + Omega(f_t) $

где
$ g_i = delta_(hat(y)) l(y_i, hat(y))|_(hat(y) = hat(y)^(t-1)),
  h_i = delta_(hat(y))^2 l(y_i, hat(y))|_(hat(y) = hat(y)^(t-1)) $

// Оптимальное значение в листе j
$ w_j^star = - (sum_(i in I_j) g_i) / (sum_(i in I_j) h_i + lambda) $

// Прирост (Gain) от разбиения узла I на I_L и I_R
$ "Gain" = 1/2 * [
    ((sum_(i in I_L) g_i)^2 / (sum_(i in I_L) h_i + lambda)) +
    ((sum_(i in I_R) g_i)^2 / (sum_(i in I_R) h_i + lambda)) -
    ((sum_(i in I) g_i)^2 / (sum_(i in I) h_i + lambda))
] - gamma $

#pagebreak()

#focus-slide[
  *Особенность*: Стабильность + контроль переобучения через регуляризацию
]

#figure(
  box(
    image("/assets/image-2.png",
    height: 15cm),
    clip: true,
    radius: 20pt
  )
)

== Пример
#figure(box(image("/assets/image-5.png"), clip: true, radius: 20pt))

== Ключевые фичи
#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Фича*], [*Описание*]
    ),
    "Регуляризация", "L1 + L2",
    "Обработка пропусков", "Встроенная",
    "Параллелизация", "Деревья по уровням",
    "Early stopping", "Да",
  )
]

== А что такое Early Stopping?

Early Stopping — автоматическая остановка обучения, если метрика на валидации не улучшается заданное количество итераций.

#pause

- Экономит время обучения
- Предотвращает переобучение
- Работает во всех трех библиотеках!

#pause

#align(center)[
  *Пример*: `early_stopping_rounds=50` — остановка, если нет улучшения 50 раундов
]

#focus-slide("Слушаем Доклад!")

= LightGBM #emoji.lightning

== Intro

LightGBM (Light Gradient Boosting Machine, 13 декабря 2016) — реализация градиентного бустинга от компании Microsoft, способная обрабатывать большие наборы данных и при этом обеспечивать высокую точность.

== Как строится?

- Gradient-based One-Side Sampling (GOSS): отбираем N sample у которых градиент наибольшый + небольшая часть примеров с маленьким градиентов с весом $(1 - a) / b$. $a$  доля сэмплов с большим градиентом, $b$ - доля с маленьким градиентом
#pause
- Перебор границ с помощью гистограмм
#pause
- Exclusive Feature Bundling - Доклад #emoji.face.hug
#pause
- Leaf-wise tree growth - продолжаем построение дерева от листа где Information Gain больше

#pagebreak()

#focus-slide[
  *Особенность*: Очень быстро на больших данных, но может переобучиться на малых
]

#figure(
  box(
    image("/assets/image-3.png")
  )
)

== Пример

#figure(box(image("/assets/image-7.png")))

= CatBoost #emoji.cat

== Intro
CatBoost (Categorical Boosting, 18 июля 2017) — более эффективная реализация градиентного бустинга от компании Яндекс, особенностью которой является возможность работы с категориальными признаками без их предварительной обработки.

== Как строится?

- *CatBoostEncoder*. Продвинутая обработка категориальных признаков
#pause
- Объединение категорий в одну
#pause
- Базовое дерево - Симметричное дерево с критерием cosine similarity
#pause
- *Ordered Boosting*:
  - Перемешиваем объекты: $sigma = {sigma_1, sigma_2, ..., sigma_n}$
  - На каждом шаге дерево учится на объектах $hat(sigma) = {sigma_1, sigma_2, ..., sigma_(k-1)}$
  - Предсказание градиента на sigma_k
#pause
#align(center)[А в чем плюс?]

#focus-slide[
  *Особенность*: Минимальная предобработка категорий + текст, GPU-friendly
]

#figure(
  box(
    image("/assets/image-4.png", height: 15cm),
    clip: true,
    radius: 20pt
  )
)

#pagebreak()

#figure(image("/assets/image-8.png"))

== Ключевые фичи
#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Фича*], [*Описание*]
    ),
    "Категории", "Без one-hot, target stats",
    "Ordered boosting", "Меньше bias",
    "GPU", "Быстро",
    "Text features", "Встроено",
  )
]

#focus-slide("Тюнинг = Ключ к топу! #emoji.key")

== Детальные параметры #emoji.gear

=== XGBoost

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Параметр*], [*Описание*]
    ),
    "n_estimators", "Количество деревьев (100-2000)",
    "max_depth", "Глубина дерева (3-8)",
    "learning_rate", "Скорость обучения (0.01-0.2)",
    "subsample", "Доля выборки (0.7-0.9)",
    "colsample_bytree", "Доля признаков (0.7-0.9)",
    "min_child_weight", "Мин. сумма весов в листе (1-5)",
    "gamma", "Мин. уменьшение потерь (0-0.5)",
    "reg_alpha", "L1 регуляризация (0-1)",
    "reg_lambda", "L2 регуляризация (0-10)",
  )
]

=== LightGBM

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Параметр*], [*Описание*]
    ),
    "n_estimators", "Количество деревьев (100-5000)",
    "max_depth", "Глубина дерева (3-8)",
    "num_leaves", "Количество листьев (обычно 2^depth)",
    "learning_rate", "Скорость обучения (0.01-0.1)",
    "subsample", "Доля выборки (0.7-0.9)",
    "colsample_bytree", "Доля признаков (0.7-0.9)",
    "min_child_samples", "Мин. данных в листе (10-50)",
    "reg_alpha", "L1 регуляризация (0-1)",
    "reg_lambda", "L2 регуляризация (0-10)",
  )
]

=== CatBoost

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Параметр*], [*Описание*]
    ),
    "iterations", "Количество итераций (100-3000)",
    "depth", "Глубина дерева (4-8)",
    "learning_rate", "Автоматически или 0.03-0.1",
    "l2_leaf_reg", "L2 регуляризация (1-10)",
    "subsample", "Доля выборки (0.7-0.9)",
    "colsample_bylevel", "Доля признаков на уровне",
    "min_data_in_leaf", "Мин. данных в листе (1-10)",
    "max_leaves", "Макс. количество листьев (16-64)",
    "cat_features", "Список категориальных признаков!",
  )
]

== Примерные гиперпараметры #emoji.satdish

#align(center)[
  #table(
    columns: (auto, auto, auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Бустинг*], [*learning_rate*], [*depth/leaves*], [*n_est/iter*], [*Другое*]
    ),
    "XGBoost",
    "0.05-0.2",
    "max_depth=6",
    "500-2000",
    "gamma=0.1, subsample=0.8",
    "LightGBM",
    "0.01-0.1",
    "num_leaves=31",
    "1000-5000",
    "min_data_in_leaf=20",
    "CatBoost",
    "Не устанавливаем!",
    "depth=6",
    "1000-3000",
    "l2_leaf_reg=3, border_count=64",
  )
]

== Принципы настройки #emoji.brain

1. **Начните с базовых параметров** — используйте значения по умолчанию

#pause

2. **learning_rate и n_estimators вместе**:
   - Меньший learning_rate + больше n_estimators = лучше качество
   - Обычно: learning_rate=0.01-0.1, n_estimators=100-1000

#pause

3. **Контроль переобучения**:
   - Уменьшайте `max_depth` / `depth` при переобучении (3-8)
   - Используйте `subsample` / `colsample_bytree` (0.7-0.9)
   - Регуляризация: `reg_alpha`, `reg_lambda`, `l2_leaf_reg`

#pause

4. **Используйте Early Stopping** — экономит время и предотвращает переобучение

#pause

5. **Кросс-валидация** — для надежной оценки качества

== Когда какую библиотеку выбрать? #emoji.face.think

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Ситуация*], [*Рекомендация*]
    ),
    "Много категориальных признаков", "CatBoost #emoji.cat",
    "Нужна скорость на больших данных", "LightGBM #emoji.lightning",
    "Нужна стабильность", "XGBoost #emoji.fire",
    "Минимальная предобработка", "CatBoost #emoji.cat",
    "Проверенное решение", "XGBoost #emoji.fire",
    "Лучший результат", "Ансамбль всех трех! #emoji.sparkles",
  )
]

#focus-slide[
  *Совет*: Начните с CatBoost, если много категорий. Для остальных случаев попробуйте все три!
]

= Практика #emoji.fire

#focus-slide("Итоги")

= Итоги #emoji.suit

== Sumup

- Узнали библиотечные бустинги
- Узнали базовые гиперпараметры
- Внедрили в Pipeline!

#focus-slide(
  [Всем спасибо!

  Все молодцы #emoji.face.hug
  ]
)