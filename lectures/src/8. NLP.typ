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
    title: [8. Natural Language Processing],
    subtitle: [Tokenization, Stemming, BoW, TF-IDF],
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

= Введение в NLP #emoji.balloon

== Что такое NLP? #emoji.face.think

**Natural Language Processing** – это область искусственного интеллекта, которая занимается взаимодействием компьютеров с естественным языком.

#pause

*Цели NLP:*
- Понимание и анализ человеческого языка
- Генерация текста
- Машинный перевод
- Классификация и поиск информации

= Предобработка текста #emoji.filebox

== Основные этапы #emoji.star

#slide(
  repeat: 4,
  self => {
    let (uncover, only, alternatives) = utils.methods(self)
    diagram(
      spacing: 10pt,
      cell-size: (10mm, 10mm),
      edge-stroke: 1.5pt,
      edge-corner-radius: 5pt,
      mark-scale: 100%,

      node((0, 0), [Raw Text], width: 25mm, fill: green.lighten(60%), stroke: 1pt + green.darken(20%)),
      pause,
      node((2, 0), [Нормализация], width: 25mm, fill: orange.lighten(60%), stroke: 1pt + orange.darken(20%)),
      pause,
      node((4, 0), [Токенизация], width: 25mm, fill: red.lighten(60%), stroke: 1pt + red.darken(20%)),
      pause,
      node((6, 0), [Очистка], width: 25mm, fill: blue.lighten(60%), stroke: 1pt + blue.darken(20%)),

      edge((0, 0), (2, 0), "->"),
      edge((2, 0), (4, 0), "->"),
      edge((4, 0), (6, 0), "->"),
    )
  }
)

== Токенизация #emoji.scissors

**Токенизация** – это процесс разбиения текста на единицы (токены).

#pause

*Типы токенизации:*

#pause

1. **По словам (Word Tokenization)**
   - "Привет, как дела?" → ["Привет", ",", "как", "дела", "?"]

#pause

2. **По предложениям (Sentence Tokenization)**
   - "Я учусь. Мне интересно." → ["Я учусь.", "Мне интересно."]

#pause

3. **По символам (Character Tokenization)**
   - "NLP" → ["N", "L", "P"]

#pause

4. **По подсловам (Subword Tokenization)**
   - "playing" → ["play", `"##ing"`]

#align(center)[
  #text(size: 25pt)[#emoji.warning Важно: токенизация зависит от языка!]
]

== Примеры токенизации #emoji.notebook

```python
import re
from nltk import word_tokenize, sent_tokenize

text = "Привет, как дела? Я учусь в университете!"

# Простая токенизация по словам
tokens = re.findall(r'\w+', text.lower())
print(tokens)
# ['привет', 'как', 'дела', 'я', 'учусь', 'в', 'университете']

# Библиотеки для токенизации
words = word_tokenize(text)  # NLTK
sentences = sent_tokenize(text)  # NLTK

# Современные подходы (BERT, GPT)
from transformers import AutoTokenizer
tokenizer = AutoTokenizer.from_pretrained("bert-base-uncased")
tokens = tokenizer.tokenize(text)
```

== Стемминг и Лемматизация #emoji.page

*Стемминг* – это грубое отсечение окончаний и суффиксов.

#pause

*Лемматизация* – это приведение слова к нормальной форме (лемме) с использованием словаря.

#pause

#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Слово*], [*Стемминг*], [*Лемматизация*],
    ),
    "программирование", "программ", "программирование",
    "программисты", "программист", "программист",
    "бежал", "беж", "бежать",
    "бегут", "бегут", "бежать",
  )
]

#pause

*Методы стемминга:*
- Porter Stemmer (English)
- Snowball Stemmer (multilingual)
- Lancaste Stemmer
#pagebreak()


*Методы лемматизации:*
- Морфологический анализ
- WordNet (English)
- pymorphy2 (Russian)

#focus-slide("Stemming vs Lemmatization")

== Практика: обработка русского языка #emoji.robot

```python
import pymorphy2
from nltk.stem.snowball import SnowballStemmer

# Лемматизация (русский)
morph = pymorphy2.MorphAnalyzer()
word = "программистами"
lemma = morph.parse(word)[0].normal_form
print(f"{word} → {lemma}")  # программистами → программист

# Стемминг (русский)
stemmer = SnowballStemmer("russian")
words = ["программист", "программисты", "программистом"]
for w in words:
    print(f"{w} → {stemmer.stem(w)}")
# программист → программист
# программисты → программист
# программистом → программист
```

= Методы векторизации #emoji.bow

== Bag of Words (BoW) #emoji.shopping

**BoW** – это простой метод представления текста в виде вектора частот слов.

#pause

*Алгоритм:*
1. Создать словарь всех уникальных слов в корпусе
2. Для каждого документа посчитать частоту каждого слова
3. Представить документ как вектор

*Проблемы BoW:*
- Не учитывает порядок слов
- Не учитывает контекст
- Большое разреженное представление

== TF-IDF #emoji.chart.up

**TF-IDF** (Term Frequency-Inverse Document Frequency) – это улучшение BoW.

#pause

*TF (Term Frequency)* – частота слова в документе:
#math.inline[$"TF"(t, d) = "count"(t, d) / "count"(d)$]

#pause

*IDF (Inverse Document Frequency)* – обратная документная частота:
#math.inline[$"IDF"(t) = log N dot "df"(t)$]

#pause

`TF-IDF = TF * IDF`

#pause

*Интуиция:*
- Частые слова во всем корпусе (как "и", "в") получают низкий вес
- Уникальные слова получают высокий вес

#pause

#align(center)[#text(size: 30pt)[#emoji.bubble TF-IDF лучше BoW для поиска информации]]

== Сравнение методов #emoji.scales

#align(center)[
  #table(
    columns: (auto, auto, auto, auto),
    inset: 10pt,
    align: center,
    table.header(
      [*Метод*], [*Порядок слов*], [*Контекст*], [*Размерность*],
    ),
    "BoW", "❌", "❌", "Высокая",
    "TF-IDF", "❌", "❌", "Высокая",
    "Word2Vec", "✅", "✅", "Средняя",
    "BERT", "✅", "✅", "Большая",
  )
]

== Практика: BoW и TF-IDF #emoji.notebook

```python
from sklearn.feature_extraction.text import CountVectorizer, TfidfVectorizer

texts = [
    "машинное обучение это интересно",
    "машинное обучение и глубокое обучение",
    "естественный язык обработка данных"
]

# BoW
bow_vectorizer = CountVectorizer()
bow_matrix = bow_vectorizer.fit_transform(texts)
print("Vocabulary:", bow_vectorizer.get_feature_names_out())
print("BoW matrix:\n", bow_matrix.toarray())

# TF-IDF
tfidf_vectorizer = TfidfVectorizer()
tfidf_matrix = tfidf_vectorizer.fit_transform(texts)
print("\nTF-IDF matrix:\n", tfidf_matrix.toarray())
```

= Advanced #emoji.book

== N-граммы #emoji.chain

**N-граммы** – это последовательности из N токенов.

#pause

*Виды:*
- **Unigram (1-gram)**: отдельные слова
- **Bigram (2-gram)**: пары слов: "машинное обучение", "естественный язык"
- **Trigram (3-gram)**: тройки слов: "обработка естественного языка"

#pause

*Применения:*
- Предсказание следующего слова
- Статистический анализ языка
- NLP задачи

#pause

*Проблема:* экспоненциальный рост размерности

== Мешок N-грамм (n-gram BoW) #emoji.bagel

```python
from sklearn.feature_extraction.text import CountVectorizer

texts = [
    "машинное обучение это интересно",
    "машинное обучение и глубокое обучение"
]

# Bigram BoW
bigram_vectorizer = CountVectorizer(ngram_range=(1, 2))
bigram_matrix = bigram_vectorizer.fit_transform(texts)

print("Features:", bigram_vectorizer.get_feature_names_out())
# ['и', 'и глубокое', 'глубокое', 'глубокое обучение', 'интересно', 
#  'машинное', 'машинное обучение', 'обучение', 'обучение это', 
#  'обучение и', 'это', 'это интересно']
```

== Векторизация слов #emoji.planet

*До этого момента:* всё было о векторизации документов.

#pause

*Но:* как векторизовать отдельные слова для семантики?

#pause

#align(center)[#emoji.blueberries Идея: слова в контексте похожи → близкие векторы]

=== Word2Vec (Skip-gram, CBOW)
- Нейросеть предсказывает контекстные слова
- Векторы ~300 измерений

=== GloVe
- Матричный факторизациия
- Учит частоты совместных появлений

=== FastText
- Субсловные векторы
- Работает с неизвестными словами

#pagebreak()

*В эпоху трансформеров:* эти методы используются для инициализации весов или как эмбеддинги.

== Трансформеры #emoji.truck

**BERT, GPT, RoBERTa** – современные SOTA модели.

#pause

*Ключевые особенности:*
- Контекстуальные эмбеддинги (слово разное в разных контекстах)
- Attention mechanism (понимание связей между словами)
- Pre-training + Fine-tuning

= Валидация в NLP #emoji.glass

== Особенности NLP задач #emoji.warning

- *Размер датасетов* – часто мало (по сравнению с CV)
- *Несбалансированные классы* – особенно в тематических моделях
- *Кросс-валидация по документам* – разбивать по документам, а не токенам

#pause

*Метрики:*
- **F1-score** (взвешенный/микро) – для несбалансированных данных
- **Accuracy** – для сбалансированных
- **BLEU, ROUGE** – для генерации текста

== Практика: полный NLP пайплайн #emoji.robot

```python
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import f1_score
import pymorphy2

# 1. Загрузка данных
df = pd.read_csv("texts.csv")

# 2. Предобработка
morph = pymorphy2.MorphAnalyzer()
def preprocess(text):
    # Токенизация + лемматизация
    words = text.lower().split()
    lemmas = [morph.parse(w)[0].normal_form for w in words]
    return " ".join(lemmas)

df['processed'] = df['text'].apply(preprocess)

# 3. Векторизация
vectorizer = TfidfVectorizer(max_features=5000)
X = vectorizer.fit_transform(df['processed'])
y = df['label']

# 4. Разделение (стратифицированное!)
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, stratify=y, random_state=42
)

# 5. Обучение
model = LogisticRegression()
model.fit(X_train, y_train)

# 6. Оценка
y_pred = model.predict(X_test)
f1 = f1_score(y_test, y_pred, average='weighted')
print(f"F1-score: {f1:.3f}")
```

= Итоги #emoji.camera.flash

== Ключевые моменты #emoji.flag

1. **Предобработка** – основа NLP:
   - Токенизация
   - Лемматизация/Стемминг
   - Очистка (стоп-слова, пунктуация)

2. **Векторизация**:
   - BoW – простой, но эффективный
   - TF-IDF – учит важность слов
   - N-grams – захватывает контекст

3. **Современные методы**:
   - Word Embeddings (Word2Vec, GloVe)
   - Трансформеры (BERT, GPT)

4. **Валидация**:
   - Всегда используйте стратификацию
   - F1-score для несбалансированных задач

== Что дальше? #emoji.arrow

*Для практики:*
- Классификация текстов (spam, sentiment, topic)
- Поиск информации (search engine)
- Генерация текста (GPT fine-tuning)

#pause

#align(center)[#text(size: 35pt)[#emoji.face.hug Удачи в NLP!]]

#focus-slide([Вопросы? #emoji.face.triumph])

#focus-slide(["Спасибо за внимание!"])