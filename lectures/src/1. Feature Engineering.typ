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
    title: [1. Feature Engineering],
    subtitle: [От идеи до лидерборда],
    author: config.author,
    date: config.date,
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



= Для чего Feature Engineering? #emoji.fireworks

== Мотивация #emoji.rocket

#figure(
  box(
    image("../../assets/mems/leaderboard.jpg", height: 14cm),
    clip: true,
    radius: 20pt
  )
)

#align(center)[
  #text(size: 26pt)[Голые модели = низ лидерборда #emoji.poo]
]

== Что такое Feature Engineering? #emoji.sparkles

- Сознательное преобразование данных в информативные признаки
#pause
- Способ усилить любые модели: от линейных до бустинга
#pause
- 80% времени ML-инженера — творчество над признаками
#pause
- Признаки = знание предметной области + эксперименты

#focus-slide("Цель: сделать скрытые паттерны видимыми " + emoji.face.monocle)

= Базовые шаги #emoji.brain

== Осмотр данных #emoji.face.monocle

- Понимаем смыслы столбцов и типы признаков
- Ищем пропуски, выбросы, редкие значения
- Выделяем временные, категориальные, текстовые и числовые поля

== Работа с пропусками #emoji.sponge

- *Классика:* медиана/мода, заполнение по группам, константы
#pause
- *Модели:* KNN-imputer, регрессии, автоэнкодеры, Isolation Forest, MissForest
#pause
- *Флажки пропусков:* бинарные признаки о самом факте пропуска
#pause
#align(center)[
  #text(size: 22pt)[Пропуски несут смысл — не теряем сигнал!]
]

#pagebreak()

#figure(
  box(
    image("../../assets/mems/feature_engineering_drake.jpg", height: 12cm),
    clip: true,
    radius: 18pt
  )
)

= Категориальные признаки #emoji.ticket

== One-Hot Encoding (OHE) #emoji.button

- Доминирует в линейных моделях, деревьях среднего размера
- Важно контролировать размерность: `top_k`, `min_freq`

#focus-slide("OHE 🔁 Rare Binning?")

== Ordinal / Label Encoding #emoji.pepper.hot

- Простой маппинг категорий в `0..N`
- Работает с деревьями/бустингом, но опасно для линейных моделей
- Добавляем `randomized` кодирование, чтобы сломать порядок

== Count / Frequency Encoding #emoji.abacus

- Заменяем категорию количеством/частотой появления
- Часто усиливает CatBoost/LightGBM в сочетании с Target Encoding
- Добавляет устойчивость к редким категориям

#focus-slide("Счёт важен → но не переобучаемся")

= Target-based методы #emoji.darts

== Target Encoding #emoji.darts

- Присваиваем категории среднее значение целевой переменной
- Обязательно!
  - Kfold-схема / out-of-fold стратегия
  - Регуляризация: сглаживание, добавление шума
- Сценарии:
  - Категории с большим `cardinality`
  - Временные признаки (look-forward leakage нельзя!)

#figure(
  box(
    image("../../assets/target_encoding.png", height: 12cm),
    clip: true,
    radius: 18pt
  )
)


#focus-slide([Target encoding = мощь, \ но без честной валидации $arrow$ оверфит ] + emoji.face.shock)

= Хеширование и бинаризация #emoji.hash

== Feature Hashing #emoji.hash

- Проецируем категории в фиксированное пространство
- Экономит память, особенно в NLP/логах
- Можно комбинировать разные хеши → `multi-hash ensemble`

#figure(
  box(
    image("../../assets/term_hashing.png", height: 12cm),
    clip: true,
    radius: 18pt
  )
)

= Числовые признаки #emoji.numbers

== Скейлинг и нормализация #emoji.slider

- StandardScaler, RobustScaler, QuantileTransformer
- Лог-трансформации, Box-Cox, Yeo-Johnson
- Биннинг/квантильные корзины = кусочно-постоянные признаки

== Обработка выбросов #emoji.warning

- Winsorization, клиппинг по квантилям
- Флаги выбросов как отдельные признаки
- Таргетированная обработка: отдельные правила на бизнес-логике

= Геометрия признаков #emoji.ruler

== Интеракции #emoji.chain

- Произведения, суммы, разницы, логарифмы
- Перемножение категорий → `combo = city + "_" + holiday`
- PolynomialFeatures для табличных задач (контроль за размерностью)

== Статистика по группам #emoji.slide

- Агрегаты: `mean`, `sum`, `std`, `quantiles` по ключам
- Отношения (`value / group_mean`, `rank` внутри группы)
- Рекурсивные признаки: лаги, rolling windows

#focus-slide("GroupBy = универсальный нож разведчика " + emoji.knife)

= Время и даты #emoji.clock.timer

== Календарные признаки #emoji.calendar

- `year`, `month`, `dayofweek`, `weekend`, `is_holiday`
- Цикличность: `sin/cos` для часов, минут, дней
- Фичи событий: `days_since_event`, `next_event_gap`

== Time Series Boost #emoji.clock.alarm

- Лаги, rolling mean/std, экспоненциальное сглаживание
- Построение тренда/сезонности, STL-декомпозиция
- Кросс-фичи: `lag_feature * promo_flag`

= Текст и эмбединги #emoji.arm.mech

== Bag-of-Words и TF-IDF #emoji.page

- Быстрый старт для текстовых колонок
- n-граммы, char-грамы, усечённый словарь
- Бинаризация признаков → устойчивость к шуму

== Advanced Embeddings #emoji.robot

- FastText, Sentence-BERT
- Стратегия: готовим эмбеддинги оффлайн → подмешиваем в табличную модель
- Можно кластеризовать эмбеддинги и добавлять номер кластера как кат-признак

= Упаковка гипотез #emoji.package

== Pipeline #emoji.firecracker

#figure(
  box(
    image("../../assets/mems/feature_engineering_galaxy.jpg", height: 12cm),
    clip: true,
    radius: 18pt
  )
)

#focus-slide([Практика #emoji.keyboard])

== Экспресс-чеклист #emoji.clipboard

- Есть ли пропуски и как они обогащают данные?
- Какие фичи несут смысл бизнеса?
- Какие признаковые блоки надо автоматизировать?
- Есть ли валидные критерии оценки вклада фичи?

== Мини-кейс #emoji.die

#wrap-content(
  figure(
    box(image("../../assets/mems/doge.png", height: 10cm), clip: true, radius: 20pt)
  ),
  [
    - Дом цен: агрегации по районам, `price_per_m2`, возраст дома
    - Лог-фичи: `log(area)`, `log(price)`
    - Комбинаторика: `quality * basement_finish`
    - Временные: `years_since_renovation`
  ]
)

= Feature Selection vs Engineering #emoji.swords

== Как не перепутать #emoji.bathtub.foam

- Engineering — создаём новые признаки
- Selection — выбираем лучшие (Boruta, SHAP, Permutation)
- Итерация: Engineering $arrow$ Validation $arrow$ Selection $arrow$ Repeat

== Метрики важности #emoji.petri

- Gain/Feature importance моделей
- Permutation Importance (на вал.сете!)
- SHAP/SA (но аккуратно: дорого и шумно)

= Финальные советы #emoji.toku

== Золотые правила #emoji.star

- Прогоняй идеи кусочками: 5-10 новых фичей → проверка
- Логи и заметки = твой лучший друг
- Делись шаблонами с командой, автоматизируй

#focus-slide("Feature Engineering — искусство и ремесло " + emoji.palette)

== Домашка #emoji.compass

- Домашка: *подняться в лб!* MAIN
- Собрать `feature cookbook` с примерами. Доп оценка и +rep
- Улучшить свой pipeline используя блоки из sklearn


#focus-slide([#text(size: 34pt)[Все молодцы! \ Спасибо! #emoji.face.hug]])