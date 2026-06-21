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
    title: [0. Интро в соревновательный DS],
    subtitle: [Hello, world!],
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

= Знакомство #emoji.alien.monster

== Кто Я?

#let fig = figure(
  box(
    image("../../.trash/super-photo.jpg",
    height: 13cm),
    clip: true,
    radius: 15pt
  ),
)

#wrap-content(fig, [
  - Бронзовая медаль Kaggle #emoji.medal.third
  - 3 место T-bank 24 hour night
  - Автор курса на Stepik
  - Middle DS
])

#focus-slide[
  Расскажи о себе #emoji.face.hug
]

= О чем соревновательный DS #emoji.climbing


== Что такое DS??? #emoji.testtube

Data Scince – это междисциплинарная область, которая использует научные методы для извлечения знаний и полезной информации из больших объемов данных. Она объединяет математику, статистику, программирование и машинное обучение для решения сложных задач в различных сферах.

#figure(
  box(
    image(
      "../../assets/mems/datascience_workflow.jpeg",
      height: 15cm
    ),
    height: 390pt,
    width: 520pt,
    clip: true,
    radius: 20pt
  )
)

== Чем отличается Competitive DS #emoji.trophy
#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Аспект*], [*Competitive DS*], [*Common DS*],
    ),
    "Цель",
    "Получить максимально точное предсказание (часто — лучший результат в рейтинге)",
    [Решить реальную бизнес-задачу: \
    повысить прибыль, улучшить продукт, снизить риски],
    "Время",
    "Считанные недели",
    [Неделя, Месяц, Год],
    "Тип данных",
    "Очищенные, агрегированные",
    "Болото",
    "Цель",
    "ТОЧНОСТЬ!!!",
    "Бизнес-value"
  )
]


== Паттерны задач #emoji.notebook.deco

#figure(image("../../assets/machine_learning_tasks.jpg"))

= Знакомство с чемпионатами #emoji.arm.mech

== ВСОШ #emoji.school #emoji.star

Олимпиада новая, поэтому стоит ориентироваться на #link("https://ai.edu.gov.ru/")[_Всероссийская олимпиада
по искусственному интеллекту 2025_]. #pause
Этапы олимпиады:
- Школьный этап (24 *октября* (7-11)). Как прошло?
- Муниципальный этап (17 *декабря*)
- Региональный этап (17, 19 *января*)
- Заключительный этап (?) #pause *март-апрель*


== Kaggle #fa-icon("kaggle")
#link("https://www.kaggle.com/")[
  #figure(box(
      image("../../assets/kaggle.png"),
      clip: true,
      radius: 20pt
    )
  )
]

== Остальные площадки

Список альтернативных площадок:
- #link("https://www.drivendata.org/")[DrivenData]
#pause
- #link("https://zindi.africa/competitions")[Zindi]
#pause
- #link("https://tianchi.aliyun.com/")[Tian Chi]
- #link("https://machinehack.com/")[Machine Hack]

= Задача и Цели #emoji.darts

== Задача #emoji.heart.arrow

#align(center)[
  #text(size: 40pt)[Берем Всерос #emoji.face.beam]
]

#figure(
  image("../../assets/mems/calming_wolf.jpg")
)

== Цели #emoji.bow

- Быстро писать код
#pause
- Развить AI-чутье
#pause
- *Feature Engineering*
#pause
- Правильно обучать модели
#pause
- Организация workflow
#align(center)[#text("Знания!", size: 30pt)]

#pagebreak()

#figure(
  box(
    image("../../assets/mems/big_brain.jpg"),
    clip: true,
    radius: 20pt
  )
)

== Результат #emoji.book.open

#figure(
  image("../../assets/mems/doge.png")
)

#pagebreak()

- Решишь любую задачу
#pause
- Обширный багаж из инструментов и навыков
#pause
- Soft-skills
#pause
- Послужной список

#figure(
  box(image("../../assets/mems/future_photo.jpg", height: 65%))
)


= Как проходят занятия #emoji.school

== План

- Что нового? (5-10 мин)
- Небольшой опрос/летучка (5-10 мин)
- Изучаем теорию (?)
- Live-code (?)
- Deep practice #emoji.finger.front (?)
- Подводим итоги (10 мин)

= Как изучать DS #emoji.face.disguise

== Мое виденье #emoji.face.think

- Писать заметки (Obsidian, Notes и прочее)
- Очень много кода!
- Самому писать код. Минимально пользоваться LLM
- Челенджи

== Pipeline работы над соревнованием

= Hard ML за 24 часа #emoji.running

#focus-slide("ML 101")

== Погружаемся в данные #emoji.diving

Ближайшие 24 часа мы будем работать с датасетом #link("https://www.kaggle.com/datasets/anmolkumar/house-price-prediction-challenge?select=train.csv")[House Price Prediction Challenge]:

#pause

#figure(
  box(
    image("../../assets/dataset_qr.png", height: 300pt),
    width: 260pt,
    height: 260pt,
    clip: true,
    radius: 15pt
  )
)

== BaseLine #emoji.lizard

#focus-slide([Training Loop #emoji.lollipop])

#let blob(pos, label, tint: white, ..args) = node(
	pos, align(center, label),
	width: 28mm,
	fill: tint.lighten(60%),
	stroke: 1pt + tint.darken(20%),
	corner-radius: 5pt,
	..args,
)

#slide(repeat: 3, self => {
  let (uncover, only, alternatives) = utils.methods(self)
  diagram(
    spacing: 8pt,
    cell-size: (8mm, 10mm),
    edge-stroke: 1pt,
    edge-corner-radius: 5pt,
    mark-scale: 100%,

    blob((0, 0), [Data], tint: green),
    blob((2, 0), [EDA], tint: red),
    blob((4, 0), [ML], tint: orange),

    edge("..|>", bend: 20deg),
    edge("<|-", bend: -20deg),

    blob((6, 0), [Validate], tint: gray),
    blob((8, 0), [Insighxt #emoji.lightning], tint: yellow, width: 35mm, height: 14mm),

    pause,

    edge((0, 0), (2, 0), "-|>"),
    edge((2, 0), (4, 0), "-o", "wave"),

    pause,

    for x in (-.3, -.1) {
      edge((4, 0), (8, x), "<|-", bend: -30deg)
    },

    for x in (+.1, +.3) {
      edge((4, 0), (8, x), "--|>", bend: 30deg)
    }
  )
  }
)

== Валидируемся #emoji.crane

#focus-slide("Какие валидации знаешь?")

=== Kfold

#figure(image("../../assets/kfold.png"))

=== Stratified Kfold

#figure(image("../../assets/stratified.png"))


=== Group Kfold

#figure(image("../../assets/grouped.png"))

=== TS Kfold
#figure(image("../../assets/timeseries.png"))

=== Repeated Kfold #emoji.face.devil

#figure(image("../../assets/kfold.png"))

#align(center)[#text([Повторяем $N$ раз], size: 25pt)]

#focus-slide("Практика!")

#focus-slide("Just Chill " + emoji.beach)

== Пространство для улучшений #emoji.face.think

- Модель
#pause
- *Feature Engineering* + _Feature Selection_
#pause
- Валидация + Ансамбль
#pause

= Итоги #emoji.camera.flash

#focus-slide([Все молодцы #emoji.face.hug \ Спасибо!])