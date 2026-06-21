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
    title: [4. Deep Learning],
    subtitle: [Нейронные сети и PyTorch],
    author: config.author,
    date: datetime.today().display(),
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

#outline(title: "Содержание" + emoji.brain, indent: 1em, depth: 1)

= Контрольная #emoji.clock

== Варианты

#columns(2, gutter: 1.5em)[
  #text(size: 13pt)[
  Вариант 1

    *1*. Что предсказывает логистическая регрессия: вероятность или класс? Объясните кратко, как получаeтся итоговый класс у этой модели.

    *2*. Почему в задаче регрессии нельзя использовать метрику accuracy? Приведите пример, когда `MAE` = 2, а `RMSE` = 3 — в чём разница между этими метриками?

    *3*. Объясните, зачем нужна кросс-валидация и почему она лучше простого разбиения на train/test. Что означает 5-stratified-kfold cross-validation?

    *4*. Чем принципиально отличается Random Forest от Бустинга? Какой из них обычно быстрее обучается и почему? ExtraTrees?)

    *5\**. Представьте, что у вас есть три модели:
    - Модель A (логистическая регрессия) — стабильна, но слабая,
    - Модель B (градиентный бустинг) — точна, но переобучается,
    - Модель C (случайный лес) — устойчива к шуму, но медленна.
    Как вы построите стекинг, чтобы получить максимальное качество и устойчивость? Какую модель поставить на втором уровне?
  ]

  #colbreak()

  #text(size: 13pt)[
  Вариант 2

    *1*. Какой функционал потерь (_loss function_) минимизирует линейная регрессия в стандартном случае? А логистическая регрессия?

    *2*. В задаче бинарной классификации у вас всего 50 положительных и 950 отрицательных примеров. Почему accuracy может ввести в заблуждение? Какие метрики вы предложите использовать вместо неё и почему?

    *3*. Почему при использовании кросс-валидации нельзя делать предобработку (например, масштабирование) до разбиения на фолды? Что может пойти не так?

    *4*. Чем принципиально отличается Random Forest от Бустинга? Какой из них обычно быстрее обучается и почему? ExtraTrees?)

    *5\**. У вас есть два ансамбля:
    - Voting (hard voting) из трёх моделей с accuracy ≈ 0.75, 0.76, 0.77,
    - Stacking с линейной регрессией как мета-моделью на тех же трёх моделях.
    В каком случае stacking почти наверняка будет лучше voting, а в каком — почти не даст прироста? Обоснуйте с точки зрения корреляции ошибок моделей.
  ]
]


= Введение в Deep Learning #emoji.brain

== Что такое Deep Learning? #emoji.lightbulb

Deep Learning (глубокое обучение) — это подмножество машинного обучения, основанное на искусственных нейронных сетях с несколькими слоями (отсюда "глубокое").

#pause

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Традиционное ML*], [*Deep Learning*],
    ),
    "Требует feature engineering", "Автоматически извлекает признаки",
    "Работает с табличными данными", "Работает с изображениями, текстом, звуком",
    "Интерпретируемо", "Черный ящик",
    "Быстрое обучение", "Требует много данных и времени",
    "Меньше параметров", "Миллионы/миллиарды параметров"
  )
]

== Зачем нужны нейронные сети? #emoji.rocket

#wrap-content([
  - *Универсальность*: работают с любыми типами данных
  - *Автоматическое извлечение признаков*: не нужно вручную создавать features
  - *Состояние искусства*: лучшие результаты в компьютерном зрении, NLP, speech recognition
  - *Масштабируемость*: чем больше данных, тем лучше работает
], [
  #figure(
    box(
      image("../../assets/mems/big_brain.jpg", height: 10cm),
      clip: true,
      radius: 20pt
    )
  )
])

== Применения #emoji.computer

#align(center)[
  #grid(
    columns: 2,
    gutter: 20pt,
    [*Компьютерное зрение* \
    Распознавание объектов, сегментация, генерация изображений],
    [*Обработка текста* \
    Перевод, чат-боты, анализ тональности],
    [*Обработка речи* \
    Распознавание речи, синтез голоса],
    [*Рекомендательные системы* \
    Персонализация контента, рекомендации товаров]
  )
]

= История нейронных сетей #emoji.clock

== Краткая хронология #emoji.scroll

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Год*], [*Событие*],
    ),
    "1943", "Модель МакКаллока-Питтса (первая математическая модель нейрона)",
    "1958", "Перцептрон Розенблатта",
    "1986", "Backpropagation (обратное распространение ошибки)",
    "1998", "LeNet-5 для распознавания цифр",
    "2012", "AlexNet — прорыв в ImageNet",
    "2014", "GAN (Generative Adversarial Networks)",
    "2017", "Transformer архитектура",
    "2020", "GPT-3, большие языковые модели"
  )
]

== Зимы и бумы AI #emoji.snowflake #emoji.fire

#align(center)[
  #text(size: 30pt)[*AI Winters* (1960-е, 1980-е)] \
  #text(size: 20pt)[Ограничения вычислительных мощностей, недостаток данных]
  
  #v(1em)
  
  #text(size: 30pt)[*AI Spring* (2010-е — сейчас)] \
  #text(size: 20pt)[GPU, большие датасеты, новые архитектуры]
]

= Математические основы #emoji.scales

== Нейрон как математическая функция #emoji.brain

Простейший нейрон (перцептрон):

#align(center)[
  $ y = f(sum_(i=1)^n w_i x_i + b) $
]

где:
- $x_i$ — входные признаки
- $w_i$ — веса (weights)
- $b$ — смещение (bias)
- $f$ — функция активации

== Функции активации #emoji.cablecar

#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Функция*], [*Формула*], [*Применение*],
    ),
    "Sigmoid", $sigma(x) = 1/(1+e^(-x))$, "Бинарная классификация",
    "Tanh", $tanh(x) = (e^x - e^(-x))/(e^x + e^(-x))$, "Центрированные выходы",
    "ReLU", $"ReLU"(x) = max(0, x)$, "Скрытые слои (самая популярная 10 лет назад)",
    "Softmax", $"softmax"(x_i) = e^(x_i) / sum_j e^(x_j)$, "Многоклассовая классификация"
  )
]

== Архитектура нейронной сети #emoji.house

#focus-slide("Слоистая структура")

#let neuron(pos, label, tint: white, ..args) = node(
	pos, align(center, label),
	width: 10mm,
	height: 10mm,
	fill: tint.lighten(70%),
	stroke: 2pt + tint.darken(30%),
	corner-radius: 5mm,
	..args,
)

#slide(repeat: 4, self => {
  let (uncover, only, alternatives) = utils.methods(self)
  diagram(
    spacing: 5pt,
    cell-size: (5mm, 7mm),
    edge-stroke: 0.8pt,
    mark-scale: 100%,

    // Input Layer (3 нейрона)
    neuron((0, -1), [$x_1$], tint: green),
    neuron((0, 0), [$x_2$], tint: green),
    neuron((0, 1), [$x_3$], tint: green),

    pause,

    // Hidden Layer 1 (4 нейрона)
    neuron((3, -1.5), [$h_1$], tint: blue),
    neuron((3, -0.5), [$h_2$], tint: blue),
    neuron((3, 0.5), [$h_3$], tint: blue),
    neuron((3, 1.5), [$h_4$], tint: blue),

    pause,

    // Hidden Layer 2 (3 нейрона)
    neuron((6, -1), [$h_5$], tint: blue),
    neuron((6, 0), [$h_6$], tint: blue),
    neuron((6, 1), [$h_7$], tint: blue),

    // Output Layer (2 нейрона)
    neuron((9, -0.5), [$y_1$], tint: red),
    neuron((9, 0.5), [$y_2$], tint: red),

    pause,

    // Связи от Input к Hidden 1
    edge((0, -1), (3, -1.5), "-|>"),
    edge((0, -1), (3, -0.5), "-|>"),
    edge((0, -1), (3, 0.5), "-|>"),
    edge((0, -1), (3, 1.5), "-|>"),
    edge((0, 0), (3, -1.5), "-|>"),
    edge((0, 0), (3, -0.5), "-|>"),
    edge((0, 0), (3, 0.5), "-|>"),
    edge((0, 0), (3, 1.5), "-|>"),
    edge((0, 1), (3, -1.5), "-|>"),
    edge((0, 1), (3, -0.5), "-|>"),
    edge((0, 1), (3, 0.5), "-|>"),
    edge((0, 1), (3, 1.5), "-|>"),

    // Связи от Hidden 1 к Hidden 2
    edge((3, -1.5), (6, -1), "-|>"),
    edge((3, -1.5), (6, 0), "-|>"),
    edge((3, -1.5), (6, 1), "-|>"),
    edge((3, -0.5), (6, -1), "-|>"),
    edge((3, -0.5), (6, 0), "-|>"),
    edge((3, -0.5), (6, 1), "-|>"),
    edge((3, 0.5), (6, -1), "-|>"),
    edge((3, 0.5), (6, 0), "-|>"),
    edge((3, 0.5), (6, 1), "-|>"),
    edge((3, 1.5), (6, -1), "-|>"),
    edge((3, 1.5), (6, 0), "-|>"),
    edge((3, 1.5), (6, 1), "-|>"),

    // Связи от Hidden 2 к Output
    edge((6, -1), (9, -0.5), "-|>"),
    edge((6, -1), (9, 0.5), "-|>"),
    edge((6, 0), (9, -0.5), "-|>"),
    edge((6, 0), (9, 0.5), "-|>"),
    edge((6, 1), (9, -0.5), "-|>"),
    edge((6, 1), (9, 0.5), "-|>"),
  )
})

== Forward Pass (Прямой проход) #emoji.arrow

Для каждого слоя:

#align(center)[
  $z^((l)) = W^((l)) a^((l-1)) + b^((l))$
  
  $a^((l)) = f(z^((l)))$
]

где:
- $z^((l))$ — взвешенная сумма слоя $l$
- $a^((l))$ — активированные значения слоя $l$
- $W^((l))$ — матрица весов слоя $l$
- $b^((l))$ — bias

= Обучение нейронных сетей #emoji.rainbow

== Функция потерь (Loss Function) #emoji.anchor

Измеряет, насколько предсказания модели отличаются от истинных значений.

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Задача*], [*Loss Function*],
    ),
    "Регрессия", [MSE: $ L = 1/n sum_(i=1)^n (y_i - hat(y)_i)^2 $],
    "Бинарная классификация", [Binary Cross-Entropy: \ $ L = -1/n sum_(i=1)^n [y_i log(hat(y)_i) + (1-y_i) log(1-hat(y)_i)] $],
    "Многоклассовая классификация", [Cross-Entropy: $ L = -1/n sum_(i=1)^n sum_(c=1)^C y_(i,c) log(hat(y)_(i,c))$]
  )
]

== Оптимизация: Gradient Descent #emoji.mountain

Цель: минимизировать функцию потерь $L(theta)$

#align(center)[
  $theta_(t+1) = theta_t - alpha nabla_theta L(theta_t)$
]

где:
- $alpha$ — learning rate (скорость обучения)
- $nabla_theta L$ — градиент функции потерь

#pause

#align(center)[
  #text(size: 25pt)[*Идея*: двигаемся в направлении, противоположном градиенту]
]

== Chain Rule (Правило цепочки) #emoji.chain

Для вычисления градиентов в сложных функциях:

#align(center)[
  Если $y = f(g(x))$, то:
  
  $(d y)/(d x) = (d y)/(d g) dot (d g)/(d x)$
]

#pause

Для нейронных сетей с несколькими слоями:

#align(center)[
  $(partial L)/(partial w_(i j)^((l))) = (partial L)/(partial a_j^((l))) dot (partial a_j^((l)))/(partial z_j^((l))) dot (partial z_j^((l)))/(partial w_(i j)^((l)))$
]

== Backpropagation (Обратное распространение) #emoji.brain

Алгоритм для эффективного вычисления градиентов:

#focus-slide("Как работает Backpropagation?")

#figure(image("/assets/image-9.png"))

== Шаги Backpropagation

1. *Forward Pass*: вычисляем выходы всех слоев
#pause

2. *Вычисляем градиент на выходе*: $(partial L)/(partial a^((L)))$
#pause

3. *Распространяем назад*: для каждого слоя $l$ от $L$ до $1$:
   - Вычисляем $(partial L)/(partial z^((l)))$
   - Вычисляем $(partial L)/(partial W^((l)))$ и $(partial L)/(partial b^((l)))$
#pause

4. *Обновляем веса*: $W^((l)) = W^((l)) - alpha (partial L)/(partial W^((l)))$

== Варианты Gradient Descent #emoji.gear

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Тип*], [*Описание*],
    ),
    "Batch GD", "Использует весь датасет для одного обновления",
    "Stochastic GD", "Использует один пример за раз",
    "Mini-batch GD", "Использует небольшую выборку (32-512 примеров) — *самый популярный*"
  )
]

== Оптимизаторы #emoji.rocket

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Оптимизатор*], [*Особенности*],
    ),
    "SGD", "Базовый градиентный спуск",
    "Momentum", "Учитывает предыдущие градиенты",
    "Adam", "Адаптивный learning rate — *самый популярный*",
    "RMSprop", "Адаптивный для RNN"
  )
]

= Введение в PyTorch #emoji.fire

== Что такое PyTorch? #emoji.fire

#link("https://pytorch.org/")[PyTorch] — это библиотека для глубокого обучения, разработанная Facebook (Meta).

#pause

- *Динамические графы вычислений*: гибкость в построении моделей
- *Python-first*: интуитивный API
- *Автоматическое дифференцирование*: автоматически вычисляет градиенты
- *GPU поддержка*: ускорение вычислений
- *Активное сообщество*: множество готовых моделей

#pagebreak()

#figure(
  box(
    image("../../assets/mems/big_brain.jpg", height: 10cm),
    clip: true,
    radius: 20pt
  )
)

== Основные концепции #emoji.computer

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Концепция*], [*Описание*],
    ),
    [*Tensor*], "Многомерный массив (как numpy array, но с GPU)",
    [*Autograd*], "Автоматическое вычисление градиентов",
    [*nn.Module*], "Базовый класс для всех нейронных сетей",
    [*Optimizer*], "Алгоритмы оптимизации (SGD, Adam, etc.)",
    [*Loss Function*], "Функции потерь (MSE, CrossEntropy, etc.)"
  )
]

== Tensor — основа PyTorch #emoji.computer

```python
import torch

# Создание тензора
x = torch.tensor([1.0, 2.0, 3.0])
print(x)

# Тензор с градиентами
x = torch.tensor([1.0, 2.0, 3.0], requires_grad=True)
print(x.requires_grad)  # True

# Операции с тензорами
y = x ** 2
z = y.mean()
print(z)  # tensor(4.6667, grad_fn=<MeanBackward0>)
```

== Автоматическое дифференцирование #emoji.sparkles

```python
# Вычисляем градиенты
z.backward()

# Градиенты хранятся в .grad
print(x.grad)  # tensor([0.6667, 1.3333, 2.0000])

# Это градиент d(z)/d(x) = d(mean(x²))/d(x) = 2x/3
```

= Создание нейронных сетей в PyTorch #emoji.brain

== Простая сеть: nn.Sequential #emoji.ruler

```python
import torch.nn as nn

# Простая сеть для классификации
model = nn.Sequential(
    nn.Linear(784, 128),  # Полносвязный слой: 784 -> 128
    nn.ReLU(),            # Функция активации
    nn.Linear(128, 64),   # 128 -> 64
    nn.ReLU(),
    nn.Linear(64, 10),    # 64 -> 10 (10 классов)
    nn.Softmax(dim=1)     # Вероятности классов
)

print(model)
```

== Сеть через nn.Module #emoji.computer

Более гибкий способ:

```python
class SimpleNet(nn.Module):
    def __init__(self, input_size, hidden_size, num_classes):
        super(SimpleNet, self).__init__()
        self.fc1 = nn.Linear(input_size, hidden_size)
        self.relu = nn.ReLU()
        self.fc2 = nn.Linear(hidden_size, num_classes)
    
    def forward(self, x):
        out = self.fc1(x)
        out = self.relu(out)
        out = self.fc2(out)
        return out

# Создание модели
model = SimpleNet(input_size=784, hidden_size=128, num_classes=10)
```

== Обучение модели #emoji.brain

```python
# Определяем loss и optimizer
criterion = nn.CrossEntropyLoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.001)

# Training loop
for epoch in range(num_epochs):
    for batch_idx, (data, targets) in enumerate(train_loader):
        # Forward pass
        outputs = model(data)
        loss = criterion(outputs, targets)
        
        # Backward pass
        optimizer.zero_grad()  # Обнуляем градиенты
        loss.backward()        # Вычисляем градиенты
        optimizer.step()       # Обновляем веса

        # zero → backward → step
        
        if batch_idx % 100 == 0:
            print(f'Epoch {epoch}, Batch {batch_idx}, Loss: {loss.item()}')
```

== Полный пример: MNIST #emoji.computer

```python
import torch
import torch.nn as nn
import torch.optim as optim
from torchvision import datasets, transforms

# Загрузка данных
transform = transforms.Compose([
    transforms.ToTensor(),
    transforms.Normalize((0.1307,), (0.3081,))
])

train_dataset = datasets.MNIST(
    root='./data', train=True, download=True, transform=transform
)
train_loader = torch.utils.data.DataLoader(
    train_dataset, batch_size=64, shuffle=True
)

# Модель
class MNISTNet(nn.Module):
    def __init__(self):
        super().__init__()
        self.fc1 = nn.Linear(28*28, 128)
        self.fc2 = nn.Linear(128, 64)
        self.fc3 = nn.Linear(64, 10)
        self.relu = nn.ReLU()
    
    def forward(self, x):
        x = x.view(-1, 28*28)  # Flatten
        x = self.relu(self.fc1(x))
        x = self.relu(self.fc2(x))
        x = self.fc3(x)
        return x

model = MNISTNet()
criterion = nn.CrossEntropyLoss()
optimizer = optim.Adam(model.parameters(), lr=0.001)

# Обучение
for epoch in range(5):
    for batch_idx, (data, target) in enumerate(train_loader):
        optimizer.zero_grad()
        output = model(data)
        loss = criterion(output, target)
        loss.backward()
        optimizer.step()
```

== Полезные слои PyTorch #emoji.gear

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Слой*], [*Описание*],
    ),
    "nn.Linear", "Полносвязный слой",
    "nn.Conv2d", "Сверточный слой (для изображений)",
    "nn.LSTM / nn.GRU", "Рекуррентные слои (для последовательностей)",
    "nn.BatchNorm, nn.LayerNorm", "Нормализация батча / слоя",
    "nn.Dropout", "Регуляризация (предотвращение переобучения)",
    "nn.MaxPool2d / nn.AvgPool2d", "Пулинг слои"
  )
]

= Практические советы #emoji.lightbulb

== Гиперпараметры #emoji.gear

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Параметр*], [*Типичные значения*],
    ),
    "Learning Rate", "0.001 (Adam), 0.01 (SGD)",
    "Batch Size", "32, 64, 128, 256",
    "Количество эпох", "10-100+ (зависит от задачи)",
    "Размер скрытых слоев", "128, 256, 512, 1024",
  )
]

== Переобучение (Overfitting) #emoji.warning

Признаки:
- Training loss уменьшается, validation loss растет
- Модель запоминает данные вместо обобщения

#pause

Решения:
- *Dropout*: случайное отключение нейронов #emoji.face.shush
- *Early Stopping*: остановка при росте validation loss
- *Регуляризация*: L1/L2 regularization
- *Data Augmentation*: увеличение датасета
- *Batch Normalization*: нормализация активаций

== Отладка обучения #emoji.microscope

#wrap-content([
  - Проверяйте, что loss уменьшается
  - Визуализируйте градиенты (могут быть слишком большими/маленькими)
  - Используйте learning rate scheduler #emoji.face.shush
  - Сохраняйте чекпоинты модели
  - Логируйте метрики (accuracy, F1-score и т.д.)
], [
  #figure(
    box(
      image("../../assets/mems/big_brain.jpg", height: 10cm),
      clip: true,
      radius: 20pt
    )
  )
])

= Итоги #emoji.camera.flash

== Что мы изучили #emoji.brain

- Теорию нейронных сетей и их математические основы
#pause
- Как работают forward pass и backpropagation
#pause
- Chain rule и вычисление градиентов
#pause
- Основы PyTorch: тензоры, autograd, nn.Module
#pause
- Создание и обучение простых нейронных сетей

#focus-slide([Вопросы?])

#focus-slide([Спасибо за внимание! #emoji.face.hug])

