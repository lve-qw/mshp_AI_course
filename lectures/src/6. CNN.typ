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
    title: [5. CNN],
    subtitle: [Сверточные нейронные сети, Паддинги, Нормализация],
    author: config.author,
    date: "21.12.2025",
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

= Летучка #emoji.airplane

== Варианты

#columns(2, gutter: 1.5em)[
  #text(size: 14pt)[
  Вариант 1

    *1*. Чем различаются `model.eval()` и `torch.inference_mode()`?

    *2*. Как работает `nn.Linear()`?

    *3*. Что будет если сделать `loss.backward()` перед `optimizer.zero_grad()`?
  ]

  #colbreak()

  #text(size: 14pt)[
  Вариант 2

    *1*. Почему `Dropout` помогает от переобучения?

    *2*. Можно ли использовать `Dropout` в задачи регрессии?

    *3*. В каком порядке необходимо ставить `Dropout`: до ф-ии активации или после?

  ]
]

#focus-slide("Как прошел муницип?")

= Зачем нам что-то новое? Зло инвариантности #emoji.face.angry

#focus-slide("Зачем что-то новое?")

== Наглядный пример:

#figure(image("../../assets/didgital.jpg"), caption: [Предсказание: Диджитализируй!])

#pagebreak()

#figure(scale(x: -100%)[#image("../../assets/didgital.jpg")], caption: [Предсказание: Ноунейм!])

== Вывод:

Плюсы/минсуы линейного слоя:

*Плюсы*:
1. Простота
#pause
2. Основной блок для извлечения зависимостей из данных!

#pause
*Минусы*:
1. Количество параметров растет экспоненциально...
#pause
2. Не учитывает структуры данных $arrow$ проблема инвариантности
#pause
3. Легко переобучается без регурялизации

#align(center)[Изучаем новый слой - `nn.Conv2d`]

= Свертка #emoji.abacus

== Теория

Свёртка (convolution) - это линейная операция, обладающая параметрами:

- $K=[K(−n),K(−n+1),...K(n−1),K(n)] in RR^(2n+1) $ - ядро свёртки ( convolution kernel), обычно имеющая нечётный размеру (но может быть и чётным),
- смещение $b in RR $

== Пример

#image("/assets/image-13.png")

#pagebreak()

#image("/assets/image-14.png")

#pagebreak()

#image("/assets/image-15.png")

#pagebreak()

#image("/assets/image-16.png")

#pagebreak()

#image("/assets/image-17.png")

#pagebreak()

#image("/assets/image-18.png")

#pagebreak()

#image("/assets/image-19.png")

== Пример из жизни

#figure(image("/assets/image-20.png"))

#focus-slide("И чем это лучше?")

== Чем лучше?

*1*. Заходим на цветной формат картинок (вообще любой)

#pause

*2*. Используем вместо $n * m * k + b$ параметров $"kernel_shape"$

#pause

*3*. Извлекаем карту признаков `feature_map` для линейного слоя

#pagebreak()

#figure(image("/assets/image-21.png"))

= Паддинги #emoji.suit.spade

== Размерность выхода

А какой размерности получается выход?

#pause

$ H_"out" = [ (H_"in" - K_"h") / S ] + 1 $

$ W_"out" = [ (W_"in" - K_"w") / S ] + 1 $

S - шаг свертки (stride)

#pause

Получаем размерность меньше чем исходное изображение... Придется каждый последующий слой изменять

#focus-slide("Непорядок!")

== Паддинг

#figure(image("/assets/image-22.png"))

#pagebreak()

Паддинг - операция, которая позволяет получить матрицу нужного размера путем добавления по краям элементов

#pause

Виды паддинга:

- Нулевой, константый
- Replicate
- Reflection (лучший)

== Пример

#figure(image("/assets/image-23.png"))

== Тогда наша формула:

$ H_"out" = [ (H_"in" + 2P - K_"h") / S ] + 1 $

$ W_"out" = [ (W_"in" + 2P - K_"w") / S ] + 1 $

= Реализация в Torch #emoji.fire

= Pooling #emoji.watermelon

== Это что за перец...

Pooling - вариант уменьшения карты признаков без потери (большой) информации

Виды Pooling'ов:

- MaxPooling2d. Берем максимальный элемент в окне
#pause
- AvgPooling2d. Берем среднее в окне
#pause
- AdaptiveAvgPooling2d. #pause Доклад!

= Нормализация #emoji.alembic

#focus-slide("Зачем нужно нормировать данные?")

== И еще кейс

#figure(image("/assets/image-24.png"))

== Нормализация

Самая простая нормализация которая нам известна - стандартизация.

$ x^i = (x^i - mu) / sigma $

#align(center)[Давайте перенесем эту идею на глубокое обучение!]

== Реализация. BatchNorm

*Train*:
1. Считаем среднее и дисперсию по _батчу_!!!
$ mu_B = 1 / m sum(x_i)_(i=1)^m $
$ sigma_B = 1 / m sum_(i=1)^M (x_i - mu_B)^2 $
2. Нормализация, $x_i$ - выход с активации предыдущего слоя:
$ hat(x_i) = (x_i - mu_B) / sqrt(sigma_B^2 + epsilon), "где" epsilon - "малая константа" $
3. Сохраняем $mu_B, sigma_B$
#pagebreak()

*Valid*:

1. Берем среднее по $mu_B, sigma_B$ (чаще всего берут скользящее среднее)
2. Подставляем в формулу

#focus-slide("Слушаем и записываем доклад по LayerNorm!")

#focus-slide("Практика")

= Итоги #emoji.camera.flash

#focus-slide([Все молодцы #emoji.face.hug \ Спасибо!])