# 🚀 Algoritmos Puros / Algorithms Pure — Scheme

Implementaciones de la [Fase 1 — Algoritmos Puros](https://yorche3.github.io/programming_languages/ROADMAP/#fase-1--algoritmos-puros--algorithms-pure-) en **Scheme**: ordenamientos elementales, estructuras de datos propias, ordenamientos óptimos y distribuidos, y búsqueda.

Los módulos de esta fase trabajan de forma **funcional**: `naive_sort` recibe una lista de enteros y devuelve una lista nueva ordenada (las listas de Scheme son inmutables) y `efficient_sort` recibe un vector de enteros y devuelve un vector nuevo, sin mutar la entrada. El caso nulo se representa con `#f` como indicador de fallo (no se lanzan excepciones): en los módulos con listas, `'()` es la única lista vacía y no se distingue de `null`; en `efficient_sort`, `#f` nunca se confunde con el vector vacío `#()`.

---

## 📂 Módulos / Modules

| Módulo | Especificación | Enfoque | Tests | Estado |
|--------|---------------|---------|:-----:|:------:|
| [`naive_sort/`](naive_sort/) | [05_Naive_Sort](https://yorche3.github.io/programming_languages/core/algorithms/05_Naive_Sort/) | `guile` (SRFI-64) y `mit-scheme` + `scmunit` | 24 | ✅ |
| [`data_structures_basics/`](data_structures_basics/) | [06_Data_Structures_Basics](https://yorche3.github.io/programming_languages/core/algorithms/06_Data_Structures_Basics/) | `guile` (SRFI-64) | 85 | ✅ |
| [`data_structures_advanced/`](data_structures_advanced/) | [07_Data_Structures_Advanced](https://yorche3.github.io/programming_languages/core/algorithms/07_Data_Structures_Advanced/) | `guile` (SRFI-64) | 149 | ✅ |
| [`efficient_sort/`](efficient_sort/) | [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) | `guile` (SRFI-64) | 332 | ✅ |

---

## 📁 Estructura / Structure

```text
algorithms/
├── naive_sort/                                # 05_Naive_Sort
│   ├── .gitignore                             # *.log
│   ├── src/
│   │   └── naive_sort.scm                     # 3 funciones + helper remove-first
│   ├── test/
│   │   ├── naive_sort_tests_guile.scm         # GNU Guile + SRFI-64
│   │   └── naive_sort_tests.scm               # MIT/GNU Scheme + scmunit
│   └── README.md
├── data_structures_basics/                    # 06_Data_Structures_Basics
│   ├── .gitignore                             # *.log
│   ├── src/
│   │   └── data_structures_basics.scm         # SRFI-9 records: Node, LinkedList, Stack, Queue
│   ├── test/
│   │   └── data_structures_basics_tests_guile.scm # GNU Guile + SRFI-64
│   └── README.md
├── data_structures_advanced/                  # 07_Data_Structures_Advanced
│   ├── .gitignore                             # *.log
│   ├── src/
│   │   └── data_structures_advanced.scm       # R7RS library: Node, TreeNode, BinaryTree, GraphNode, Graph
│   ├── test/
│   │   └── data_structures_advanced_tests_guile.scm # GNU Guile + SRFI-64
│   └── README.md
└── efficient_sort/                            # 08_Efficient_Sort
    ├── .gitignore                             # *.log
    ├── src/
    │   └── efficient_sort.scm                 # Quick, Merge, Heap y rojo-negro + nodo `<red-black-node>`
    ├── test/
    │   └── efficient_sort_tests_guile.scm     # GNU Guile + SRFI-64
    └── README.md
```

---

## 🛠️ Patrón común / Common Pattern

| Característica | Descripción |
|---------------|-------------|
| **Runtime** | GNU Guile 3.0.9 y MIT/GNU Scheme 12.1 (los dos runtimes del repositorio) |
| **CLI** | `guile --no-auto-compile -s <suite>_guile.scm` y `SCMUNIT_PATH=… mit-scheme --quiet --load <suite>.scm`, desde `test/` |
| **Andamiaje** | ✍️ Estructura manual (`mkdir -p src test`), la que ya usan [`foundations/numbers/`](../foundations/numbers/) y `foundations/unit_test/calculator/` |
| **Framework de tests** | `scmunit` para MIT/GNU Scheme y SRFI-64 para Guile, uno por suite |
| **Runner** | Cada runtime ejecuta su suite con `--load` / `-s`; no hay `run_tests.scm` |
| **Separación** | `src/` (módulo) ↔ `test/` (una suite por runtime) |
| **Módulo fuente** | Un único `src/<modulo>.scm` con funciones `define`, como `numbers.scm` |
| **API** | Una función por algoritmo: `(selection-sort arr)`, `(bubble-sort arr)`, `(insertion-sort arr)` |
| **Naming** | `kebab-case` en la API (convención de Scheme); los nombres `snake_case` de la especificación se conservan en los casos y en el mensaje del contrato |
| **Inmutabilidad** | Las listas son inmutables: los algoritmos construyen una lista nueva y las pruebas no necesitan copias. En `efficient_sort` el vector de entrada tampoco se muta: la salida es un vector nuevo |
| **Nulabilidad** | `#f` como indicador de fallo; la lista vacía es `'()` y el vector vacío, `#()` |
| **Mensajes de aserción** | Nombre del caso o del `testcase` con el formato `"{algorithm} should sort {caso}"` (scmunit no admite mensajes por aserción) |
| **Verificación estática** | No hay compilador previo: la comprobación es la carga del módulo por las suites. Guile avisa `possibly unbound variable` al autocompilar suites con `(load "../src/…")`; se evita con `--no-auto-compile` |
| **Artefactos** | `*.log` (registros que escriben las suites) — ignorados por el `.gitignore` del módulo |
| **Particularidades** | `remove` es de SRFI-1 y no está en el entorno base → helper propio `remove-first`; `(cdr '())` es un error, así que la guarda `n <= 1` debe ser explícita; los `let` con nombre sustituyen a los bucles imperativos |

---

## 🚀 Compilación rápida / Quick Build

```bash
# Naive Sort Tests
cd naive_sort/test
guile --no-auto-compile -s naive_sort_tests_guile.scm
SCMUNIT_PATH="$HOME/.local/share/scmunit/scmunit.scm" mit-scheme --quiet --load naive_sort_tests.scm

# Data Structures Basics Tests
cd ../../data_structures_basics/test
guile --no-auto-compile -s data_structures_basics_tests_guile.scm

# Data Structures Advanced Tests
cd ../../data_structures_advanced/test
guile --no-auto-compile -s data_structures_advanced_tests_guile.scm

# Efficient Sort Tests
cd ../../efficient_sort/test
guile --no-auto-compile -s efficient_sort_tests_guile.scm
```

---

## ▶️ Siguiente / Next

👉 Continúa con los módulos pendientes de esta fase en el [Roadmap](https://yorche3.github.io/programming_languages/ROADMAP/).

👉 Continue with the pending modules of this phase in the [Roadmap](https://yorche3.github.io/programming_languages/ROADMAP/).

---

*[← Volver a Core](../README.md)*

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
