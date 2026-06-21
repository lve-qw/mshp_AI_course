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
    title: [14. Reinforcement Learning],
    subtitle: [MDP, Q-Learning, Exploration-Exploitation],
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

#outline(title: "Содержание 🧠", indent: 1em, depth: 2)

= Введение в Reinforcement Learning #emoji.robot

== Что такое RL? #emoji.face.think

*Reinforcement Learning* – это раздел машинного обучения, в котором агент учится взаимодействовать с окружением, получая награды за свои действия.

#pause

*Ключевое отличие от supervised learning:*
- Нет размеченных примеров
- Агент получает сигнал обратной связи (награду) за свои действия
- Нужно найти баланс между _исследованием_ (exploration) и _использованием_ (exploitation)

#pause

#align(center)[#text(size: 28pt)[🎯 Цель: найти оптимальную политику $pi^*$ для максимизации долгосрочной награды]]

== RL vs другие области AI #emoji.chart.up

#align(center)[
  #table(
    columns: (auto, auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Область*], [*Данные*], [*Сигнал*], [*Задержка*],
    ),
    "Supervised", "Размечены", "Метрика", "Нет",
    "Unsupervised", "Не размечены", "Сходство", "Нет",
    "RL", "Не размечены", "Награда", "Часто есть",
  )
]

#pause

*Стохастичность в RL:*
- Действие может привести к разным результатам
- Награда может быть случайной
- Нужна статистика, а не детерминированные правила

== Примеры приложений ⭐

- *Игры*: AlphaGo, Dota 2, StarCraft
- *Робототехника*: управление манипулятором, ходьба, захват
- *Автономные системы*: беспилотные автомобили
- *Рекомендации*: оптимизация контента
- *Финансы*: торговля, управление портфелем

#pause

#align(center)[#emoji.warning Общее: нужно _обучаться_ из взаимодействия с реальным/виртуальным миром]

= Базовые понятия #emoji.flag

== Agent и Environment 🤖

#slide(
  repeat: 2,
  self => {
    let (uncover, only, alternatives) = utils.methods(self)
    diagram(
      spacing: 20pt,
      cell-size: (15mm, 15mm),
      edge-stroke: 1.5pt,
      edge-corner-radius: 5pt,
      mark-scale: 100%,

      node((0, 0), [Agent], width: 30mm, fill: blue.lighten(60%), stroke: 1pt + blue.darken(20%)),
      node((3, 0), [Environment], width: 40mm, fill: green.lighten(60%), stroke: 1pt + green.darken(20%)),

      edge((0, 0), (3, 0), "->", label: only(1, [Action $a_t$])),
      edge((3, 0), (0, 0), "->", label: only(2, [State $s_t$, Reward $r_t$])),
    )
  }
)

*Определения:*
- *Agent* – система, которая выполняет действия
#pause
- *Environment* – мир, с которым взаимодействует агент
#pause
- *State* $s_t$ – текущее состояние окружения
#pause
- *Action* $a_t$ – действие, выбранное агентом
#pause
- *Reward* $r_t$ – сигнал обратной связи от окружения

== State и Observation 👀

*State* $s_t$ – полная информация об окружении #pause (может быть недоступна):

$s_t = (s_1^{(t)}, s_2^{(t)}, ..., s_n^{(t)})$

#pause

*Observation* $o_t$ – то, что видит агент #pause (может быть частичной информацией):
- Полностью наблюдаемая среда: $o_t = s_t$ (как в шахматах)
- Частично наблюдаемая: $o_t != s_t$ (как в покере)

#pause

*Рассмотрим* полную наблюдаемость, то есть $o_t = s_t$

== Action Space 🎮

*Action Space* $A$ – множество возможных действий:

#pause

1. *Дискретное действие пространство* $|A|$ конечно:
   - Блэкджек: $A = \{"Hit", "Stand"\}$
   - Видеоигры: $A = \{"Up", "Down", "Left", "Right"\}$

#pause

2. *Непрерывное действие пространство* $A subset.eq bb(R)^d$:
   - Управление роботом: $A = [-1, 1]^d$ (углы суставов)
   - Автомобиль: $A = [0, 1] times [-1, 1]$ (газ и руль)

#pause

*Рассмотрим* дискретные действия

== Reward и Return ⭐

*Reward* $r_t$ – скалярный сигнал за действие $a_t$ в состоянии $s_t$:

#pause

$r_t = R(s_t, a_t)$ – *детерминированный*, или
$r_t approx PP(r | s_t, a_t)$ – стохастический

#pause

*Return* $G_t$ – сумма дисконтированных будущих наград:

#align(center)[
  $G_t = r_t + gamma r_{t+1} + gamma^2 r_{t+2} + ... = sum_{k=0}^{infinity} gamma^k r_{t+k}$
]

где $gamma in [0, 1]$ – коэффициент дисконтирования.

#pause

Что означает *gamma*?#pause:
- $gamma$ близко к 1 → агент смотрит далеко в будущее
- $gamma$ близко к 0 → агент смотрит только на ближайшие награды
- Обычно: $gamma = 0.99$ или $gamma = 0.95$

== Policy (Политика) 🎲

*Policy* $pi$ – стратегия выбора действий агентом.

#pause

*Детерминированная политика:*
$pi(s) = a$ – в состоянии $s$ всегда выбирается действие $a$

#pause

*Стохастическая политика:*
$pi(a|s) = PP(a_t = a | s_t = s)$ – вероятность выбрать действие $a$ в состоянии $s$

#pause

#align(center)[#text(size: 26pt)[🎯 Цель RL: найти оптимальную политику $pi^*$]]

= Markov Decision Process (MDP) #emoji.chain

== Марковское свойство 💾

*Марковское свойство* – будущее зависит только от настоящего, не от прошлого:

#align(center)[
  $PP(s_{t+1} | s_t, a_t, s_{t-1}, a_{t-1}, ...) = PP(s_{t+1} | s_t, a_t)$
]

#pause

*Пример - Марковский процесс:*
- Прогноз погода завтра зависит только от сегодня
- Позиция мяча в пинг-понге зависит только от текущего момента

#pause

*Пример - НЕ Марковский:*
- Следующее слово в текст зависит от всего контекста, не только от последнего слова
- (Хотя на практике часто предполагаем, что это Марковский)

== Определение MDP 📦

*MDP* – кортеж $(S, A, PP, R, gamma, rho_0)$:

#pause

- $S$ – пространство состояний (множество всех возможных состояний)
- $A$ – пространство действий
- $PP(s' | s, a)$ – *переходная вероятность* (модель окружения)
- $R(s, a, s')$ – функция награды
- $gamma in [0, 1]$ – коэффициент дисконтирования
- $rho_0$ – распределение начальных состояний

#pause

#align(center)[#text(size: 24pt)[
  MDP полностью описывает взаимодействие между агентом и окружением
]]

== Value Function V(s) #emoji.chart.up

*Value Function* $V^{pi}(s)$ – ожидаемый return при следовании политике $pi$ из состояния $s$:

#align(center)[
  $V^{pi}(s) = bb(E)[G_t | s_t = s, pi]$
]

#pause

#align(center)[
  $V^{pi}(s) = bb(E)[r_t + gamma r_{t+1} + gamma^2 r_{t+2} + ... | s_t = s, pi]$
]

#pause

*Интерпретация:* "Насколько хорошо находиться в состоянии $s$ если следовать $pi$?"

#pause

*Оптимальная Value Function:* #pause

$V^*(s) = max_{pi} V^{pi}(s)$ – максимальный возможный return из состояния $s$

== Action-Value Function Q(s,a) 🎯

*Action-Value Function* (Q-function) $Q^{pi}(s, a)$ – ожидаемый return при выборе действия $a$ в состоянии $s$, а затем следовании политике $pi$:

#align(center)[
  $Q^{pi}(s, a) = bb(E)[G_t | s_t = s, a_t = a, pi]$
]

#pause

*Что значит?:* "Насколько хорошо выбрать действие $a$ в состоянии $s$, если потом следовать $pi$?"

#pause

*Связь с V:*

$V^{pi}(s) = sum_a pi(a|s) Q^{pi}(s, a)$

#pause

*Оптимальная Q-function:*

$Q^*(s, a) = max_{pi} Q^{pi}(s, a)$

== Bellman Equations 🔢

*Bellman Equation для V:*

#align(center)[
  $V^{pi}(s) = sum_a pi(a|s) sum_{s'} P(s'|s,a) [R(s,a,s') + gamma V^{pi}(s')]$
]

#pause

*Bellman Equation для Q:*

#align(center)[
  $Q^{pi}(s, a) = sum_{s'} P(s'|s,a) [R(s,a,s') + gamma sum_{a'} pi(a'|s') Q^{pi}(s', a')]$
]

#pause

*Bellman Optimality Equation (для $V^*$):*

#align(center)[
  $V^*(s) = max_a sum_{s'} P(s'|s,a) [R(s,a,s') + gamma V^*(s')]$
]

#pause

*Bellman Optimality Equation (для $Q^*$):*

#align(center)[
  $Q^*(s, a) = sum_{s'} P(s'|s,a) [R(s,a,s') + gamma max_{a'} Q^*(s', a')]$
]

#pause

#align(center)[💡 Ключевой момент: эти уравнения используются для обучения агента]

== Optimal Policy 👑

*Optimal Policy* $pi^*$ – политика, которая достигает оптимальную V и Q функции.

#pause

Получается из оптимальной Q-function:

#align(center)[
  $pi^*(s) = arg max_a Q^*(s, a)$
]

#pause

То есть, в каждом состоянии агент выбирает действие с максимальным Q-значением.

#pause

*Важное свойство:* оптимальная политика *детерминирована* (в задачах без стохастичности)

= Основные подходы решения 💡

== Value-based методы: Value Iteration 🔄

*Идея:* итеративно обновлять V-функцию, используя Bellman equations.

#pause

*Алгоритм:*

```
1. Инициализировать V(s) = 0 для всех s
2. Повторять до сходимости:
   for каждого состояния s:
     V(s) = max_a sum_{s'} P(s'|s,a)[R(s,a,s') + gamma*V(s')]
3. Извлечь политику: π(s) = arg max_a sum_{s'} P(s'|s,a)[R(s,a,s') + gamma*V(s')]
```

#pause

*Свойства:*
- Гарантирует сходимость к оптимальной V
- Требует знания модели (P и R)
- *Model-based* подход

== Value-based методы: Q-Learning 🧠

*Q-Learning* – обучение Q-function без знания модели (model-free).

#pause

*Идея:* обновлять Q(s,a) после каждого опыта $(s_t, a_t, r_t, s_{t+1})$

#pause

*Update Rule (TD - Temporal Difference):*

#align(center)[
  $Q(s_t, a_t) <- Q(s_t, a_t) + alpha [r_t + gamma max_{a'} Q(s_{t+1}, a') - Q(s_t, a_t)]$
]

где:
- $alpha in (0, 1]$ – learning rate
- $r_t + gamma max_{a'} Q(s_{t+1}, a')$ – target
- $Q(s_t, a_t)$ – current prediction

#pause

*Ошибка (TD Error):* $delta_t = r_t + gamma max_{a'} Q(s_{t+1}, a') - Q(s_t, a_t)$

#pause

#align(center)[✅ Q-Learning: off-policy алгоритм (может обучаться на любой политике)]

== Policy-based методы 🎲

*Идея:* напрямую оптимизировать политику $pi(a|s)$ параметров $theta$.

#pause

*Policy Gradient* – градиент ожидаемого return относительно параметров политики:

#align(center)[
  $nabla_{theta} J(theta) = bb(E)[nabla_{theta} log pi_{theta}(a|s) Q^{pi}(s, a)]$
]

#pause

*Интуиция:* увеличивать вероятность действий с высокой Q-value.

#pause

*Алгоритм:*

```
for каждого эпизода:
  Собрать траекторию (s_0, a_0, r_0, ..., s_T, a_T, r_T)
  for каждого шага t:
    G_t = sum_{k=t}^T gamma^(k-t) * r_k
    θ ← θ + α * ∇_θ log π_θ(a_t|s_t) * G_t
```

== Model-based методы 🗺️

*Идея:* сначала изучить модель окружения P(s'|s,a) и R(s,a,s'), потом использовать её для planning.

#pause

*Процесс:*
1. Собрать опыт: $(s, a) arrow s'$
2. Обучить модель: $PP(s'|s,a)$
3. Использовать модель для planning (Value Iteration, Dynamic Programming)

#pause

*Примеры:*
- Dyna-Q: комбинирует real и imagined experience
- MCTS (Monte Carlo Tree Search) – как в AlphaGo

#pause

*Преимущества:* требует меньше опыта

*Недостатки:* может быть неточной моделью

== Сравнение подходов #emoji.scales

#align(center)[
  #table(
    columns: (auto, auto, auto, auto),
    inset: 8pt,
    align: center,
    table.header(
      [*Подход*], [*Требует модель*], [*Стабильность*], [*Скорость*],
    ),
    "Value Iteration", "✅", "Высокая", "Средняя",
    "Q-Learning", "❌", "Средняя", "Средняя",
    "Policy Gradient", "❌", "Низкая", "Медленная",
    "Model-based", "Изучает", "Высокая", "Быстрая",
  )
]

= Табличный RL: Блэкджек ♠️

== Правила блэкджека 🃏

*Упрощённые правила:*

#pause

1. Игрок и дилер получают по две карты
2. Значения: числовые карты = номинал, J/Q/K = 10, A = 1 или 11
3. *Цель:* получить сумму ближе к 21, чем дилер (не превышая 21)
4. *Ход игрока:* Hit (взять карту) или Stand (остановиться)
5. *Дилер:* автоматически следует правилам (Hit при сумме < 17)

#pause

#align(center)[#text(size: 24pt)[
  Награда: +1 если выиграл, -1 если проиграл, 0 если ничья
]]

== Формулировка как MDP 🤔

*State* $s = (h, d, u)$:
- $h in [4, 21]$ – сумма карт в руке игрока
- $d in [1, 10]$ – видимая карта дилера
- $u in \{0, 1\}$ – есть ли "usable ace" (A считается как 11)

#pause

*Actions* $A = \{"Hit", "Stand"\}$

#pause

$PP(s'|s, a)$ определена правилами блэкджека

#pause

*Reward:*
- После Stand: $r = +1$ (выигрыш), $0$ (ничья), $-1$ (проигрыш)
- После Hit: $r = 0$ (промежуточная награда), или конец эпизода с финальной наградой

#pause

*Discount factor:* $gamma = 1$ (задача с конечным горизонтом)

== Реальный код: среда #emoji.robot

```python
import numpy as np

class BlackjackEnv:
    def __init__(self):
        self.reset()
    
    def reset(self):
        """Начало игры: выдаём по 2 карты"""
        self.player_hand = self._deal(2)
        self.dealer_hand = self._deal(2)
        return self._get_state(), {}
    
    def _deal(self, n):
        """Выдать n случайных карт"""
        cards = np.random.randint(1, 14, n)
        return cards  # 1-13, где 11=J, 12=Q, 13=K
    
    def _hand_value(self, hand):
        """Вычислить значение руки (с учётом Ace)"""
        value = 0
        aces = 0
        for card in hand:
            if card >= 11:
                value += 10
            elif card == 1:
                aces += 1
                value += 11
            else:
                value += card
        
        # Адаптировать Ace если нужно
        while value > 21 and aces > 0:
            value -= 10
            aces -= 1
        
        return value
    
    def _get_state(self):
        """Вернуть текущее состояние"""
        player_sum = self._hand_value(self.player_hand)
        dealer_card = self.dealer_hand[0]
        usable_ace = int(any(c == 1 for c in self.player_hand))
        return (player_sum, dealer_card, usable_ace)
    
    def step(self, action):
        """action: 0=Hit, 1=Stand"""
        if action == 0:  # Hit
            self.player_hand = np.append(
                self.player_hand, 
                np.random.randint(1, 14)
            )
            player_sum = self._hand_value(self.player_hand)
            
            if player_sum > 21:
                return self._get_state(), -1, True, {}
            else:
                return self._get_state(), 0, False, {}
        
        else:  # Stand
            # Дилер автоматически играет
            while self._hand_value(self.dealer_hand) < 17:
                self.dealer_hand = np.append(
                    self.dealer_hand, 
                    np.random.randint(1, 14)
                )
            
            player_sum = self._hand_value(self.player_hand)
            dealer_sum = self._hand_value(self.dealer_hand)
            
            if dealer_sum > 21:
                reward = 1
            elif player_sum > dealer_sum:
                reward = 1
            elif player_sum == dealer_sum:
                reward = 0
            else:
                reward = -1
            
            return self._get_state(), reward, True, {}
```

== Реальный код: Q-Learning агент 🧠

```python
class QLearningAgent:
    def __init__(self, lr=0.1, gamma=0.99, eps=0.1):
        self.alpha = lr
        self.gamma = gamma
        self.epsilon = eps
        self.Q = {}
    
    def get_q(self, state, action):
        return self.Q.get((state, action), 0)
    
    def set_q(self, state, action, value):
        self.Q[(state, action)] = value
    
    def choose_action(self, state, training=True):
        if training and np.random.random() < self.epsilon:
            return np.random.randint(0, 2)
        else:
            q0 = self.get_q(state, 0)
            q1 = self.get_q(state, 1)
            return 0 if q0 >= q1 else 1
    
    def update(self, s, a, r, s_next, done):
        q_curr = self.get_q(s, a)
        q_next = 0 if done else max(
            self.get_q(s_next, 0),
            self.get_q(s_next, 1)
        )
        q_new = q_curr + self.alpha * (
            r + self.gamma * q_next - q_curr
        )
        self.set_q(s, a, q_new)
    
    def train(self, env, episodes=10000):
        rewards = []
        for ep in range(episodes):
            state, _ = env.reset()
            total_r = 0
            while True:
                action = self.choose_action(state, True)
                s_next, reward, done, _ = env.step(action)
                self.update(state, action, reward, 
                           s_next, done)
                total_r += reward
                if done:
                    break
                state = s_next
            rewards.append(total_r)
        return rewards
```

== Обучение и результаты #emoji.chart.up

```python
# Инициализировать окружение и агента
env = BlackjackEnv()
agent = QLearningAgent(lr=0.1, gamma=0.99, eps=0.1)

# Обучить на 100k эпизодов
rewards = agent.train(env, episodes=100000)

# Оценить на тестовом сете
test_rewards = []
for _ in range(10000):
    state, _ = env.reset()
    while True:
        action = agent.choose_action(state, False)
        state, reward, done, _ = env.step(action)
        if done:
            test_rewards.append(reward)
            break
```

== Анализ оптимальной политики 🤔

*Полученная политика должна быть близка к классической стратегии:*

- Если рука < 12: всегда Hit
- Если рука 12-16: Hit, если карта дилера 7-A, иначе Stand
- Если рука 17+: всегда Stand

#pause

*Обучение сходится примерно за 10k-20k эпизодов.*

#pause

#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Метрика*], [*Значение*], [*Интерпретация*],
    ),
    "Средняя награда", "~0.01-0.05", "Небольшое преимущество",
    "Max Q-значение", "~0.5-1.0", "Хорошие состояния",
    "Min Q-значение", "~-1.0", "Плохие состояния",
  )
]

= Exploration vs Exploitation #emoji.shopping

== The Exploration-Exploitation Dilemma #emoji.warning

*Проблема:* Как балансировать:
- *Exploitation* – использовать текущие знания (выбирать лучшее действие)
- *Exploration* – исследовать новые действия (найти потенциально лучшие)

#pause

*Пример:* ресторан
- Exploit: ходить в любимый ресторан (уверены что вкусно)
- Explore: пробовать новый ресторан (может быть лучше!)

#pause

#align(center)[#emoji.warning Если только Exploit → пропустим оптимальное решение]
#align(center)[#emoji.warning Если только Explore → тратим много времени впустую]

== ε-Greedy Strategy 🎲

*ε-greedy* – с вероятностью $epsilon$ выбирать случайное действие, иначе best action.

#align(center)[
  $a_t = cases(
    "случайное " a "с вероятностью " epsilon,
    arg max_a Q(s_t, a) "с вероятностью " (1 - epsilon)
  )$
]

#pause

*Свойства:*
- Просто реализовать
- $epsilon = 0.1$ часто хороший выбор
- Стабильна, но может медленно сходиться

#pause

*Можно также использовать decay:* $epsilon_t = epsilon_0 \cdot (1 - t/T)$

== Upper Confidence Bound (UCB) #emoji.star

*UCB* – выбирать действие с максимальным upper confidence bound:

#align(center)[
  $a_t = arg max_a [ Q(a) + c sqrt(ln N_t / N_a)]$
]

где:
- $Q(a)$ – средняя награда действия $a$
- $N_a$ – количество раз выбирали действие $a$
- $N_t$ – общее количество шагов
- $c$ – параметр исследования

#pause

*Чаво:* действия которые часто выбирались → меньше бонус за исследование.

#pause

#align(center)[💡 UCB часто лучше ε-greedy, но сложнее реализовать]

== Thompson Sampling 🎲

*Thompson Sampling* – выбирать действие, которое с наибольшей вероятностью оптимально.

#pause

*Алгоритм:*
1. Для каждого действия $a$: выборка из posterior $Q(a) ~ P(Q_a | "история")$
2. Выбрать действие с максимальной выборкой

#pause

*Преимущества:*
- Хорошо работает на практике

#pause

*Недостатки:*
- Нужно оценивать posterior (сложнее чем ε-greedy)

== Сравнение стратегий #emoji.chart.up

*На практике:*
- Для простых задач: ε-greedy достаточно
- Для сложных/состязательных: UCB или Thompson Sampling

= Итоги и дальнейшее развитие #emoji.flag

== Классификация методов

#image("/assets/image-20.png")

== Summary

1. *MDP* – математическая формулировка проблемы RL
   - State, Action, Reward, Transition Probability

2. *Bellman Equations* – фундаментальные уравнения для оптимальности
   - Используются во всех RL алгоритмах

3. *Value-based методы* – Q-Learning для табличного RL
   - Простой, но эффективный подход

4. *Policy-based методы* – напрямую оптимизировать политику
   - Нужны для непрерывных действий

5. *Exploration-Exploitation* – критический баланс
   - ε-greedy, UCB, Thompson Sampling

== Ограничения табличного RL #emoji.warning

*Проблемы:*
- *Curse of Dimensionality* – число состояний экспоненциально растёт
- Блэкджек имеет ~200 состояний (легко)
- Атари игры: $256^{84 x 84}$ пикселей (невозможно!)

#pause

- *Медленное обучение* – нужно посетить каждое состояние много раз
- *Обобщение* – Q-таблица не обобщает на новые состояния

#pause

#align(center)[#emoji.arrow Решение: Deep RL (использовать нейросети)]

== Deep RL: первый взгляд 🧠

*DQN (Deep Q-Network):*
- Заменить Q-таблицу на нейросеть
- Выход: $Q(s, a; theta) = "MLP"(s) -> [Q(s, a_1), ..., Q(s, a_n)]$

#pause

*Ключевые инновации:*
- *Experience Replay* – сохранять и переиспользовать опыт
- *Target Network* – отдельная сеть для стабильности
- *Loss function:* $cal{L}(theta) = (r + gamma max_{a'} Q(s', a'; theta^-) - Q(s, a; theta))^2$

#pause

*Другие Deep RL алгоритмы:*
- *A3C* (Actor-Critic) – комбинирует Value и Policy методы
- *PPO* (Proximal Policy Optimization) – стабильный Policy Gradient
- *AlphaGo* – комбинирует Tree Search и Deep Neural Networks

== Практические советы 💡

1. *Начните с простого*:
   - Сначала табличный RL (блэкджек, gridworld)
   - Потом Deep RL

2. *Гиперпараметры важны*:
   - Learning rate $alpha$
   - Discount factor $gamma$
   - Exploration rate $epsilon$
   - Тестируйте разные значения!

3. *Визуализируйте обучение*:
   - График cumulative reward
   - Визуализируйте политику на доске
   - Помогает отладке

4. *Используйте открытые фреймворки*:
   - OpenAI Gym/Gymnasium (окружения)
   - Stable Baselines3 (алгоритмы)
   - TensorFlow/PyTorch (для Deep RL)

== Что дальше? #emoji.arrow

*Для практики:*
- Реализовать Q-Learning на других простых задачах (GridWorld, Taxi)
- Исследовать другие exploration strategies
- Попробовать Policy Gradient (REINFORCE)

#pause

*Следующий уровень:*
- Deep RL: DQN, A3C, PPO
- Multi-agent RL
- Transfer Learning в RL
- Meta-Learning (learning to learn)

#pause

#align(center)[#text(size: 32pt)[🚀 Reinforcement Learning – это будущее AI!]]

#focus-slide([Вопросы? #emoji.face.triumph])

#focus-slide(["Спасибо за внимание!"])
