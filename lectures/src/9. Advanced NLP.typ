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
    title: [9. Word Embeddings],
    subtitle: [CBOW, Word2Vec, FastText],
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

= Векторизация слов #emoji.planet

== Почему BoW и TF-IDF недостаточны? #emoji.face.think

Мы знаем, как векторизовать документы, но **как векторизовать отдельные слова**?

#pause

*Проблема статистических методов:*
- BoW/TF-IDF создают разреженные векторы (много нулей)
- Не улавливают семантику: "король" и "королева" похожи?
- Не учитывают контекст
- Размерность равна размеру словаря (очень большая!)

#align(center)[#text(size: 26pt)[#emoji.fire Нужно компактное плотное представление!]]

== Идея: Word Embeddings #emoji.lightbulb

**Word Embedding (Вложения слов)** – это плотный вектор фиксированной размерности (обычно 50-300), который представляет слово в многомерном пространстве.

#pause

#align(center)[
  #image("/assets/image-13.png", width: 70%)
  *Векторы слов в пространстве*
]

#pause

*Свойства:*
- Семантическая близость → геометрическая близость
- Компактность (низкая размерность)
- Дифференцируемость (можно обучать нейросетями)

== Сравнение: One-Hot vs Embedding #emoji.scales

#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Метод*], [*One-Hot Encoding*], [*Word Embedding*],
    ),
    "Размерность", "Размер словаря (10k+)", "Фиксированная (100-300)",
    "Плотность", "Разреженный (много 0)", "Плотный (все значения ≠ 0)",
    "Семантика", "❌ Нет связей", "✅ Учитывает смысл",
    "Обучение", "Статистика", "Нейросеть",
  )
]

#pause

#align(center)[#text(size: 24pt)[#emoji.bubble "King" - "Man" + "Woman" ≈ "Queen"]]

= Word2Vec #emoji.briefcase

== Архитектура #emoji.anchor

**Word2Vec** – это метод обучения векторов слов на больших корпусах текста.

#pause

*Две архитектуры:*

=== Skip-gram (Пропуск n-грамма)
- **Вход:** текущее слово
- **Задача:** предсказать контекстные слова
- **Подходит для:** маленьких датасетов, редких слов

=== CBOW (Continuous Bag of Words)
- **Вход:** контекстные слова
- **Задача:** предсказать текущее слово
- **Подходит для:** больших датасетов, частых слов

== CBOW: Детальный разбор #emoji.ladder

**CBOW (Continuous Bag of Words)** – "непрерывный мешок слов".

#pause

#align(center)[
  #image("/assets/image-14.png")
]

#pause

*Как это работает:*

1. **Входной слой:** one-hot векторы контекстных слов (окно размером 2)
   - Пример: ["играет", "в", "футбол"]
   
2. **Скрытый слой:** усреднение векторов + Linear layer
   - Получаем один вектор для всего контекста

3. **Выходной слой:** Softmax для предсказания центрального слова
   - Вероятность для каждого слова словаря

4. **Обучение:** минимизация Cross-Entropy Loss

== Пример: CBOW на практике #emoji.notebook

```python
import torch
import torch.nn as nn

class CBOW(nn.Module):
    def __init__(self, vocab_size, embed_dim):
        super().__init__()
        # Эмбеддинг слой: матрица V x D
        self.embeddings = nn.Embedding(vocab_size, embed_dim)
        # Линейный слой для преобразования контекста
        self.linear = nn.Linear(embed_dim, vocab_size)
        
    def forward(self, inputs):
        # inputs: [batch_size, window_size]
        # 1. Получаем векторы слов
        embeds = self.embeddings(inputs)  # [batch, window, embed_dim]
        
        # 2. Усредняем контекст
        context_vec = embeds.mean(dim=1)  # [batch, embed_dim]
        
        # 3. Предсказываем центральное слово
        out = self.linear(context_vec)    # [batch, vocab_size]
        
        return out

# Инициализация
vocab_size = 10000
embed_dim = 100
model = CBOW(vocab_size, embed_dim)

# Пример входа (3 слова в контексте)
inputs = torch.LongTensor([[10, 20, 30]])  # Индексы слов
output = model(inputs)
print(output.shape)  # torch.Size([1, 10000])
```

== Архитектура Skip-gram #emoji.arrow

**Skip-gram** – зеркальная архитектура CBOW.

#pause

#align(center)[
  #image("/assets/image-15.png")
]

#pause

*Отличия от CBOW:*

1. **Вход:** 1 слово (центральное)
2. **Выход:** несколько слов (контекст)
3. **Потеря:** усреднение по всем выходным словам
4. **Сложность:** выше (обрабатываем много выходов)

#pause

#align(center)[#text(size: 24pt)[#emoji.fire Skip-gram лучше для редких слов]]

== Математика обучения #emoji.computer

*Целевая функция:*
#math.inline[$J = -1/N sum_(n=1)^N sum_(c in C_n) log p(w_c | w_n)$]

#pause

*Сложность Softmax:*
#math.inline[$p(w|"context") = e^(v_w^T u_"context") / (sum_(w' in V) e^(v_{w'}^T u_"context"))$]

#pause

*Оптимизации:*
1. **Negative Sampling:** обучаем только правильный и N случайных неправильных
2. **Hierarchical Softmax:** бинарное дерево для быстрого вычисления

#pause

#align(center)[#text(size: 22pt)[#emoji.bubble Word2Vec обучается за O(N) вместо O(N^2)]]

== PyTorch реализация #emoji.robot

```python
import torch
import torch.nn as nn
import torch.optim as optim

# Подготовка данных
sentences = ["я люблю программирование", "я люблю машинное обучение"]
vocab = {"я": 0, "люблю": 1, "программирование": 2, "машинное": 3, "обучение": 4}

# CBOW dataset
def create_cbow_data(sentences, window=2):
    data = []
    for sent in sentences:
        words = sent.split()
        indices = [vocab[w] for w in words]
        for i in range(len(indices)):
            context = indices[max(0, i-window):i] + \
                      indices[i+1:min(len(indices), i+window+1)]
            target = indices[i]
            data.append((context, target))
    return data

# Обучение
def train_cbow(model, data, epochs=100):
    criterion = nn.CrossEntropyLoss()
    optimizer = optim.Adam(model.parameters(), lr=0.01)
    
    model.train()
    for epoch in range(epochs):
        total_loss = 0
        for context, target in data:
            optimizer.zero_grad()
            
            # Forward
            context_tensor = torch.LongTensor([context])
            output = model(context_tensor)
            target_tensor = torch.LongTensor([target])
            
            # Loss
            loss = criterion(output, target_tensor)
            
            # Backward
            loss.backward()
            optimizer.step()
            
            total_loss += loss.item()
        
        if (epoch + 1) % 10 == 0:
            print(f"Epoch {epoch+1}, Loss: {total_loss/len(data):.4f}")

# Запуск
vocab_size = len(vocab)
embed_dim = 10
model = CBOW(vocab_size, embed_dim)
data = create_cbow_data(sentences)
train_cbow(model, data)

# Получение векторов
word_vectors = model.embeddings.weight.data
print("Вектор 'программирование':", word_vectors[2])
```

= FastText #emoji.bolt

== Почему нужен FastText? #emoji.face.think

**Проблема Word2Vec:**

1. **Неизвестные слова (Out-of-Vocabulary):**
   - Если слова нет в словаре → получить его вектор невозможно
   
2. **Морфология:**
   - Слова "бегут", "бежал", "бежать" не связаны векторно
   - Корень теряется

3. **Редкие слова:**
   - Слишком мало примеров для обучения

#pause

#align(center)[#text(size: 28pt)[#emoji.lightbulb Решение: субсловные векторы!]]

== Архитектура FastText #emoji.builder

**FastText (Mikolov et al., 2017)** – Word2Vec + n-граммы символов.

#pause

#align(center)[
  #image("/assets/image-16.png")
]

#pause

*Как работает:*

1. **Разбиваем слово на n-граммы символов:**
   - "apple" → `<ap`, `app`, `ppl`, `ple`, `le>`
   - `<apple`, `apple>` (граничные токены)

2. **Вектор слова = сумма векторов n-грамм:**
   - math.inline[$v_"word" = sum_"n-gram" v_"ngram"$]

3. **CBOW/Skip-gram на n-граммах**

== Преимущества FastText #emoji.checkmark

#align(center)[
  #table(
    columns: (auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Свойство*], [*FastText*],
    ),
    "Неизвестные слова", "✅ Есть векторы (из n-грамм)",
    "Морфология", "✅ Учтена через символы",
    "Редкие слова", "✅ Лучше, чем Word2Vec",
    "Скорость", "⚡ Чуть медленнее Word2Vec",
  )
]

#pause

#align(center)[#text(size: 24pt)[#emoji.bubble "программирование" ≈ "программ" + "ограмм" + ...]]

== Практика: FastText #emoji.notebook

```python
# Установка: pip install fasttext
import fasttext

# 1. Обучение модели (на большом корпусе)
# Формат: одна строка = один документ
# Можно загрузить википедию или твиты

model = fasttext.train_unsupervised(
    "corpus.txt",
    model='cbow',      # или 'skipgram'
    dim=100,           # размерность эмбеддингов
    minCount=5,        # мин частота слова
    epoch=5,           # эпохи обучения
    wordNgrams=2,      # n-граммы в слове (2-3 обычно)
)

# 2. Получение вектора слова
vector = model.get_word_vector("программирование")
print(f"Размерность: {vector.shape}")  # (100,)

# 3. Поиск ближайших слов
neighbors = model.get_nearest_neighbors("король", k=5)
print("Ближайшие слова к 'король':")
for score, word in neighbors:
    print(f"  {word}: {score:.3f}")

# 4. Неизвестное слово (OOV)
# FastText всегда дает вектор!
vector_unknown = model.get_word_vector("непонятноебезобразие")
print(f"Вектор OOV слова: {vector_unknown}")
```

== Задачи, решаемые FastText #emoji.toolbox

=== Классификация текстов
```python
# Обучение классификатора
model = fasttext.train_supervised(
    "train.txt",  # формат: __label__pos текст
    lr=0.5,
    epoch=25,
    wordNgrams=2,
    dim=100
)

# Предсказание
label, prob = model.predict("Отличный фильм!")
print(label, prob)  # ('__label__pos', [0.95])
```

=== Поиск семантически близких слов
- Для поиска синонимов
- Для расширения запросов

=== Анализ тональности
- Обучение на разметке + вектора слов

= Итоги #emoji.camera.flash

== Эволюция методов #emoji.tree

#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Метод*], [*Принцип*], [*Преимущество*],
    ),
    "One-Hot", "Статистика", "Простота",
    "BoW/TF-IDF", "Частоты", "Информативность",
    "Word2Vec", "Нейросеть", "Семантика",
    "FastText", "N-граммы", "OOV + морфология",
  )
]

== Ключевые моменты #emoji.flag

1. **Word Embeddings** – плотные векторы слов
   - Меньше памяти, больше семантики

2. **Word2Vec** – нейросеть для обучения векторов
   - **CBOW** – быстрый, хорош для частых слов
   - **Skip-gram** – лучше для редких слов

3. **FastText** – субсловные векторы
   - Работает с неизвестными словами
   - Учитывает морфологию
   - Сумма n-грамм символов

4. **PyTorch реализация**
   - Embedding слой → Усреднение → Linear → Softmax

#focus-slide([Практика!])

#focus-slide([Вопросы? #emoji.face.triumph])

#focus-slide(["Спасибо за внимание!"])