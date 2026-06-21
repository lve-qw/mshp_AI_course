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
    title: [15. Deep Reinforcement Learning],
    subtitle: [DQN, Policy Gradient, Actor-Critic, PPO],
    author: config.author,
    date: "2026",
    institution: config.institution,
    logo: config.logo,
  ),
)

#let diagram = touying-reducer.with(reduce: fletcher.diagram, cover: fletcher.hide)

#let blob(pos, label, tint: white, ..args) = node(
  pos, align(center, label),
  width: 28mm,
  fill: tint.lighten(60%),
  stroke: 1pt + tint.darken(20%),
  corner-radius: 5pt,
  ..args,
)

#set text(lang: "ru")

#set par(
  justify: true
)

#show link: underline

#title-slide()

= Outline <touying:hidden>

#outline(title: "Содержание 🧠", indent: 1em, depth: 2)

= Почему таблицы не работают? #emoji.warning

== Напоминание: табличный Q-Learning #emoji.books

В прошлый раз мы решали *Блэкджек* с помощью Q-таблицы:

$Q(s, a) <- Q(s, a) + alpha [r + gamma max_{a'} Q(s', a') - Q(s, a)]$

#pause

*Таблица состояний для Блэкджека:*

#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header([*Параметр*], [*Значение*], [*Размер*]),
    "Сумма игрока", "4–21", "18",
    "Карта дилера", "1–10", "10",
    "Usable Ace", "0/1", "2",
    [*Итого состояний*], [], [*360*],
  )
]

#pause

#align(center)[#text(size: 22pt)[✅ 360 состояний — легко! Таблица работает отлично.]]

== Проклятие размерности #emoji.warning

А что если задача сложнее?

#pause

#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 9pt,
    align: center,
    table.header([*Задача*], [*Состояние*], [*Размер пространства*]),
    "Блэкджек", "3 числа", "~360",
    "Крестики-нолики", "9 клеток × 3 значения", "~20 000",
    "Шахматы", "64 клетки × 13 значений", [~$10^{47}$],
    "Atari (экран)", [84×84 пикселей, RGB], [~$256^{21168}$],
    "Управление роботом", "десятки углов суставов", "непрерывное ∞",
  )
]

#pause

#align(center)[#text(size: 24pt)[
  🤯 Невозможно хранить таблицу для реальных задач!
]]

== Решение: аппроксимация функций 💡

*Идея:* вместо таблицы использовать *функцию*, которая аппроксимирует $Q(s, a)$:

#pause

$Q_"таблица": (s, a) -> bb(R)$ — отдельное значение для каждой пары

#pause

$Q_theta(s, a) = f_theta(s, a)$ — *Параметрическая функция* (нейросеть!)

#pause

*Почему нейросети?*
- Умеют работать с высокоразмерными входами (пиксели, звук)
- Обобщают — похожие состояния получают похожие Q-значения
- Универсальные аппроксиматоры

#pause

#align(center)[#text(size: 26pt)[
  🧠 Deep RL = классический RL + нейросеть как аппроксиматор
]]

= Deep Q-Network (DQN) #emoji.joystick

== Архитектура DQN 🏗️

*DQN* — нейросеть, которая принимает состояние $s$ и выдаёт Q-значения для *всех* действий сразу:

#pause

#align(center)[
  #diagram(
    spacing: 18pt,
    cell-size: (18mm, 12mm),
    edge-stroke: 1.5pt,
    node-corner-radius: 4pt,

    node((0,0), [Состояние $s$\ (пиксели / вектор)], width: 36mm, fill: blue.lighten(70%), stroke: 1pt + blue),
    node((2,0), [Нейросеть\ $f_theta$], width: 28mm, fill: orange.lighten(70%), stroke: 1pt + orange),
    node((4,-0.8), [$Q(s, a_1)$], width: 26mm, fill: green.lighten(70%), stroke: 1pt + green),
    node((4,0), [$Q(s, a_2)$], width: 26mm, fill: green.lighten(70%), stroke: 1pt + green),
    node((4,0.8), [$Q(s, a_3)$], width: 26mm, fill: green.lighten(70%), stroke: 1pt + green),

    edge((0,0), (2,0), "->"),
    edge((2,0), (4,-0.8), "->"),
    edge((2,0), (4,0), "->"),
    edge((2,0), (4,0.8), "->"),
  )
]

#pause

*Политика:* $pi(s) = arg max_a Q_theta(s, a)$ — выбрать действие с максимальным Q

#pause

*Проблема наивного подхода:*
#pause
- Данные собираются последовательно → они *коррелированы*
- Таргет $r + gamma max_{a'} Q(s', a')$ меняется при каждом обновлении $theta$ → *нестабильность*

== Решение 1: Experience Replay 🔄

*Проблема:* агент учится онлайн — данные $(s_t, a_t, r_t, s_{t+1})$ пришли подряд, поэтому они *коррелированы*. Нейросеть «забывает» старое.

#pause

*Решение:* хранить переходы в *буфере* (Replay Buffer) и учиться на случайных мини-батчах.

#pause

#align(center)[
  #diagram(
    spacing: 16pt,
    cell-size: (18mm, 12mm),
    edge-stroke: 1.5pt,
    node-corner-radius: 4pt,

    node((0,0), [Агент\ действует], width: 32mm, fill: blue.lighten(70%), stroke: 1pt + blue),
    node((3,0), [Replay Buffer\ $(s, a, r, s')$\ ёмкость $N$], width: 34mm, fill: orange.lighten(70%), stroke: 1pt + orange),
    node((6,0), [Случайный\ мини-батч], width: 30mm, fill: green.lighten(70%), stroke: 1pt + green),
    node((4, 1.2), [Обновление\ сети $theta$], width: 30mm, fill: purple.lighten(70%), stroke: 1pt + purple),

    edge((0,0), (3,0), "->", label: [сохранить]),
    edge((3,0), (6,0), "->", label: [сэмплировать]),
    edge((6,0), (4,1.2), "->"),
  )
]

#pagebreak()

*Эффект:*
- Данные перемешаны → убираем корреляцию
- Один переход используется много раз → эффективнее использует данные

== Решение 2: Target Network 🎯

*Проблема:* при обновлении $theta$ меняется и *таргет* $r + gamma max_{a'} Q_theta(s', a')$ — гонимся за движущейся целью!

#pause

*Аналогия:* пытаемся попасть в движущиеся ворота, когда кружится голова #emoji.face.dizzy

#pause

*Решение:* держать *две* сети:
- $Q_theta$ — *онлайн* сеть (обновляется на каждом шаге)
- $Q_{theta^-}$ — *целевая* сеть (обновляется редко, каждые $C$ шагов: $theta^- <- theta$)

#pause

*Функция потерь DQN:*

#align(center)[
  $cal(L)(theta) = bb(E)[(underbrace(r + gamma max_{a'} Q_{theta^-}(s', a'), "таргет (стабильный)") - underbrace(Q_theta(s, a), "предсказание"))^2]$
]

#pause

#align(center)[✅ Таргет фиксирован → обучение стабильное]

== Алгоритм DQN: полная картина 📋

```
Инициализировать Q_θ и Q_θ⁻ (Target Network, θ⁻ = θ)
Инициализировать Replay Buffer D (ёмкость N)

for каждого эпизода:
  s = env.reset()
  while not done:
    # 1. Выбрать действие (ε-greedy)
    a = random()  если rand < ε  иначе  argmax_a Q_θ(s, a)

    # 2. Сделать шаг в среде
    s', r, done = env.step(a)

    # 3. Сохранить в буфер
    D.add(s, a, r, s', done)

    # 4. Сэмплировать мини-батч и обновить сеть
    if |D| > batch_size:
      (s_i, a_i, r_i, s'_i, done_i) ~ D
      y_i = r_i + γ * max_{a'} Q_θ⁻(s'_i, a')  [если not done]
      Минимизировать: L = mean((y_i - Q_θ(s_i, a_i))²)

    # 5. Обновить Target Network раз в C шагов
    if step % C == 0:  θ⁻ ← θ

    s = s'
```

= Policy Gradient 🎯

== Зачем нужны Policy-based методы? 🤔

*Value-based (DQN) работает отлично, но...*

#pause

*Проблема 1: Непрерывные действия*

DQN требует $arg max_a Q(s, a)$ — нужно перебрать все действия:
- Блэкджек: 2 действия ✅
- Управление рукой робота: $a in [-1,1]^7$ — бесконечно много! ❌

#pause

*Проблема 2: Стохастические политики*

Иногда оптимальная политика *должна* быть случайной (игры с неполной информацией, покер):
- DQN всегда детерминирован
- Policy-based → явно моделирует вероятности $pi_theta(a|s)$

#pause

*Идея:* пусть нейросеть прямо выводит политику $pi_theta(a|s)$ и оптимизируем её напрямую!

== Формализация: что оптимизируем? 📐

*Цель:* максимизировать ожидаемый cumulative reward:

#align(center)[
  $J(theta) = bb(E)_(tau ~ pi_theta) [G_0] = bb(E)_(tau ~ pi_theta) [sum_(t=0)^T gamma^t r_t]$
]

#pause

Где $tau = (s_0, a_0, r_0, s_1, a_1, r_1, ...)$ — траектория.

#pause

*Теорема Policy Gradient:*

#align(center)[
  $nabla_theta J(theta) = bb(E)_(tau ~ pi_theta) [sum_t nabla_theta log pi_theta(a_t | s_t) dot G_t]$
]

#pause

*Интуиция:*
- $G_t > 0$ (награда высокая) → *увеличиваем* вероятность действия $a_t$
- $G_t < 0$ (награда низкая) → *уменьшаем* вероятность действия $a_t$

== Алгоритм REINFORCE 📝

*REINFORCE* — простейший Policy Gradient алгоритм (Williams, 1992):

#pause

```
Инициализировать параметры политики θ

for каждого эпизода:
  # 1. Собрать траекторию, следуя πθ
  τ = (s₀, a₀, r₀, s₁, a₁, r₁, ..., sT, aT, rT)

  # 2. Вычислить returns для каждого шага
  for t = T, T-1, ..., 0:
    G_t = r_t + γ * G_{t+1}

  # 3. Обновить параметры политики
  for t = 0, 1, ..., T:
    θ ← θ + α * ∇_θ log π_θ(aₜ|sₜ) * G_t
```

#pagebreak()

*Плюсы:*
- Прост, работает с непрерывными действиями
- Напрямую оптимизирует то, что нам важно

*Минусы:*
- *Высокая дисперсия* — траектории бывают очень разными
- Медленно сходится

== Проблема высокой дисперсии и Baseline 📉

*Пример:* все награды положительные ($r in [0, 100]$):
- Даже плохие действия получают $G_t > 0$ и «поощряются»
- Сеть обучается медленно и нестабильно

#pause

*Решение: Baseline* — вычесть среднее, чтобы работать с преимуществом:

#align(center)[
  $nabla_theta J(theta) = bb(E) [nabla_theta log pi_theta(a_t | s_t) dot (G_t - b(s_t))]$
]

где $b(s_t)$ — *baseline*, обычно $V(s_t)$ — оценка состояния.

#pause

*Advantage Function:*

#align(center)[
  $A(s_t, a_t) = Q(s_t, a_t) - V(s_t)$
]

*Смысл:* «Насколько действие $a_t$ *лучше среднего* в состоянии $s_t$?»

#pause

- $A > 0$: действие лучше среднего → увеличить вероятность
- $A < 0$: действие хуже среднего → уменьшить вероятность

= Actor-Critic 🎭

== Идея Actor-Critic 🎭

*Проблема REINFORCE:* нужно дождаться конца эпизода, чтобы посчитать $G_t$ — медленно.

#pause

*Идея:* обучить *две* нейросети одновременно:

#align(center)[
  #diagram(
    spacing: 20pt,
    cell-size: (20mm, 14mm),
    edge-stroke: 1.5pt,
    node-corner-radius: 4pt,

    node((0, 0), [Состояние $s$], width: 32mm, fill: gray.lighten(60%), stroke: 1pt + gray),

    node((2, -0.8), [*Actor* $pi_theta(a|s)$\ «что делать?»], width: 36mm, fill: blue.lighten(70%), stroke: 1pt + blue),
    node((2, 0.8), [*Critic* $V_phi(s)$\ «как всё идёт?»], width: 36mm, fill: orange.lighten(70%), stroke: 1pt + orange),

    node((4, -0.8), [Действие $a$], width: 28mm, fill: blue.lighten(85%), stroke: 1pt + blue),
    node((4, 0.8), [Оценка $V(s)$], width: 28mm, fill: orange.lighten(85%), stroke: 1pt + orange),

    edge((0,0), (2,-0.8), "->"),
    edge((0,0), (2,0.8), "->"),
    edge((2,-0.8), (4,-0.8), "->"),
    edge((2,0.8), (4,0.8), "->"),
  )
]

#pagebreak()

- *Actor* — политика $pi_theta(a|s)$: выбирает действия
- *Critic* — функция ценности $V_phi(s)$: оценивает, насколько хорошо текущее состояние

#pause

Critic вычисляет baseline для Actor → снижает дисперсию!

== Обновление Actor-Critic ⚙️

*На каждом шаге* $(s, a, r, s')$:

#pause

*1. Critic считает TD-ошибку (Advantage):*

#align(center)[
  $delta = r + gamma V_phi(s') - V_phi(s)$
]

- $delta > 0$: получили больше ожидаемого → действие хорошее
- $delta < 0$: получили меньше ожидаемого → действие плохое

#pause

*2. Обновляем Critic* (уменьшаем TD-ошибку):

#align(center)[
  $phi <- phi + alpha_C dot delta dot nabla_phi V_phi(s)$
]

#pause

*3. Обновляем Actor* (используем $delta$ как advantage):

#align(center)[
  $theta <- theta + alpha_A dot delta dot nabla_theta log pi_theta(a | s)$
]

#pause

#align(center)[💡 Ключевое преимущество: обучаемся *на каждом шаге*, не ждём конца эпизода!]

== От A2C к PPO: проблема больших шагов 🦶

*Проблема Actor-Critic:* если сделать слишком большой шаг градиентного спуска → политика резко изменится → нестабильность.

#pause

*PPO (Proximal Policy Optimization, OpenAI 2017):*

Ограничиваем, насколько сильно политика может измениться за один шаг.

#pause

*Ключевая идея — Clipped Objective:*

#align(center)[
  $cal(L)^"CLIP"(theta) = bb(E)[min(r_t(theta) A_t, "clip"(r_t(theta), 1-epsilon, 1+epsilon) A_t)]$
]

где $r_t(theta) = pi_theta(a_t|s_t) / pi_"old"(a_t|s_t)$ — отношение вероятностей (насколько изменилась политика).

#pause

- Если политика изменилась слишком сильно → градиент «обрезается»
- Стабильное, надёжное обучение

== PPO: почему это стандарт? 🏆

*Сравнение алгоритмов:*

#align(center)[
  #table(
    columns: (auto, auto, auto, auto, auto),
    inset: 8pt,
    align: center,
    table.header([*Алгоритм*], [*Тип*], [*Стабильность*], [*Скорость*], [*Сложность*]),
    "Q-Learning", "Value", "Средняя", "Быстро", "Низкая",
    "DQN", "Value", "Высокая", "Средне", "Средняя",
    "REINFORCE", "Policy", "Низкая", "Медленно", "Низкая",
    "Actor-Critic", "Both", "Средняя", "Быстро", "Средняя",
    [*PPO*], [*Both*], [*Очень высокая*], [*Быстро*], [*Средняя*],
  )
]

#pause

*PPO используется в:*
- OpenAI Five (Dota 2) ✅
- ChatGPT/InstructGPT (RLHF) ✅
- Robotic locomotion (OpenAI, DeepMind) ✅

#pagebreak()

#align(center)[#text(size: 22pt)[🏆 PPO — де-факто стандарт для большинства задач]]

#focus-slide(["Практика!"])

= Достижения Deep RL 🚀

== AlphaGo и AlphaZero ♟️

*AlphaGo (DeepMind, 2016)* — первая программа, победившая чемпиона мира по Го:

#pause

*Компоненты:*
- *Policy Network* $pi_theta(a|s)$ — нейросеть предсказывает следующий ход
- *Value Network* $V_phi(s)$ — оценивает позицию
- *Monte Carlo Tree Search (MCTS)* — planning на основе сетей

#pause

*AlphaZero (2017)* — обучается с нуля без человеческих игр:
- Только Self-Play (играет сам с собой)
- За 4 часа превзошёл чемпиона по шахматам
- Один алгоритм: Го, шахматы, сёги

#pause

#align(center)[#text(size: 22pt)[
  🤯 #h(0.3em) 4 часа обучения > 1500 лет человеческой игры в шахматы
]]

== OpenAI Five и StarCraft II 🎮

*OpenAI Five (2019)* — победил чемпионов мира в Dota 2:

#pause

- *Алгоритм:* PPO
- *Масштаб:* 180 лет игрового опыта в день (180 GPU/TPU)
- *Особенности:* командная игра (5v5), частичная информация, долгосрочное планирование

#pause

*AlphaStar (DeepMind, 2019)* — Grandmaster в StarCraft II:

- Более сложная игра: ~$10^{26}$ возможных действий на каждом шаге
- *League Training* — специальная система Self-Play

#pause

#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 8pt,
    align: center,
    table.header([*Система*], [*Задача*], [*Алгоритм*]),
    "AlphaGo", "Го", "Policy/Value Net + MCTS",
    "OpenAI Five", "Dota 2", "PPO",
    "AlphaStar", "StarCraft II", "IMPALA + PPO",
  )
]

#focus-slide(["Чемпионат!!!"])

== RLHF: как обучают ChatGPT 🤖

*RLHF (Reinforcement Learning from Human Feedback)* — ключевая технология за ChatGPT:

#pause

*Проблема:* как объяснить нейросети, что такое «хороший ответ»?

#pause

*Три этапа RLHF:*

1. *SFT (Supervised Fine-Tuning):* обучить базовую модель на примерах хороших ответов

#pause

2. *Reward Model:* люди ранжируют ответы → обучаем модель $R_phi(s, a)$ предсказывать оценку человека

#pause

3. *RL Fine-Tuning:* используем *PPO* для оптимизации языковой модели под Reward Model:

#align(center)[
  $max_theta  bb(E)[R_phi(x, y)] - beta dot "KL"(pi_theta || pi_"SFT")$
]

#pagebreak()

#align(center)[#text(size: 22pt)[
  🤯 GPT-4, Claude, Gemini — все используют RL (RLHF/RLAIF) для обучения
]]

= Итоги #emoji.flag

== Карта Deep RL алгоритмов 🗺️

#align(center)[
  #diagram(
    spacing: 16pt,
    cell-size: (22mm, 14mm),
    edge-stroke: 1.5pt,
    node-corner-radius: 4pt,

    node((2, 0), [*Deep RL*], width: 28mm, fill: gray.lighten(50%), stroke: 1pt + gray),

    node((0, 1.5), [*Value-based*], width: 30mm, fill: blue.lighten(60%), stroke: 1pt + blue),
    node((4, 1.5), [*Policy-based*], width: 30mm, fill: green.lighten(60%), stroke: 1pt + green),
    node((2, 1.5), [*Actor-Critic*], width: 30mm, fill: orange.lighten(60%), stroke: 1pt + orange),

    node((0, 3), [DQN  Double DQN Dueling DQN], width: 30mm, fill: blue.lighten(75%), stroke: 1pt + blue),
    node((4, 3), [REINFORCE TRPO], width: 38mm, fill: green.lighten(75%), stroke: 1pt + green),
    node((2, 3), [A2C  A3C  *PPO*  SAC  TD3], width: 30mm, fill: orange.lighten(75%), stroke: 1pt + orange),

    edge((2,0), (0,1.5), "->"),
    edge((2,0), (2,1.5), "->"),
    edge((2,0), (4,1.5), "->"),
    edge((0,1.5), (0,3), "->"),
    edge((4,1.5), (4,3), "->"),
    edge((2,1.5), (2,3), "->"),
  )
]

== Итоги 📋

1. *Проблема:* табличный RL не масштабируется → нужна аппроксимация функций

#pause

2. *DQN* — нейросеть аппроксимирует $Q(s, a)$:
   - Experience Replay → убираем корреляцию данных
   - Target Network → стабилизируем обучение

#pause

3. *Policy Gradient* — напрямую оптимизируем $pi_theta(a|s)$:
   - Работает с непрерывными действиями и стохастикой
   - REINFORCE + Baseline → снижаем дисперсию

#pause

4. *Actor-Critic* — совмещаем оба подхода:
   - Actor обновляется на каждом шаге (быстро)
   - Critic снижает дисперсию

#pause

5. *PPO* — стабильный Actor-Critic:
   - Ограничивает размер обновления политики
   - Индустриальный стандарт (Dota 2, ChatGPT)

#focus-slide([Спасибо за внимание #emoji.face.hug])
