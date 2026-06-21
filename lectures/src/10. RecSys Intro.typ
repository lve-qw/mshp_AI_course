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
    title: [9. Рекомендательные системы],
    subtitle: [Основные подходы и методы],
    author: config.author,
    date: "2026",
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

#outline(title: "Содержание" + emoji.prints.paw, indent: 1em, depth: 2)

= Введение в RecSys #emoji.balloon

== Что такое рекомендательные системы? #emoji.face.think

*Рекомендательные системы* - алгоритмы, помогающие пользователям находить релевантный контент/товары.

#pause

*Примеры использования:*
- Рекомендации видео на YouTube
- Подбор фильмов на Netflix
- Персонализированные предложения в интернет-магазинах

= Основные задачи #emoji.darts

== Цели и проблемы #emoji.projector

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Задачи*], [*Проблемы*],
    ),
    "Уменьшение выбора", "Холодный старт",
    "Персонализация", "Недостаток данных",
    "Увеличение продаж", "Sparse данные",
    "Удержание пользователей", "Конфликт целей",
  )
]

= Форматы данных #emoji.filebox

== Типичные структуры данных #emoji.trophy

```python
# Пример датасета MovieLens
ratings = [
    {"user_id": 1, "movie_id": 101, "rating": 5},
    {"user_id": 1, "movie_id": 102, "rating": 3},
    {"user_id": 2, "movie_id": 101, "rating": 4}
]

movies = [
    {"movie_id": 101, "title": "Matrix", "genre": "sci-fi"},
    {"movie_id": 102, "title": "Titanic", "genre": "drama"}
]

users = [
    {"user_id": 1, "age": 25, "gender": "M"},
    {"user_id": 2, "age": 30, "gender": "F"}
]
```

#pagebreak()

#figure(image("/assets/RecSys data.svg"), caption: "Матрица интеракций")

== Разметка данных #emoji.dragon

- Explicit (явная разметка) - действия пользователя, по которым точно можно понять, понравился ли ему объект. Лайк, дизлайк, рейтинг фильма

#pause

- Implicit (неявная разметка) - любая другая информация о действиях пользователя на сайте. Остановился посмотреть карточку товара, не скролит страницу и тд

#align(center)[ #text(size: 25pt)[Implicit разметки больше, чем Explicit] ]

= Основные подходы #emoji.brain

== Контентная фильтрация #emoji.camera

*Идея*: Рекомендации на основе свойств объектов

#pause

*Преимущества*:
- Работает для новых пользователей
- Интерпретируемые рекомендации

#pause

*Недостатки*:
- Ограничения набора признаков
- Нет персонализации

== Коллаборативная фильтрация #emoji.person

*Идея*: Использовать поведение похожих пользователей

#pause

#align(center)[ #text(size: 25pt)[#emoji.blueberries "Люди, похожие на вас, тоже выбирали..."] ]

#pause

Типы:
- `User-based` (User2User): Похожие пользователи
- `Item-based` (Item2Item): Похожие товары

*Плюсы*:
- Простота: #pause ItemKNN, UserKNN

*Минусы*:
- Опираемся только на матрицу рейтингов
- Не предложат новый товар или для нового пользователя, которого не было в "fit"

== Item2Item

- Векорное представление для объекта - весь столбец из матрицы взаимодействий (user_item) матрица

- Процесс построения рекомендаций - поиск похожих объектов (по косинусной близости) для всех объектов, с которыми пользователь уже взаимодействовал и выдача топа из этого списка
#pause
- Пространство для тюнинга - взвешние на уровне таблицы, взвешивание элементов матрицы (на уровне моделей), кол-во соседей K




= Матричные разложения #emoji.abacus

== Sparse данные #emoji.snowflake

Sparse матрицы - матрицы с большим количеством нулей.

#pause

Пример:

1 млн пользователей × 100 тыс. товаров = 100 млрд ячеек
Заполнено обычно < 1%

#pause

```python
from scipy.sparse import csr_matrix

# Создание sparse матрицы
data = [5, 3, 4]
row = [0, 0, 1]
col = [0, 1, 0]
matrix = csr_matrix((data, (row, col)), shape=(2, 2))
```

== Matrix Factorization #emoji.chart.up

*Идея*: Разложение пользователь-объектной матрицы
$ R approx U dot V^T $
$U$ - матрица пользователей
$V$ - матрица предметов

#pause

*Преимущества*:
- Работает с sparse данными
- Улавливает скрытые взаимосвязи

*Методы*:
+ SVD
+ ALS

== SVD
SVD - Сингулярное разложение

#image("/assets/image-17.png")

#pagebreak()

- $U, V$ - левые ортоганальные матрицы
- $sum$ - диагональные (сингулярные числа)

*Особенности*:
- Не работает с пропусками!!! 
- Не так хорош для предсказания значений (в качестве регрессии)
- Подходит для построения топ-$N$ рекомендаций
	- Для каждого пользователя считаем скалярное произведение со всеми объектами
	- Выбираем топ объектов по полученным значениям

== Модель ранжирования

На самом деле нет смысла точно предсказывать таргет (клик/показ и тд.) $->$ достаточно отранжировать в правильном порядке объекты

#pause

CatBoostRanker, LGBMRanker и тд...

= Метрики #emoji.cablecar

== Общие

$ "Precision@K" = (sum_"i=1"^k "target"_"sort"[i]) / k $
#pause
$ "Recall@K" = (sum_"i=1"^k "target"_"sort"[i]) / (sum "target") $
#pause
$ "ap@k" = (sum_(i=1)^k "target"_"sort"[i] dot p@i ) / (sum_(i=1)^k "target"_"sort"[i]) $
#pause
$ "mapl@k" = 1/(|U|) sum_u "ap"_u @k $

#pagebreak()

$ "CG"@k = sum_(i=1)^k "target"_"sort"[i] $
#pause
$ "DCG"@k = sum_(i=1)^k (2^"target"_"sort"[i] - 1) / log(i+1) $
#pause
$ "nDCG"@k =("DCG"@k) / ("idealDCG"@k) $

== User2User

- Мера Жаккара $s(u, v) = (|P_u and P_v|) / (|P_u or P_v|)$
- Скалярное произведение общих рейтингов $s(u, v) = sum_(i in (I_u and I_v)) r_"ui" * r_"vi"$
- Корреляция Пирсона
- Диксонтированная корреляция Пирсона

== Item2Item
- adjusted cosine

= Практическая часть #emoji.robot

== Пример рекомендаций #emoji.notebook

```python
from surprise import SVD, Dataset, Reader

# Загрузка данных
data = Dataset.load_builtin('ml-100k')

# Обучение модели
algo = SVD()
trainset = data.build_full_trainset()
algo.fit(trainset)

# Получение предсказания
uid = str(196)  # raw user id
iid = str(302)  # raw item id
pred = algo.predict(uid, iid).est
print(f"Предсказанный рейтинг: {pred:.2f}")
```

= Итоги #emoji.camera.flash

== Что мы узнали? #emoji.flag

Основные типы рекомендаций:

- Контентные
- Коллаборативные
- Гибридные

Работа с данными:

- Sparse форматы
- Матричные разложения
Библиотеки:

- Implicit
- LightFM

#focus-slide([Вопросы? #emoji.face.triumph])

#focus-slide([Спасибо за внимание! #emoji.face.hug])
