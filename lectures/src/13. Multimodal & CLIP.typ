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
    title: [13. Multimodal Models & CLIP],
    subtitle: [Vision, Language & Transformers],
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

#outline(title: "Содержание" + emoji.prints.paw, indent: 1em, depth: 1)

= Введение в Multimodal модели #emoji.bow

== Что такое Multimodal модели? #emoji.face.think

*Multimodal модели* – это модели, которые работают с несколькими типами данных одновременно.

#pause

*Примеры модальностей:*
- Изображения (Vision)
- Текст (Language)
- Звук (Audio)
- Видео (Video)

#pause

*Задачи:*
- Связывание изображения и текста
- Visual Question Answering (VQA)
- Генерация описаний к изображениям (Image Captioning)
- Zero-shot классификация

== Мотивация: почему несколько модальностей? #emoji.lightbulb

Проблема одномодальных моделей:

#pause

1. *Только изображения* → не знаем, что ищем
2. *Только текст* → теряем визуальную информацию

#pause

#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Модель*], [*Общее понимание*],
    ),
    "CNN (только Vision)", "❌ Нет текстового контекста",
    "BERT (только NLP)", "❌ Нет визуального контекста",
    "CLIP (Vision + Language)", "✅ Понимает обе модальности",
  )
]

#pause

*Ключевая идея:* совместное обучение с обеими модальностями даёт модели глубокое семантическое понимание.

== Примеры применения #emoji.star

- *Поиск по картинкам*: пользователь пишет текст → найти похожие изображения
- *Zero-shot классификация*: классифицировать объект без обучающих примеров
- *Рекомендации*: соединить текстовое описание с продуктом на фото
- *Accessibility*: генерировать описание к картине для слабовидящих

#pause

#focus-slide([Как связать две разные модальности?])

= Основные концепции #emoji.lightbulb

== Embedding пространство #emoji.planet

*Embedding пространство* – это общее векторное пространство, где и изображения, и текст представлены как векторы.

#pause

*Интуиция:*
- "Кот на диване" (текст) → вектор в пространстве
- Фото кота на диване (изображение) → вектор в пространстве
- Эти векторы должны быть близко друг к другу!

#pause

```
Embedding пространство
───────────────────────
  "кот"     "собака"
    ●●●        ●●●
   /   \      /   \
  /     \    /     \
Фото кота  Фото собаки
  ●●●        ●●●
```

== Контрастивное обучение #emoji.fire

*Контрастивное обучение* (Contrastive Learning) – это способ обучения, когда:

#pause

1. *Похожие* примеры должны быть близко в embedding пространстве
2. *Непохожие* примеры должны быть далеко

#pause

*Алгоритм:*
```
Для каждой пары (текст, изображение):
  1. Если текст и изображение описывают одно и то же
     → минимизировать расстояние
  2. Если нет
     → максимизировать расстояние
```

#pause

*Функция потерь (Contrastive Loss или NT-Xent):*
- Максимизирует косинусное сходство похожих пар
- Минимизирует косинусное сходство непохожих пар
- Использует температуру τ для масштабирования (обычно 0.07)

== Сравнение подходов #emoji.scales

#pause

#align(center)[
  #table(
    columns: (auto, auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Подход*], [*Связь*], [*Масштабируемость*], [*Сложность*],
    ),
    "Отдельные энкодеры", "Слабая", "✅ Высокая", "Низкая",
    "Cross-modal attention", "Сильная", "⚠️  Средняя", "Средняя",
    "Contrastive Learning", "Сильная", "✅ Высокая", "Средняя",
  )
]

#pause

#align(center)[#text(size: 28pt)[CLIP использует контрастивное обучение]]

= Архитектура CLIP #emoji.truck

== Общая структура #emoji.balloon

CLIP расшифровывается: *C* ontrastive *L* anguage- *I* mage *P* re-training

#pause

```
     Изображение                      Текст
          │                            │
          ▼                            ▼
   ┌──────────────┐            ┌──────────────┐
   │Image Encoder │            │Text Encoder  │
   │(ViT)         │            │(Transformer) │
   └──────────────┘            └──────────────┘
          │                            │
          │ V_image                    │ V_text
          │                            │
          └────────────────┬───────────┘
                           │
                ┌──────────▼──────────┐
                │  Similarity Score   │
                │ (Cosine Distance)   │
                └─────────────────────┘
                           │
                    ┌──────▼──────┐
                    │ Contrastive │
                    │   Loss      │
                    └─────────────┘
```

== Почему два энкодера? #emoji.face.think

*Преимущества отдельных энкодеров:*

#pause

1. *Оптимизация*: каждый энкодер специализирован для своей модальности
   - Изображение: Vision Transformer с patch embedding
   - Текст: обычный Transformer с токенизацией

#pause

2. *Модульность*: можно использовать каждый энкодер отдельно
   - Только текстовый поиск
   - Только картинки

#pause

3. *Эффективность*: не нужно передавать оба типа данных через одну сеть

#pause

*Альтернатива:* единый энкодер → сложнее, медленнее, менее гибкий

== Data flow в CLIP #emoji.arrow

#pause

```python
# Пример работы CLIP
image = load_image("кот.jpg")
text = "кот на диване"

# Энкодирование
image_embedding = image_encoder(image)      # [512]
text_embedding = text_encoder(text)         # [512]

# Вычисление сходства
similarity = cosine_similarity(image_embedding, 
                               text_embedding)  # 0.92

# Результат: модель считает что это изображение
# с вероятностью 92% соответствует тексту
```

#pagebreak()

= Нарезка на патчи (Patch Embedding) #emoji.scissors

== Что такое патч? #emoji.shopping

*Патч* – это маленький прямоугольный кусочек изображения.

#pause

*Пример:*
- Изображение: 224 × 224 пиксели
- Размер патча: 16 × 16 пиксели
- Количество патчей: (224/16)² = 196 патчей

#pagebreak()

#align(center)[
  ```
  Исходное изображение (224×224)
  ┌─────────────────────────────────┐
  │ ░░░░░ │ ░░░░░ │ ░░░░░ │ ░░░░░ │
  │ ░░░░░ │ ░░░░░ │ ░░░░░ │ ░░░░░ │
  ├─────────────────────────────────┤
  │ ▓▓▓▓▓ │ ▓▓▓▓▓ │ ▓▓▓▓▓ │ ▓▓▓▓▓ │
  │ ▓▓▓▓▓ │ ▓▓▓▓▓ │ ▓▓▓▓▓ │ ▓▓▓▓▓ │
  ├─────────────────────────────────┤
  │ ░░░░░ │ ░░░░░ │ ░░░░░ │ ░░░░░ │
  │ ░░░░░ │ ░░░░░ │ ░░░░░ │ ░░░░░ │
  └─────────────────────────────────┘
  
  14 × 14 = 196 патчей 16×16
  ```
]

#pagebreak()

*Почему патчи?*
- Эффективность: вместо 224×224 = 50k пикселей работаем с 196 патчами
- Контекст: каждый патч содержит информацию об окрестности
- Гибкость: разные модели используют разные размеры патчей

== Процесс Patch Embedding #emoji.filebox

*Шаг 1: Разделить на патчи*
```
Изображение 224×224 → 196 патчей по 16×16
```

#pause

*Шаг 2: Линейная проекция каждого патча*
```python
# Каждый патч это 16×16×3 = 768 значений
# Проецируем в embedding размер, например 768

for патч in патчи:
    патч_вектор = linear_projection(патч)  # 768 → 768
    embeddings.append(патч_вектор)
```

#pause

*Шаг 3: Добавить special token*
```
[CLS] + patch_1 + patch_2 + ... + patch_196
 ↑
Специальный токен для классификации
```

#pagebreak()

*Результат:* 
- Вход: изображение 224×224×3
- Выход: 197 векторов размерности 768

== Positional Encoding #emoji.chain

*Проблема:* какой-то порядок патчей потерялся!

```
Оригинальное расположение патчей в изображении
┌─────────────┐
│ 1  2  3  4  │
│ 5  6  7  8  │
│ 9  10 11 12 │
│ 13 14 15 16 │
└─────────────┘

Но модель видит только:
[e1, e2, e3, e4, e5, e6, ...]

Где какой патч? Информация о расположении потеряна!
```

#pagebreak()

*Решение:* добавить Positional Encoding!

#pause

```
Финальное представление:
e_i' = e_i + pos_encoding_i
```

== Типы Positional Encoding #emoji.notebook

=== Sinusoidal (оригинальный Transformer)

Формула позиционного кодирования:
- PE(pos, 2i) = sin(pos / 10000^(2i/d))
- PE(pos, 2i+1) = cos(pos / 10000^(2i/d))

*Свойства:*
- Фиксированные значения (не обучаются)
- Математически элегантно
- Работает для любой длины последовательности

#pagebreak()

=== Learnable (используется в ViT и CLIP)

```
Просто обучаемые параметры!

pos_encoding = nn.Parameter(torch.randn(197, 768))

Во время обучения эти значения оптимизируются
```

*Преимущества:*
- Адаптируется к данным
- Проще реализовать
- Часто работает лучше для фиксированного размера

#pause

*Интуиция:* модель учит, какой патч где находится в пространстве изображения.

== Positional Encoding в CLIP #emoji.lightbulb

```python
class PatchEmbedding(nn.Module):
    def __init__(self, image_size=224, patch_size=16, 
                 in_channels=3, embed_dim=768):
        self.patch_embedding = nn.Conv2d(
            in_channels, embed_dim,
            kernel_size=patch_size, stride=patch_size
        )
        
        num_patches = (image_size // patch_size) * 2
        self.pos_embedding = nn.Parameter(
            torch.randn(1, num_patches + 1, embed_dim)
        )
        self.cls_token = nn.Parameter(torch.randn(1, 1, embed_dim))
    
    def forward(self, x):
        x = self.patch_embedding(x)  # [B, C, H, W]
        x = x.flatten(2).transpose(1, 2)  # [B, N, C]
        x = torch.cat([self.cls_token, x], dim=1)  # [B, N+1, C]
        x = x + self.pos_embedding  # Добавляем позиции
        return x
```

= Transformer Architecture #emoji.star

== Введение в Attention #emoji.star

*Проблема:* как модели решают, какие части входа важны?

#pause

*В CNN:* рецептивное поле фиксировано (например 3×3)

*В RNN:* обрабатываются последовательно (медленно)

#pause

#align(center)[#text(size: 30pt)[Решение: *Attention Mechanism*]]

*Идея:* каждый элемент может "смотреть" на все остальные элементы и решить, какие важные.

== Query, Key, Value #emoji.key

Attention вычисляется через три типа векторов:

#pause

*Аналогия: поиск в словаре*
- *Query (Запрос)*: "Мне нужен смысл слова X"
- *Key (Ключ)*: каждое слово в словаре имеет описание
- *Value (Значение)*: содержимое словарной статьи

#pause

*Математически:*
```
Q = W_q @ x    – проекция входа (Query)
K = W_k @ x    – проекция входа (Key)
V = W_v @ x    – проекция входа (Value)
```

#pagebreak()

```python
# Инициализация параметров
W_q = Linear(embed_dim, embed_dim)
W_k = Linear(embed_dim, embed_dim)
W_v = Linear(embed_dim, embed_dim)

# Для входа x [N, embed_dim]
Q = W_q(x)  # [N, embed_dim]
K = W_k(x)  # [N, embed_dim]
V = W_v(x)  # [N, embed_dim]
```

== Attention Score вычисление #emoji.chart.up

*Шаг 1: Вычислить сходство между Query и Key*

Scores = Q @ K^T / sqrt(d_k)

где d_k – размерность Key (обычно 64).

#pause

*Зачем деление на sqrt(d_k)?*
- Без него: скалярные произведения могут быть очень большие
- Деление: стабилизирует градиенты

#pagebreak()

*Пример:*
```
Query (4 патча)        Key^T (4 патча)
┌─────────────┐       ┌──────────────┐
│ 0.2 0.8     │       │ 0.1 0.5 0.2  │
│ 0.3 0.6     │  @    │ 0.4 0.3 0.8  │  =  scores
│ 0.5 0.1     │       │ 0.9 0.1 0.3  │
│ 0.4 0.7     │       │ 0.2 0.6 0.4  │
└─────────────┘       └──────────────┘

scores: [4, 4] матрица
scores[i,j] = насколько патч i похож на патч j
```

#pause

*Шаг 2: Нормализовать через софтмакс*

Attention_weights = softmax(scores)

```
scores =               attention_weights =
┌────────────┐        ┌────────────────┐
│ 2.3 1.2    │        │ 0.65 0.35      │
│ 1.5 2.8    │ softmax│ 0.31 0.69      │
│ 3.2 0.9    │  ──→   │ 0.89 0.11      │
│ 1.1 2.1    │        │ 0.27 0.73      │
└────────────┘        └────────────────┘

Сумма в каждой строке = 1 ✓
```

#pause

*Шаг 3: Взвешенная сумма Value*

Output = attention_weights @ V

```python
output = softmax(Q @ K^T / sqrt(d_k)) @ V
```

== Полный процесс Attention #emoji.arrow

Давайте разберемся на простом примере:

```
Входные патчи: 3 патча
x = [[0.5, 0.2],      # патч 1
     [0.1, 0.8],      # патч 2
     [0.3, 0.6]]      # патч 3

Параметры: W_q, W_k, W_v - линейные слои

──────────────────────────────────

ШАГ 1: Вычислить Q, K, V
Q = W_q(x)
K = W_k(x)
V = W_v(x)

ШАГ 2: Attention scores
scores = Q @ K^T / sqrt(64)

ШАГ 3: Софтмакс
weights = softmax(scores)

ШАГ 4: Выход
output = weights @ V
```

#align(center)[#text(size: 26pt)[Теперь модель знает, на какие патчи нужно "смотреть"!]]

== Визуализация Attention #emoji.eye

```
Пример: модель смотрит на изображение лица

┌────────────┐
│ ░░░░░░░░░░ │  Центр: мы фокусируемся на глазе
│ ░░░░●●░░░░ │  Attention к глазам: [0.8, 0.7]
│ ░░░░░░░░░░ │  Attention к носу: [0.1, 0.2]
│ ░░░░░░░░░░ │  Attention к рту: [0.05, 0.1]
└────────────┘

Вывод: модель считает что глаза самые важные!
```

#pause

Это работает на уровне self-attention в Transformer.

= Multi-Head Attention #emoji.face.hug

== Зачем несколько голов? #emoji.face.think

*Single-head attention* может выучить только один тип отношений.

#pause

*Примеры отношений, которые может выучить модель:*
1. "Этот патч соответствует патчу справа" (пространственное отношение)
2. "Этот патч похож по цвету на эти патчи" (семантическое сходство)
3. "Этот патч часто появляется с тем патчем" (совместная статистика)

#pause

*Single-head может выучить только одно из этих!*

#pagebreak()

*Multi-head solution:* используем несколько голов одновременно!

```python
class MultiHeadAttention(nn.Module):
    def __init__(self, embed_dim, num_heads):
        self.num_heads = num_heads
        self.head_dim = embed_dim // num_heads
        
        self.W_q = Linear(embed_dim, embed_dim)
        self.W_k = Linear(embed_dim, embed_dim)
        self.W_v = Linear(embed_dim, embed_dim)
        self.W_o = Linear(embed_dim, embed_dim)
    
    def forward(self, x):
        # Split на num_heads
        Q = self.W_q(x).reshape(..., num_heads, head_dim)
        K = self.W_k(x).reshape(..., num_heads, head_dim)
        V = self.W_v(x).reshape(..., num_heads, head_dim)
        
        # Attention для каждого head
        attention_outputs = []
        for i in range(num_heads):
            out = softmax(Q[i] @ K[i]^T) @ V[i]
            attention_outputs.append(out)
        
        # Объединить голы
        output = concat(attention_outputs)
        output = self.W_o(output)
        
        return output
```

== Что выучивают разные heads? #emoji.lightbulb

*Голова 1: пространственные отношения*
- Патч слева → внимание к соседним патчам слева
- Полезно для обнаружения краёв и текстур

#pause

*Голова 2: семантические отношения*
- Все жёлтые патчи → внимание друг к другу
- Полезно для обнаружения объектов одного цвета

#pause

*Голова 3: дальние зависимости*
- Один патч → внимание ко всему изображению
- Полезно для глобального контекста

#pause

*Голова 4: шум/детали*
- Может выучить специфические закономерности
- Обычно менее интерпретируемо

#pagebreak()

#align(center)[#text(size: 28pt)[8 голов = 8 разных взглядов на данные!]]

== Слияние голов #emoji.chain

#pause

```
                ┌─────────────────────────────────────┐
                │          Все 8 голов обучаются      │
                │         одновременно и параллельно  │
                └─────────────────────────────────────┘
                      ↓        ↓        ↓        ↓
                    head1    head2    head3    head4
                  ──────────────────────────────────
                  output1   output2  output3  output4

                              Конкатенация
                                    │
                                    ▼
                        [output_all] (768 dim)
                                    │
                                Linear (W_o)
                                    │
                                    ▼
                            Multi-Head Output
```

= Полная архитектура Transformer блока #emoji.star

== Transformer Encoder блок #emoji.balloon

#pause

Полный блок состоит из:

1. *Multi-Head Attention*
2. *Feed-Forward Network*
3. *Residual connections*
4. *Layer Normalization*

#pagebreak()

```
Вход: x (197, 768)
  │
  ├─ Multi-Head Attention
  │    │
  │    └─→ (197, 768)
  │
  ├─ Residual + LayerNorm
  │    │
  │    └─→ (197, 768)
  │
  ├─ Feed-Forward (Linear → ReLU → Linear)
  │    │
  │    └─→ (197, 768)
  │
  ├─ Residual + LayerNorm
  │    │
  │    └─→ (197, 768)
  │
  Выход: (197, 768)
```

== Residual Connections #emoji.chain

*Зачем нужны?*

#pause

*Проблема:* при 12+ слоях градиенты исчезают

#pause

*Решение:* добавить прямой путь (shortcut)

```python
# Без residual connection
y = attention(x)

# С residual connection
y = x + attention(x)
    ↑
    Прямой путь! Градиент течёт легче
```

#pagebreak()

*Геометрическая интуиция:*
```
Без residual:         С residual:
    │                    │
    │ dense            ╭─┴─╮
    │ нелинейная       │   │
    ▼                  ↓   ↓
   output            output
   
С residual можно просто пройти на выход,
если текущий слой не нужен!
```

== Layer Normalization #emoji.book

*Зачем?* Нормализовать активации между слоями.

#pause

```python
# Layer Norm
μ = mean(x)          # среднее по features
σ = std(x)           # стандартное отклонение
x_norm = (x - μ) / σ # нормализация

# Затем масштабируем и сдвигаем (обучаемые параметры)
y = γ * x_norm + β
```

#pause

*Плюсы:*
- Стабилизирует обучение
- Не зависит от размера батча (в отличие от Batch Norm)
- Улучшает градиентный поток

== Feed-Forward Network #emoji.balloon

Простая двухслойная нейросеть:

#pause

```python
class FFN(nn.Module):
    def forward(self, x):
        # x: (batch, seq_len, embed_dim)
        x = Linear(embed_dim, 4 * embed_dim)(x)
        x = ReLU(x)
        x = Linear(4 * embed_dim, embed_dim)(x)
        return x
```

#pagebreak()

*Почему 4x расширение?*
- Увеличиваем размерность для большей выразительности
- Затем обратно сжимаем
- Обычно работает лучше, чем одна линейная трансформация

#pause

*Простая математика:*
```
Вход: (197, 768)
    ↓
Linear 768 → 3072
    ↓
ReLU активация
    ↓
Linear 3072 → 768
    ↓
Выход: (197, 768)
```

== Полный блок кода #emoji.filebox

```python
class TransformerBlock(nn.Module):
    def __init__(self, embed_dim, num_heads, ff_dim):
        self.attention = MultiHeadAttention(embed_dim, num_heads)
        self.norm1 = LayerNorm(embed_dim)
        
        self.ffn = FFN(embed_dim, ff_dim)
        self.norm2 = LayerNorm(embed_dim)
    
    def forward(self, x):
        # Multi-Head Attention с Residual
        attn_out = self.attention(x)
        x = self.norm1(x + attn_out)
        
        # Feed-Forward с Residual
        ffn_out = self.ffn(x)
        x = self.norm2(x + ffn_out); return x
```

#pagebreak()

#align(center)[#text(size: 26pt)[Это повторяется 12 раз в Vision Transformer!]]

= Полная архитектура CLIP #emoji.rocket

== Image Encoder (Vision Transformer) #emoji.shopping

```
Вход: Изображение 224×224×3
  │
  ├─ Patch Embedding
  │    • Разбить на 196 патчей 16×16
  │    • Линейная проекция
  │    • Добавить [CLS] токен
  │    │
  │    └─→ (197, 768)
  │
  ├─ Positional Encoding
  │    • Learnable позиции
  │    │
  │    └─→ (197, 768)
  │
  ├─ Repeat 12 раз: Transformer Block
  │    • Multi-Head Attention (8 голов)
  │    • Feed-Forward
  │    • Residual + LayerNorm
  │    │
  │    └─→ (197, 768)
  │
  ├─ Берём только [CLS] токен
  │    │
  │    └─→ (768,)
  │
  ├─ LayerNorm + Linear проекция
  │    │
  │    └─→ (512,) embedding
  │
  Выход: image_embedding (512,)
```

== Text Encoder #emoji.page

Похож на Image Encoder, но для текста:

```
Вход: Текст "кот на диване"
  │
  ├─ Токенизация
  │    "кот" → [token_id_1]
  │    "на"  → [token_id_2]
  │    ...
  │
  ├─ Token Embedding
  │    каждый токен → вектор 768
  │    │
  │    └─→ (n_tokens, 768)
  │
  ├─ Positional Encoding
  │    │
  │    └─→ (n_tokens, 768)
  │
  ├─ Repeat 12 раз: Transformer Block
  │    │
  │    └─→ (n_tokens, 768)
  │
  ├─ Берём [CLS] токен (первый)
  │    │
  │    └─→ (768,)
  │
  ├─ LayerNorm + Linear проекция
  │    │
  │    └─→ (512,) embedding
  │
  Выход: text_embedding (512,)
```

== Сравнение и сходство #emoji.scales

#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Компонент*], [*Image Encoder*], [*Text Encoder*],
    ),
    "Patch/Token Embedding", "16×16 визуальные патчи", "BPE токены",
    "Positional Encoding", "2D learnable позиции", "1D learnable позиции",
    "Transformer блоки", "12 одинаковых", "12 одинаковых",
    "Выход", "[CLS] токен → 512", "[CLS] токен → 512",
  )
]

#pause

*Ключевое различие:* только на уровне входа (как представить данные)!

== Контрастивное обучение в CLIP #emoji.fire

```
Батч из N изображений и N текстов:
─────────────────────────────────

image_embeddings:   [I1, I2, I3, ..., IN]  размер (N, 512)
text_embeddings:    [T1, T2, T3, ..., TN]  размер (N, 512)

┌──────────────────────────────┐
│ Матрица сходства (N × N)     │
├──────────────────────────────┤
│ I1·T1  I1·T2  I1·T3  ...     │
│ I2·T1  I2·T2  I2·T3  ...     │
│ I3·T1  I3·T2  I3·T3  ...     │
│ ...    ...    ...    ...     │
└──────────────────────────────┘
  ↑
  Диагональные элементы должны быть максимальными!
  I1 должно быть похоже на T1
  I2 должно быть похоже на T2
  и т.д.

└─ Остальные элементы должны быть минимальными
```

*Функция потерь (NT-Xent):*
- Максимизирует сходство диагональных элементов
- Минимизирует сходство остальных элементов
- Использует температуру τ = 0.07

= Применение CLIP: Zero-shot классификация #emoji.star

== Как работает zero-shot? #emoji.rocket

Zero-shot classification = классификация без обучающих примеров!

*Алгоритм:*

```python
# Этап 1: Загрузить предварительно обученный CLIP

# Этап 2: Получить изображение
image = load_image("фото.jpg")

# Этап 3: Получить кандидатов классов как текст
classes = ["кот", "собака", "птица"]

# Этап 4: Закодировать все в embeddings
image_emb = image_encoder(image)        # (512,)
class_embs = [text_encoder(c) for c in classes]

# Этап 5: Вычислить сходство
scores = [cosine_sim(image_emb, class_emb) 
          for class_emb in class_embs]

# Этап 6: Вероятности через softmax
probs = softmax(scores)

# Результат: [0.85, 0.10, 0.05]
#            кот = 85% уверенности
```

*Почему это работает?*
- CLIP обучен на 400М пар (изображение, текст)
- Модель понимает семантику обеих модальностей
- Может сопоставить новый класс с текстом

== Практический пример #emoji.filebox

```python
import torch
from transformers import CLIPProcessor, CLIPModel
from PIL import Image

# Загрузить модель и процессор
model = CLIPModel.from_pretrained("openai/clip-vit-base-patch32")
processor = CLIPProcessor.from_pretrained("openai/clip-vit-base-patch32")

# Загрузить изображение
image = Image.open("изображение.jpg")

# Классы для классификации
candidates = ["кот", "собака", "птица", "автомобиль"]

# Обработать входы
inputs = processor(text=candidates, images=image, 
                   return_tensors="pt", padding=True)

# Получить embeddings
with torch.inference_mode():
    outputs = model(*inputs)

# Вычислить вероятности
logits_per_image = outputs.logits_per_image
probs = logits_per_image.softmax(dim=1)[0]

# Результаты
for i, candidate in enumerate(candidates):
    print(f"{candidate}: {probs[i]:.2%}")
```

#pause

#align(center)[#text(size: 26pt)[Классификация без обучения!]]

== Image-Text Matching #emoji.eye

```python
# Поиск похожих картинок по текстовому описанию

descriptions = [
    "рыжий кот спит на диване",
    "черная собака бегает в парке",
    "красная машина припаркована"
]

image = Image.open("photo.jpg")

# Закодировать все
image_emb = image_encoder(image)  # (512,)
desc_embs = [text_encoder(d) for d in descriptions]

# Найти самое похожее описание
scores = [cosine_sim(image_emb, desc_emb) 
          for desc_emb in desc_embs]
best_idx = argmax(scores)

print(f"Выбранное описание: {descriptions[best_idx]}")
# Выход: "рыжий кот спит на диване"
```

= Сравнение с NLP Transformers #emoji.book

== Различия CLIP Vision Transformer vs BERT #emoji.scales

#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Компонент*], [*ViT (CLIP)*], [*BERT*],
    ),
    "Входные данные", "Изображение → патчи", "Текст → токены",
    "Embedding размер", "768-1024", "768-1024",
    "Num layers", "12", "12",
    "Attention heads", "12", "12",
    "Positional Encoding", "2D learnable", "1D learnable",
    "Целевая функция", "Contrastive Loss", "Masked Language Model",
    "[CLS] токен", "✅ yes", "✅ yes",
  )
]

*Общие принципы:*
- Оба используют Transformer архитектуру
- Оба используют Multi-Head Attention
- Оба используют Positional Encoding
- Оба используют Layer Normalization и Residual connections

== Синергия в multimodal обучении #emoji.warning

*Как знание о текстовом Transformer помогает понять ViT?*

```
BERT:
текст → токены → Embedding → 
  Transformer × 12 → выход

ViT (Vision Transformer):
изображение → патчи → Embedding → 
  Transformer × 12 → выход
```

*Единственные различия:*
1. Как представить вход (токены vs патчи)
2. Размер Positional Encoding (1D vs 2D)
3. Целевая функция (MLM vs Contrastive)

#pagebreak()

*Ключевой инсайт:* Transformer это универсальная архитектура!
- Работает с текстом ✅
- Работает с изображениями ✅
- Может работать со звуком, видео и их комбинациями ✅

= Практика #emoji.filebox

== Полный pipeline CLIP #emoji.rocket

```python
from transformers import CLIPProcessor, CLIPModel
import torch
from PIL import Image
import requests

# 1. Загрузить модель
model = CLIPModel.from_pretrained("openai/clip-vit-base-patch32")
processor = CLIPProcessor.from_pretrained("openai/clip-vit-base-patch32")

# 2. Загрузить изображение
url = "http://images.com/cat.jpg"
image = Image.open(requests.get(url, stream=True).raw)

# 3. Варианты текста для классификации
texts = [
    "рыжий кот",
    "черная собака",
    "красная птица",
    "синий автомобиль"
]

# 4. Обработать входы
inputs = processor(text=texts, images=image, 
                   return_tensors="pt", padding=True)

# 5. Инференс
with torch.no_grad():
    outputs = model(*inputs)

# 6. Получить результаты
logits_per_image = outputs.logits_per_image
probs = logits_per_image.softmax(dim=1)[0]

# 7. Вывести результаты
for text, prob in zip(texts, probs):
    print(f"{text}: {prob:.1%}")

# Результат:
# рыжий кот: 87.3%
# черная собака: 5.2%
# красная птица: 4.1%
# синий автомобиль: 3.4%
```

== Извлечение embeddings для поиска #emoji.eye

```python
import numpy as np
from sklearn.metrics.pairwise import cosine_similarity

# Функция для получения embeddings
def get_embeddings(images, texts):
    """Получить embeddings для изображений и текстов"""
    
    image_inputs = processor(images=images, return_tensors="pt")
    text_inputs = processor(text=texts, return_tensors="pt")
    
    with torch.no_grad():
        image_embs = model.get_image_features(*image_inputs)
        text_embs = model.get_text_features(*text_inputs)
    
    # Нормализация
    image_embs = image_embs / image_embs.norm(dim=-1, keepdim=True)
    text_embs = text_embs / text_embs.norm(dim=-1, keepdim=True)
    
    return image_embs.numpy(), text_embs.numpy()

# Загрузить набор изображений
images = [Image.open(f"image_{i}.jpg") for i in range(100)]

# Получить embeddings
image_embeddings, _ = get_embeddings(images, [])

# Запрос: найти картины похожие на текст
query = "коты играют с мячом"
_, query_embedding = get_embeddings([], [query])

# Вычислить сходство
similarities = cosine_similarity(query_embedding, image_embeddings)[0]

# Получить топ 5
top_5_idx = np.argsort(similarities)[-5:][::-1]

print("Топ 5 похожих изображений:")
for idx in top_5_idx:
    print(f"  Изображение {idx}: сходство {similarities[idx]:.2f}")
```

= Расширения и будущее #emoji.rocket

== Вариации CLIP #emoji.star

1. *OpenCLIP* – open-source версия с разными backbones
2. *BLIP* – добавляет генерацию текста
3. *LLaVA* – объединяет ViT + большую языковую модель
4. *DALL-E 3* – использует CLIP-like encoders для генерации

#pause

2. *Многоязычный CLIP* – работает с текстом на разных языках

3. *CLIP с трёмя модальностями* – видео + текст + звук

== Ограничения CLIP #emoji.warning

*Что CLIP делает хорошо:*
- Классификация объектов ✅
- Поиск по текстовому описанию ✅
- Понимание композиции изображения ✅

#pause

*Что CLIP делает плохо:*
- Счёт объектов ("три кота") ❌
- Чтение текста на изображении ❌
- Геометрические отношения ("что слева от кота?") ❌
- Понимание чисел и величин ❌

#pagebreak()

*Причины:*
- Обучен на парах (изображение, текст)
- Текст часто высокоуровневый, не детальный
- Потеря пространственной информации при pooling

== Будущие направления #emoji.arrow

1. *Более подробные embeddings*
   - Вместо одного вектора на изображение
   - Embeddings для каждого патча
   - Позволит лучше захватывать детали

#pause

2. *Специализированные модели*
   - CLIP для медицинских изображений
   - CLIP для спутниковых снимков
   - CLIP для научных данных

= Итоги #emoji.camera.flash

== Ключевые моменты #emoji.flag

1. *Multimodal модели* соединяют разные типы данных
   - Общее embedding пространство
   - Контрастивное обучение

#pause

2. *Patch Embedding* преобразует изображение в последовательность
   - Разбиение на патчи
   - Линейная проекция
   - Positional Encoding для сохранения позиции

#pause

3. *Attention механизм* позволяет модели "смотреть" на важное
   - Query, Key, Value
   - Софтмакс для нормализации
   - Multi-Head для разных типов отношений

#pagebreak()

4. *Transformer блок* – универсальная архитектура
   - Multi-Head Attention
   - Feed-Forward Network
   - Residual connections & Layer Norm

#pause

5. *CLIP* доказывает силу контрастивного обучения
   - Zero-shot классификация без дополнительного обучения
   - Гибкость и универсальность

#pause

6. *Vision & Language* – одна архитектура для обеих
   - Отличаются только в представлении входа
   - Один Transformer для всех!

== Практические выводы #emoji.lightbulb

*Когда использовать CLIP?*
- Нужна классификация без обучения ✅
- Есть текстовые описания объектов ✅
- Нужна гибкость в определении классов ✅

*Когда не использовать CLIP?*
- Нужна точная локализация объектов ❌
- Важен счёт объектов ❌
- Нужно читать текст на изображении ❌

#align(center)[#text(size: 35pt)[Многомодальные модели – будущее AI!]]

#focus-slide([Вопросы? #emoji.face.triumph])

#focus-slide([Спасибо за внимание! #emoji.face.hug])
