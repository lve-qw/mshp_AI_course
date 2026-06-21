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
    title: [2. Ансамбли и Метрики],
    subtitle: [Сила толпы моделей],
    author: config.author,
    date: config.date,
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

= Летучка #emoji.airplane

= Зачем ансамбли? #emoji.arm.muscle

== Мотивация #emoji.rocket

Ансамбли — комбинация нескольких моделей для снижения ошибки:

#pause

- *Bias-Variance tradeoff*: усреднение снижает variance (бэггинг), bias (бустинг)
- *No Free Lunch*: одна модель не универсальна → толпа лучше

#pause

- В соревнованиях: +5-20% к лидерборду!

#pagebreak()

#figure(
  box(
    image("../../assets/mems/ensemble_power.jpg", height: 12cm),
    clip: true,
    radius: 20pt
  )
)

#focus-slide([Одна модель $arrow$ Overfit \ Ансамбль $arrow$ Стабильность] + emoji.sparkles)

= Bagging: Random Forest #emoji.tree

== Random Forest #emoji.tree.xmas #emoji.tree.xmas #emoji.tree.xmas

- *Bootstrap Aggregating (Bagging)*: сэмплируем данные с возвращением, строим деревья
- Каждое дерево: случайный subset фич $sqrt("n_features")$
#pause
- Финал: majority vote (classification) | mean (regression)

#pagebreak()

#figure(
  image("../../assets/mems/random_forest.png", height: 10cm)
)

== Математика простая #emoji.abacus

#align(center + horizon)[
  $ hat(y) = (1 slash B) sum_(i=1)^B T_i(x) $
  
  #v(1em)
  
  #text(size: 20pt)[$T_i$ — дерево на bootstrap-сэмпле]
]

#focus-slide("RF = деревья + случайность = robustness")

= Boosting: Gradient Boosting #emoji.car.racing

== Gradient Boosting Machines (GBM) #emoji.rainbow

- Последовательное обучение: каждое дерево фиксит ошибки предыдущих
- *Additive model*: $F(x) = sum_m h_m(x)$
#pause
- Популярно: XGBoost, LightGBM, CatBoost

#pagebreak()

#figure(
  image("../../assets/mems/gradient_sequence.jpg")
)

== Базовая математика #emoji.brain

#columns(2)[
  == Итеративный процесс
  
  $F_0(x) = "argmin"_f sum_i L(y_i, f(x_i))$
  
  $F_m(x) = F_(m-1)(x) + nu * h_m(x)$
  
  #v(1em)
  $h_m = "argmin"_h sum_i L(y_i, F_(m-1)(x_i) + nu * h(x_i))$
]

#columns(2)[
  == Градиентный спуск
  
  Приближаем градиентом:
  
  $g_(i,m) = - [partial L / partial F_(m-1)(x_i)]$
  
  $h_m = "argmin"_h sum_i L(y_i, F_(m-1) + nu h) approx sum_i g_(i,m)^2$
  
  #v(1em)
  #text(size: 18pt)[Дерево фиттит *residuals* (градиенты loss)!]
]

#focus-slide("Loss: MSE (reg), LogLoss (classif), Custom" + emoji.darts)

== Практические GBM #emoji.laptop

- *XGBoost*: точный, GPU, reg: L1/L2
- *LightGBM*: leaf-wise, histogram, fast на больших данных
- *CatBoost*: native cats, ordered boosting (anti-overfit)

#pagebreak()

= Voting Ensembles #emoji.thumb.up

== Hard / Soft Voting #emoji.notepad

#table(
  columns: (auto, auto),
  inset: 10pt,
  align: center,
  table.header([*Тип*], [*Описание*]),
  [Hard Voting],
  [Majority vote: argmax sum pred_class],
  [Soft Voting],
  [Weighted avg вероятностей: argmax sum prob],
)

#align(center)[
  #text(size: 22pt)[Soft > Hard: использует уверенность!]
]

== Когда использовать #emoji.lightning

- Быстрый ансамбль разно моделей (LR + RF + XGBoost)
- Генерализация: diverse models!

= Stacking #emoji.books

== Stacking (Stacked Generalization) #emoji.tower

- *Meta-learning*: base models → level-1 preds → meta-model
#pause
- Обязательно: *out-of-fold* (CV) для level-1, чтобы no leakage


== Многоуровневый Stacking #emoji.diving

#columns(2)[
  == Level 0 (Base)
  
  Diverse: RF, GBMs, NN, LR
  
  == Level 1 (Meta)
  
  Simple: Ridge/LR/LogReg
  
  == Level 2 (Super-meta)
  
  Опционально: ещё ансамбль
]

= Советы по ансамблям #emoji.swords

== RF & Bagging #emoji.tree

- `n_estimators`: 100-1000 (больше = stable)
- `max_depth`: 10-20, `min_samples_split`: 2-10
- `bootstrap=True`, `max_features="sqrt"`

#focus-slide("OOB score для тюнинга без валидации!")

== GBM Tuning #emoji.guitar

- `learning_rate`: 0.01-0.3 (меньше → больше trees)
- `subsample`: 0.8 (stochastic GB)
- `n_estimators`: early_stopping!
- `colsample_bytree`: 0.6-1.0 (diversity)

#focus-slide("XGBoost: `scale_pos_weight` для imbalance")

== Stacking Советы #emoji.axe

- Base: 3-5 diverse models (diff algos/fam)
- Folds: 5-10 CV, stack preds
- Meta: linear models, добавь raw feats + stack feats
- Опасно: no diversity → correlated errors
- Libs: `mlxtend`, `sklearn.ensemble.StackingClassifier`

= Итоги #emoji.trophy

#focus-slide([
  Ансамбли = *must-have* в comp DS!
  #pause\
  RF для старта, GB для топа, Stacking для экстра
  #pause\
  Математика: градиенты + деревья = магия
])

== Домашка #emoji.airplane.takeoff

- Построить RF + XGBoost baseline
- Stacking: 3 base + LR meta → lb submit
- Тюнинг: Optuna?/GridSearch на val score
- Cookbook: ансамбль-шаблон в реп

#focus-slide([
  Все молодцы #emoji.face.hug \ Спасибо!
])