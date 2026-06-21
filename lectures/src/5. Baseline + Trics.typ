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
    title: [5. Baseline + Trics],
    subtitle: [Улучшаем baseline: Early Stopping, Логирование, Checkpoints, Loss'ы],
    author: config.author,
    date: "14.12.2025",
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

= Вспомнить все #emoji.brain

== Forward

Прямое распространение — это процесс, при котором нейронная сеть вычисляет выходные данные на основе входных. Он включает в себя передачу входных данных через каждый слой сети, применение весов, смещений и функций активации на каждом этапе.

#figure(
  image("/assets/image-10.png", width: 80%),
  caption: [Прямое распространение в нейронной сети],
)

Обозначим входные данные как \( x \), веса как \( W \), смещения как \( b \), а функцию активации как \( \sigma \). Выход \( y \) одного слоя можно вычислить по формуле:

$ y = sigma(W x + b) $

== Backpropagation

Обратное распространение ошибки — это алгоритм, используемый для обучения нейронных сетей путём минимизации ошибки между предсказанным и фактическим выходом. Он включает в себя вычисление градиента функции потерь по отношению к каждому весу и смещению в сети и их последующее обновление.

#figure(
  image("/assets/image-11.png", width: 80%),
  caption: [Обратное распространение ошибки в нейронной сети],
)

Основные шаги обратного распространения ошибки:

1. *Вычисление потерь*: Рассчитывается разница между предсказанным и фактическим выходом с использованием функции потерь (например, среднеквадратичной ошибки).

2. *Вычисление градиента*: С помощью правила цепочки вычисляется градиент функции потерь по отношению к каждому весу и смещению в сети.

3. *Обновление весов и смещений*: Корректируются веса и смещения в направлении, минимизирующем потери, с использованием алгоритма оптимизации (например, стохастического градиентного спуска).

Градиент функции потерь \( L \) по отношению к весу \( W \) можно вычислить по формуле:

$ (partial L) / (partial W) = (partial L) / (partial y) dot (partial y) / (partial W) $

== Baseline

#focus-slide([Как он выглядел? #emoji.face.think])

```py
for epoch in tqdm(range(epochs)):
    print(f"Epoch: {epoch}\n-------")
    train_loss = 0
    for batch, (X, y) in enumerate(dataloader):
        model.train() 
        y_pred = model(X)

        loss = loss_fn(y_pred, y)
        train_loss += loss

        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
```

= Минусы Baseline'а? #emoji.construction

#focus-slide("А какие могут быть!")

== Минсуы есть и много

- Валидационный сет
- Early Stopping!
- Логирование метрики
- Сохранение модели
#pause
#align(center)[Разбираемся по порядку!]

= Валидация #emoji.playingcard.joker

== Валидационный сет. Код
```py
model.eval()
val_loss, correct, total = 0, 0, 0
with torch.no_grad():
  for batch in val_loader:
    inputs, targets = batch
    inputs = inputs.to(device)
    targets = targets.to(device)
    outputs = model(inputs)
    loss = loss_fn(outputs, targets)
    val_loss += loss.item()
    preds = (outputs > 0.5).float()  # для бинарной классификации
    correct += (preds == targets).sum().item()
    total += targets.size(0)
```

#focus-slide([А какая разница в `model.eval()` и `torch.no_grad()`?])

== Технические моменты

1. Не используем `torch.no_grad()`!!! #pause $arrow$ `torch.inference_mode()`
2. `model.eval()`:
  - Отключает слои, которые ведут себя по разному на train и test: #pause Dropout, Batchnorm и тд
3. `torch.inference_mode()`:
  - Отключает подсчет градиентов
  - Ускоряет инференс $arrow$ использует меньше памяти

= EarlyStopping #emoji.sign.stop

#focus-slide([А это что за динозавр? #emoji.face.think])

== Вспоминаем
EarlyStopping - ограничения нейросети, чтобы уменьшить её степень переобучения. Для этого нужно отслеживать потери модели по ходу обучения на валидационной выборке и заранее остановить обучение, когда потери на валидации начнут расти.

#figure(image("/assets/image-12.png", height: 50%))

== EarlyStopping. Код

```py
avg_val_loss = val_loss / len(val_loader)
if avg_val_loss < best_val_loss:
  best_val_loss = avg_val_loss
  epochs_no_improve = 0
  best_epoch = epoch
else:
  epochs_no_improve += 1
# Early stopping
if epochs_no_improve >= patience:
  break
```

== Советы

1. Возможно стоит мониторить метрику, а не лосс. *ОПАСНО! #emoji.skull*
#pause
2. `patience` от 1-2 $arrow$ фиксируем шум, `patience` 20+ $arrow$ потратили GPU часы впустую
#pause
#figure(
  table(
    columns: (auto, auto),
    [Сценарий], [patience, эпох],
    [Маленький датасет $< 10$k], [3-5],
    [Средний датасет $10-100$k], [5-10],
    [Большой датасет $100$k+], [10-20],
    [LR Scheduler], [20-30!]
  )
)
Начните с `patience`=5, постройте график val_loss — если после 5 эпох чёткий рост, можно уменьшить; если "плато" — увеличить
#pagebreak()
3. Smooth Early stopping - смотрим на скользящее среднее:
```py
val_loss_smooth = np.mean(val_losses[-3:])
if val_loss_smooth > best_smoothed: epochs_no_improve += 1
```
4. Min Delta - улучшение на $1e-6$ случайность:
```py
if (best_val_loss - val_loss) > min_delta:
    # считаем, что улучшение значимо
```
= Логирование экспериментов #emoji.axe

#focus-slide("А зачем?")

== Для чего?
1. Сохранение артефактов: конфиг + веса модели
2. Сравнение экспериментов $arrow$ выбор лучшего решения
3. Самопроверка, что ничего не сломалось

#align(center)[Потихонечку добавляем!]

== Сохранение артефактов

=== Конфиг
```py
import uuid, json
from pathlib import Path

config["experiment_id"] = str(uuid.uuid4())
Path.mkdir(config["experiment_id"], exist_ok=True)
with open(file_name := f"{config['experiment_id']}/config.json", "w") as f:
  json.dump(history, f, indent=4)
  print(f"Конфиг сохранил {file_name}")
```

#pagebreak()

=== Веса модели
```py
# При EarlyStopping или при конце обучения
Pathlib.mkdir(f"{config['experiment_id']}/checkpoints", exist_ok=True, parents=True)
PATH = f"GarbageLinearModel_{epoch}_{iteration}_{loss:.4f}.pth"
torch.save({
  'epoch': epoch,
  'model_state_dict': model.state_dict(),
  'optimizer_state_dict': optimizer.state_dict(),
  'val_loss': avg_val_loss,
  'val_acc': val_acc,
}, PATH)
print("Сохранена модель!")
```

#pagebreak()

=== Сравнение экспериментов

+ Итоговый файл `metrics.csv`
#pause
+ Сравнение всех файлов экспериментов
#pause
+ Красивый графичек

#pagebreak()


=== Файл:
```py
# В конце обучения
history = {
    "epochs": list(range(1, num_epochs + 1)),
    "train_loss": [...],
    "val_loss": [...],
    "val_f1": [...]
}
with open("metrics.json", "w") as f:
    json.dump(history, f, indent=4)
```

#pagebreak()

=== Сравнение экспериментов:
```py
def compare_last_metrics(experiment_dirs):
    rows = []
    for exp in experiment_dirs:
        config = json.load(open(Path(exp) / "config.json"))
        metrics = pd.read_csv(Path(exp) / "metrics.csv")
        last = metrics.iloc[-1]
        rows.append({
            "exp": exp.name,
            "val_f1": last["val_f1"],
            "val_loss": last["val_loss"],
            "lr": config["lr"],
            "model": config["model"],
        })
    return pd.DataFrame(rows)
# Использование
exps = list(Path("experiments").glob("*"))
df = compare_last_metrics(exps)
print(df.sort_values("val_f1", ascending=False))
```

= Loss'ы #emoji.money.bag

= Dropout #emoji.umbrella

#focus-slide([Что такое дропаут? #emoji.face.think])

== Как работает

Дропаут — метод регуляризации, случайно "отключающий" часть нейронов во время обучения с вероятностью $p$:
- На обучении: каждый нейрон сохраняется с вероятностью $1-p$
- На тесте: все нейроны активны, но веса масштабируются на (1-p)

= Пример реализации

== Код

```py
import torch.nn as nn
# Добавляем в модель:
model = nn.Sequential(
  nn.Linear(784, 256),
  nn.ReLU(),
  nn.Dropout(p=0.5), # 50% neurons dropped
  nn.Linear(256, 10)
)
model.train() # dropout active
model.eval() # dropout disabled, weights scaled
```
== Советы для 1D/2D данных
- Для 1D данных (векторы, полносвязные слои) используем nn.Dropout()
- Для 2D данных (изображения, конволюционные слои) — nn.Dropout2d(), работает с целыми каналами:
```py
# Для конволюционных сетей:
nn.Conv2d(3, 16, 3),
nn.ReLU(),
nn.Dropout2d(p=0.2) # masks entire channels
```
#pagebreak()
Рекомендации:
1. p=0.1-0.3 для входных слоёв
#pause
2. p=0.5-0.8 для скрытых слоёв (старт с 0.5)
#pause
3. Не использовать после BatchNorm!
#pause
4. Всегда проверяйте model.eval() при валидации

#focus-slide([Практика!])

= Аугментации #emoji.pistol

== Что это?

Аугментация - метод повышения стабильности модели посредством увеличения количества данных *искусственным* путем

#pause

#align(center)[А как это искусственно?]

Визуализации:
+ #link("https://docs.ultralytics.com/ru/guides/yolo-data-augmentation/")[Yolo augmentation]
+ #link("https://explore.albumentations.ai")[Albumentations]

== А если не картинки:
В тексте:
- Замена символов (плохо)
- Замена слов на однокоренные или похожие по смыслу
- Перевод на транзитный язык и обратно

== Советы

Аугментации стоит наращивать постепенно:
+ Нормировка изображения по размерам (всегда)
#pause
+ Поворты, отзеркаливание и тд
#pause
+ Dropout, Occlusion (успех кроется здесь!)
#pause
+ Преобразование яркости, цвета
#pause
+ Доменные преобразования
#pause
+ Нормализация

= Итоги #emoji.camera.flash

#focus-slide([Все молодцы #emoji.face.hug \ Спасибо!])