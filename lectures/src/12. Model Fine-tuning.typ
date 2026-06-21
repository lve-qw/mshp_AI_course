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
    title: [12. Model Fine-tuning],
    subtitle: [Hard Tuning, Fine Tuning, Transfer Learning],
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

#outline(title: [Содержание] + emoji.brain, indent: 1em, depth: 1)

= Введение в дообучение #emoji.rocket

== Что такое дообучение? #emoji.lightbulb

*Дообучение* (Fine-tuning) — это процесс адаптации уже обученной модели к новой задаче с использованием собственного датасета.

#pause

*Основная идея:*
- Берём модель, обученную на большом датасете (например, ImageNet для компьютерного зрения)
- Адаптируем её к нашей специфической задаче
- Используем частичное переиспользование знаний модели

#pause

*Зачем это нужно?*
- Быстрое обучение на маленьких датасетах
- Лучшие результаты с ограниченными ресурсами
- Переиспользование мощных представлений, изученных на больших данных

== Основные концепции #emoji.computer

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Концепция*], [*Описание*],
    ),
    [*Pretrained Model*], "Модель, обученная на большом датасете",
    [*Transfer Learning*], "Переиспользование знаний из одной задачи для другой",
    [*Frozen Layers*], "Слои, чьи параметры не изменяются при обучении",
    [*Fine-tuning*], "Адаптация модели к новой задаче",
    [*Feature Extraction*], "Использование представлений модели как входных признаков"
  )
]

== Когда использовать дообучение? #emoji.magnify

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*Ситуация*], [*Рекомендация*],
    ),
    "Много данных, похожая задача", "Hard tuning — обучаем всю сеть",
    "Мало данных, похожая задача", "Fine tuning или Feature extraction",
    "Очень мало данных", "Feature extraction (только голова)",
    "Много данных, отличная задача", "Обучение с нуля"
  )
]

= Hard Tuning #emoji.fire

== Что такое Hard Tuning? #emoji.lightbulb

*Hard Tuning* — это подход, когда мы обучаем *все слои* нейронной сети, включая предобученные.

#pause

#align(center)[
  #figure(
    box(
      image("../../assets/mems/big_brain.jpg", height: 8cm),
      clip: true,
      radius: 20pt
    )
  )
]

== Hard Tuning: диаграмма #emoji.computer

#diagram(
  spacing: 10pt,
  cell-size: (15mm, 15mm),
  edge-stroke: 1.5pt,
  mark-scale: 100%,

  node((0, 0), "Input", width: 30mm, fill: green.lighten(60%), stroke: 1pt + green.darken(20%)),
  node((2, 0), "Conv 1", width: 25mm, fill: blue.lighten(60%), stroke: 1pt + blue.darken(20%)),
  node((4, 0), "Conv 2", width: 25mm, fill: blue.lighten(60%), stroke: 1pt + blue.darken(20%)),
  node((6, 0), "FC", width: 25mm, fill: orange.lighten(60%), stroke: 1pt + orange.darken(20%)),
  node((8, 0), "Output", width: 25mm, fill: red.lighten(60%), stroke: 1pt + red.darken(20%)),
  
  node((2, -1.5), "🔓", width: 15mm, fill: yellow.lighten(70%)),
  node((4, -1.5), "🔓", width: 15mm, fill: yellow.lighten(70%)),
  node((6, -1.5), "🔓", width: 15mm, fill: yellow.lighten(70%)),

  edge((0, 0), (2, 0), "->"),
  edge((2, 0), (4, 0), "->"),
  edge((4, 0), (6, 0), "->"),
  edge((6, 0), (8, 0), "->"),
)

#align(center)[
  🔓 = Параметры обновляются (not frozen)
]

== Когда использовать Hard Tuning? #emoji.sparkles

✅ *Используйте когда:*
- У вас достаточно данных (тысячи примеров)
- Ваша задача сильно отличается от исходной
- У вас достаточно вычислительных ресурсов
- Вы хотите максимальную гибкость

❌ *Избегайте когда:*
- У вас мало данных (переобучение)
- Ваша задача очень похожа на исходную (зачем переучивать?)
- Ограниченный бюджет по памяти и времени

== Hard Tuning: код примера #emoji.computer

```python
import torch
import torch.nn as nn
import torchvision.models as models

# Загружаем предобученную модель ResNet50
model = models.resnet50(pretrained=True)

# Меняем последний слой на нашу задачу (10 классов)
num_classes = 10
model.fc = nn.Linear(model.fc.in_features, num_classes)

# Hard Tuning: все параметры обновляются
# Это поведение по умолчанию в PyTorch
for param in model.parameters():
    param.requires_grad = True

# Создаём оптимизатор для всей сети
optimizer = torch.optim.Adam(model.parameters(), lr=0.001)

# Обучение
criterion = nn.CrossEntropyLoss()
model.train()

for epoch in range(10):
    for inputs, labels in train_loader:
        # Forward pass
        outputs = model(inputs)
        loss = criterion(outputs, labels)
        
        # Backward pass
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
```

== Hard Tuning: плюсы и минусы #emoji.scales

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*✅ Плюсы*], [*❌ Минусы*],
    ),
    "Максимальная адаптация к новой задаче", "Требует много данных",
    "Лучшие результаты на больших датасетах", "Риск переобучения на маленьких датасетах",
    "Не нужно знать архитектуру модели", "Медленнее обучается",
    "Полная гибкость в обновлении весов", "Требует больше вычислительных ресурсов"
  )
]

= Fine Tuning #emoji.gear

== Что такое Fine Tuning? #emoji.lightbulb

*Fine Tuning* — это подход, когда мы:
- Замораживаем (freeze) параметры ранних слоёв
- Обучаем (update) только параметры поздних слоёв

#pause

*Основная идея:* ранние слои изучают базовые признаки (цвета, формы, текстуры), которые универсальны для большинства задач. Поздние слои специфичны для конкретной задачи.

== Fine Tuning: диаграмма #emoji.computer

#diagram(
  spacing: 10pt,
  cell-size: (15mm, 15mm),
  edge-stroke: 1.5pt,
  mark-scale: 100%,

  node((0, 0), "Input", width: 30mm, fill: green.lighten(60%), stroke: 1pt + green.darken(20%)),
  node((2, 0), "Conv 1", width: 25mm, fill: blue.lighten(60%), stroke: 1pt + blue.darken(20%)),
  node((4, 0), "Conv 2", width: 25mm, fill: blue.lighten(60%), stroke: 1pt + blue.darken(20%)),
  node((6, 0), "FC", width: 25mm, fill: orange.lighten(60%), stroke: 1pt + orange.darken(20%)),
  node((8, 0), "Output", width: 25mm, fill: red.lighten(60%), stroke: 1pt + red.darken(20%)),
  
  node((2, -1.5), "🔒", width: 15mm, fill: gray.lighten(30%)),
  node((4, -1.5), "🔒", width: 15mm, fill: gray.lighten(30%)),
  node((6, -1.5), "🔓", width: 15mm, fill: yellow.lighten(70%)),

  edge((0, 0), (2, 0), "->"),
  edge((2, 0), (4, 0), "->"),
  edge((4, 0), (6, 0), "->"),
  edge((6, 0), (8, 0), "->"),
)

#align(center)[
  🔒 = Frozen (не обновляются) | 🔓 = Trainable (обновляются)
]

== Когда использовать Fine Tuning? #emoji.sparkles

✅ *Используйте когда:*
- У вас среднее количество данных (сотни-тысячи примеров)
- Ваша задача похожа на исходную
- Хотите баланс между скоростью обучения и качеством
- Ограниченный бюджет по памяти

❌ *Избегайте когда:*
- Ваша задача полностью отличается
- У вас очень мало данных (даже для поздних слоёв)
- Нужна максимальная скорость обучения

== Fine Tuning: код примера #emoji.computer

```python
import torch
import torch.nn as nn
import torchvision.models as models

# Загружаем предобученную модель
model = models.resnet50(pretrained=True)
model.fc = nn.Linear(model.fc.in_features, 10)

# Fine Tuning: замораживаем ранние слои
for name, param in model.named_parameters():
    if "layer4" not in name and "fc" not in name:
        param.requires_grad = False

# Проверяем какие параметры обновляются
for name, param in model.named_parameters():
    if param.requires_grad:
        print(f"✓ {name} will be trained")

# Обучаем только параметры layer4 и fc
trainable_params = [p for p in model.parameters() 
                    if p.requires_grad]
optimizer = torch.optim.Adam(trainable_params, lr=0.001)

# Обучение (точно так же как раньше)
criterion = nn.CrossEntropyLoss()
model.train()

for epoch in range(10):
    for inputs, labels in train_loader:
        outputs = model(inputs)
        loss = criterion(outputs, labels)
        
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
```

== Fine Tuning: дополнительные техники #emoji.lightbulb

*1. Progressive unfreezing* — постепенно разморозить слои:
```python
# Сначала обучаем только fc
for param in model.fc.parameters():
    param.requires_grad = True
# ... обучение ...

# Потом разморозим layer4
for param in model.layer4.parameters():
    param.requires_grad = True
# ... обучение ...
```

*2. Discriminative learning rates* — разные скорости обучения для разных слоёв:
```python
from torch.optim import SGD

param_groups = [
    {"params": model.layer1.parameters(), "lr": 0.0001},
    {"params": model.layer2.parameters(), "lr": 0.0005},
    {"params": model.layer3.parameters(), "lr": 0.001},
    {"params": model.layer4.parameters(), "lr": 0.005},
    {"params": model.fc.parameters(), "lr": 0.01},
]
optimizer = SGD(param_groups, momentum=0.9)
```

== Fine Tuning: плюсы и минусы #emoji.scales

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*✅ Плюсы*], [*❌ Минусы*],
    ),
    "Хороший баланс скорости и качества", "Требует выбора какие слои замораживать",
    "Требует меньше данных чем Hard Tuning", "Может быть медленнее из-за заморозки",
    "Меньше риск переобучения", "Менее гибкий чем Hard Tuning",
    "Быстрее обучается", "Нужно экспериментировать с архитектурой"
  )
]

= Transfer Learning: Hidden Representations #emoji.sparkles

== Что такое Feature Extraction? #emoji.lightbulb

*Feature Extraction* (извлечение признаков) — это подход, когда:
- Полностью замораживаем всю предобученную сеть
- Берём представление (activation) со скрытого слоя
- Обучаем только небольшую "голову" (head) для нашей задачи

#pause

*Основная идея:* Предобученная сеть уже изучила мощные представления. Мы используем их как готовые признаки и обучаем только финальный классификатор.

== Feature Extraction: диаграмма #emoji.computer

#diagram(
  spacing: 10pt,
  cell-size: (15mm, 15mm),
  edge-stroke: 1.5pt,
  mark-scale: 100%,

  node((0, 0), "Input", width: 30mm, fill: green.lighten(60%), stroke: 1pt + green.darken(20%)),
  node((2, 0), "Conv 1", width: 25mm, fill: blue.lighten(60%), stroke: 1pt + blue.darken(20%)),
  node((4, 0), "Conv 2", width: 25mm, fill: blue.lighten(60%), stroke: 1pt + blue.darken(20%)),
  node((6, 0), "Conv 3", width: 25mm, fill: blue.lighten(60%), stroke: 1pt + blue.darken(20%)),
  node((8, 0), "New Head", width: 25mm, fill: orange.lighten(60%), stroke: 1pt + orange.darken(20%)),
  node((10, 0), "Output", width: 25mm, fill: red.lighten(60%), stroke: 1pt + red.darken(20%)),
  
  node((2, -1.5), "🔒", width: 15mm, fill: gray.lighten(30%)),
  node((4, -1.5), "🔒", width: 15mm, fill: gray.lighten(30%)),
  node((6, -1.5), "🔒", width: 15mm, fill: gray.lighten(30%)),
  node((8, -1.5), "🔓", width: 15mm, fill: yellow.lighten(70%)),

  edge((0, 0), (2, 0), "->"),
  edge((2, 0), (4, 0), "->"),
  edge((4, 0), (6, 0), "->"),
  edge((6, 0), (8, 0), "->"),
  edge((8, 0), (10, 0), "->"),
)

#align(center)[
  Всё замножено (frozen) кроме новой голова
]

== Когда использовать Feature Extraction? #emoji.sparkles

✅ *Используйте когда:*
- У вас очень мало данных (сотни примеров)
- Ваша задача отличается от исходной
- Максимально быстрое обучение требуется
- Минимальные вычислительные ресурсы

❌ *Избегайте когда:*
- У вас много данных (зачем не использовать Fine Tuning?)
- Ваша задача очень специфична (может быть слишком жёсткие признаки)
- Нужна максимальная точность

== Feature Extraction: код примера #emoji.computer

```python
import torch
import torch.nn as nn
import torchvision.models as models

# Загружаем модель
model = models.resnet50(pretrained=True)

# Замораживаем ВСЕ слои
for param in model.parameters():
    param.requires_grad = False

# Создаём новую голову
class CustomHead(nn.Module):
    def __init__(self, input_features, num_classes):
        super().__init__()
        self.fc1 = nn.Linear(input_features, 256)
        self.relu = nn.ReLU()
        self.dropout = nn.Dropout(0.5)
        self.fc2 = nn.Linear(256, num_classes)
    
    def forward(self, x):
        x = self.fc1(x)
        x = self.relu(x)
        x = self.dropout(x)
        x = self.fc2(x)
        return x

# Заменяем FC слой на нашу голову
model.fc = CustomHead(
    input_features=model.fc.in_features,
    num_classes=10
)

# Обучаем только новую голову
optimizer = torch.optim.Adam(model.fc.parameters(), lr=0.01)

# Обучение
criterion = nn.CrossEntropyLoss()
model.train()

for epoch in range(20):
    for inputs, labels in train_loader:
        outputs = model(inputs)
        loss = criterion(outputs, labels)
        
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
```

== Feature Extraction: продвинутый пример #emoji.brain

Если нужна большая гибкость, извлекаем признаки и обучаем отдельно:

```python
# Шаг 1: Извлекаем признаки со скрытого слоя
feature_extractor = nn.Sequential(*list(model.children())[:-1])
feature_extractor.eval()

# Шаг 2: Получаем представления для всего датасета
features_list = []
labels_list = []

with torch.no_grad():
    for inputs, labels in train_loader:
        features = feature_extractor(inputs)
        features = features.view(features.size(0), -1)
        features_list.append(features)
        labels_list.append(labels)

X_train = torch.cat(features_list, dim=0)
y_train = torch.cat(labels_list, dim=0)

# Шаг 3: Обучаем простой классификатор
classifier = nn.Linear(X_train.shape[1], 10)
optimizer = torch.optim.Adam(classifier.parameters(), lr=0.01)

for epoch in range(10):
    outputs = classifier(X_train)
    loss = nn.CrossEntropyLoss()(outputs, y_train)
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()
```

== Feature Extraction: плюсы и минусы #emoji.scales

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: left,
    table.header(
      [*✅ Плюсы*], [*❌ Минусы*],
    ),
    "Очень быстрое обучение", "Менее гибкий чем Fine Tuning",
    "Требует минимум данных", "Может потерять качество",
    "Минимальные требования к памяти", "Признаки могут быть не оптимальными",
    "Меньше риск переобучения", "Нужно проверить качество признаков",
    "Можно использовать другие классификаторы", ""
  )
]

= Сравнение методов #emoji.chart

== Таблица сравнения #emoji.scroll

#align(center)[
  #text(size: 11pt)[
    #table(
      columns: (1.5cm, 2.5cm, 2.5cm, 2.5cm, 2cm),
      inset: 8pt,
      align: center,
      table.header(
        [*Критерий*], [*Hard Tuning*], [*Fine Tuning*], [*Feature Extr.*], [*С нуля*],
      ),
      "Данные", "Много", "Среднее", "Мало", "Очень много",
      "Скорость обучения", "Медленно", "Нормально", "Быстро", "Очень медленно",
      "Качество", "Отличное", "Хорошее", "Среднее", "Идеальное*",
      "Память", "Высокая", "Средняя", "Низкая", "Высокая",
      "Гибкость", "100%", "50-70%", "10%", "100%",
      "Переобучение", "Риск", "Низко", "Очень низко", "N/A"
    )
  ]
]

\* Идеальное качество только если достаточно данных

== Графическое сравнение #emoji.chart

#diagram(
  spacing: 15pt,
  cell-size: (20mm, 20mm),

  node((0, 2), "Качество", width: 30mm),
  node((0, 0), "Скорость обучения", width: 30mm),
  node((0, -2), "Требования к ОЗУ", width: 30mm),

  node((3, 2), "Hard\nTuning", width: 25mm, fill: blue.lighten(60%)),
  node((5, 2), "Fine\nTuning", width: 25mm, fill: blue.lighten(60%)),
  node((7, 2), "Feature\nExtr.", width: 25mm, fill: red.lighten(60%)),

  node((3, 0), "Feature\nExtr.", width: 25mm, fill: blue.lighten(60%)),
  node((5, 0), "Fine\nTuning", width: 25mm, fill: orange.lighten(70%)),
  node((7, 0), "Hard\nTuning", width: 25mm, fill: red.lighten(60%)),

  node((3, -2), "Feature\nExtr.", width: 25mm, fill: blue.lighten(60%)),
  node((5, -2), "Fine\nTuning", width: 25mm, fill: orange.lighten(70%)),
  node((7, -2), "Hard\nTuning", width: 25mm, fill: red.lighten(60%)),
)

= Best Practices #emoji.crown

== Рекомендации по использованию #emoji.star

1. *Начните с Feature Extraction*
   - Это базовый подход, быстрый и простой
   - Поймёте качество предобученных признаков

2. *Переходите к Fine Tuning при необходимости*
   - Если результаты не устраивают
   - Если есть достаточно данных (>=500 примеров)

3. *Hard Tuning только когда это оправдано*
   - Много данных (10000+)
   - Значительное отличие от исходной задачи

4. *Используйте низкий learning rate*
   - Для Fine Tuning: 0.0001 - 0.001
   - Для Hard Tuning: 0.00001 - 0.0001
   - Сравните с обучением с нуля (0.01 - 0.1)

== Learning Rate Scheduler: Основы #emoji.rocket

*Learning Rate Scheduler* — это инструмент, который автоматически меняет скорость обучения (learning rate) во время тренировки.

#pause

*Зачем это нужно?*
- В начале обучения: высокий LR для быстрого движения
- В конце обучения: низкий LR для точной настройки
- Когда качество не улучшается: снизить LR и попытаться выбраться из локального минимума

#pause

*Типы Schedulers:*
- `StepLR` — понижаем LR каждый N эпох
- `ExponentialLR` — экспоненциальное снижение
- `ReduceLROnPlateau` — снижаем когда метрика не улучшается (самый полезный!)
- `CosineAnnealingLR` — косинусная функция (плавное снижение)
- `LinearLR` — линейное снижение

== Learning Rate Scheduler: Пример на PyTorch #emoji.computer

```python
import torch
from torch.optim import Adam
from torch.optim.lr_scheduler import ReduceLROnPlateau

# Создаём модель и оптимизатор
model = ResNet50()
optimizer = Adam(model.parameters(), lr=0.001)

# ReduceLROnPlateau - самый практичный scheduler
scheduler = ReduceLROnPlateau(
    optimizer,
    mode="min",              # 'min' если смотрим на loss, 'max' если на accuracy
    factor=0.5,              # Умножаем LR на этот множитель
    patience=3,              # Ждём 3 эпохи без улучшения
    threshold=0.0001,        # Минимальное улучшение для учёта
    verbose=True             # Выводим информацию
)

# Обучение
for epoch in range(100):
    train_loss = train_one_epoch()
    val_loss = validate()
    
    # Шаг scheduler'а - даём валидационную метрику
    scheduler.step(val_loss)
    
    print(f"Epoch {epoch}: val_loss={val_loss:.4f}, lr={optimizer.param_groups[0]['lr']}")
```

== Learning Rate Scheduler в PyTorch Lightning #emoji.fire

*PyTorch Lightning* автоматически управляет schedulers! Это намного проще:

```python
import pytorch_lightning as pl
from torch.optim import Adam
from torch.optim.lr_scheduler import ReduceLROnPlateau

class MyLightningModel(pl.LightningModule):
    def __init__(self):
        super().__init__()
        self.model = ResNet50()
    
    def configure_optimizers(self):
        optimizer = Adam(self.model.parameters(), lr=0.001)
        
        # Возвращаем dict с optimizer и scheduler
        scheduler = {
            "scheduler": ReduceLROnPlateau(optimizer, mode="min"),
            "monitor": "val_loss",      # Смотрим на эту метрику
            "interval": "epoch",        # Обновляем каждый эпох
            "frequency": 1,             # Как часто обновляем
        }
        
        return {
            "optimizer": optimizer,
            "lr_scheduler": scheduler
        }
    
    def training_step(self, batch, batch_idx):
        x, y = batch
        y_hat = self.model(x)
        loss = self.loss_fn(y_hat, y)
        return loss
    
    def validation_step(self, batch, batch_idx):
        x, y = batch
        y_hat = self.model(x)
        loss = self.loss_fn(y_hat, y)
        self.log("val_loss", loss)

# Обучение - всё просто!
trainer = pl.Trainer(max_epochs=100, accelerator="gpu")
trainer.fit(model, train_loader, val_loader)
```

== Другие типы Schedulers в Lightning #emoji.lightbulb

*StepLR* — понижаем LR каждый N эпох:
```python
def configure_optimizers(self):
    optimizer = Adam(self.model.parameters(), lr=0.001)
    scheduler = {
        "scheduler": StepLR(optimizer, step_size=10, gamma=0.5),
        "interval": "epoch",
    }
    return {"optimizer": optimizer, "lr_scheduler": scheduler}
```

*CosineAnnealingLR* — плавное косинусное снижение:
```python
scheduler = {
    "scheduler": CosineAnnealingLR(optimizer, T_max=100),
    "interval": "epoch",
}
```

*LinearLR* — линейное снижение от начального LR до конечного:
```python
scheduler = {
    "scheduler": LinearLR(optimizer, total_iters=100),
    "interval": "epoch",
}
```

== Сравнение Schedulers #emoji.chart

#align(center)[
  #table(
    columns: (auto, auto, auto, auto),
    inset: 8pt,
    align: left,
    table.header(
      [*Scheduler*], [*Поведение*], [*Когда использовать*], [*Параметры*],
    ),
    "ReduceLROnPlateau", "Снижает когда метрика не улучшается", "Почти всегда!", "factor, patience, threshold",
    "StepLR", "Снижает каждый N эпох", "Когда знаете расписание", "step_size, gamma",
    "CosineAnnealingLR", "Косинусная кривая", "Долгое обучение (100+ эпох)", "T_max",
    "LinearLR", "Линейное снижение", "Когда нужна простота", "total_iters",
    "ExponentialLR", "Экспоненциальное снижение", "Редко используется", "gamma"
  )
]

== Best Practice: LR Scheduler + Lightning #emoji.crown

*✅ ПРАВИЛЬНО:*
```python
class MyModel(pl.LightningModule):
    def configure_optimizers(self):
        optimizer = Adam(self.model.parameters(), lr=0.001)
        scheduler = ReduceLROnPlateau(optimizer, patience=3)
        
        return {
            "optimizer": optimizer,
            "lr_scheduler": {
                "scheduler": scheduler,
                "monitor": "val_loss",
                "interval": "epoch"
            }
        }
```
#pagebreak()
*❌ НЕПРАВИЛЬНО:*
```python
# Забыли про scheduler!
def configure_optimizers(self):
    return Adam(self.model.parameters(), lr=0.001)

# Scheduler не управляется Lightning'ом
# Нужно руководить вручную — сложнее!
```

== Проверка результатов #emoji.chart

Как понять, что вы выбрали правильный подход?

#pause

- *Feature Extraction* — если accuracy близко к Fine Tuning
  - Тогда зачем переучивать?

#pause

- *Fine Tuning* — если вы видите улучшение на валидации
  - Но не огромное улучшение (тогда нужен Hard Tuning)

#pause

- *Hard Tuning* — если Fine Tuning сильно худший
  - Значит нужна большая адаптация

= Резюме #emoji.sparkles

== Ключевые выводы #emoji.star

1. *Дообучение* — это мощный способ быстро адаптировать модели

#pause

2. *Три основных подхода:*
   - Hard Tuning: обучаем всё (много данных, отличная задача)
   - Fine Tuning: замораживаем часть (среднее количество данных)
   - Feature Extraction: замораживаем всё (мало данных)

#pause

3. *Выбор зависит от:*
   - Количества данных
   - Сходства задач
   - Вычислительных ресурсов
   - Требуемого качества

#pause

4. *Начните просто* — Feature Extraction — Fine Tuning — Hard Tuning

#pause

5. *Learning Rate Scheduler* помогает автоматически менять LR во время обучения
   - ReduceLROnPlateau — используйте почти всегда!


#focus-slide([Спасибо за внимание! #emoji.face.hug])
