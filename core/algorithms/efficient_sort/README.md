# Efficient Sort — Scheme

Implementación de la especificación [08_Efficient_Sort](../../../../docs/core/algorithms/08_Efficient_Sort.md) en **Scheme** (GNU Guile), con un enfoque funcional manual sobre vectores y registros SRFI-9.

**ES:** El módulo implementa a mano Quick Sort (Hoare, pivote central), Merge Sort top-down, Heap Sort sobre un max-heap plano y un ordenamiento por árbol rojo-negro LLRB 2-3 con contador de duplicados. Sin gestor de dependencias, sin bibliotecas de ordenación y con pruebas en SRFI-64.

**EN:** The module hand-implements Quick Sort (Hoare, middle pivot), top-down Merge Sort, Heap Sort on a flat max-heap, and sorting through a counted LLRB 2-3 red-black tree. No dependency manager, no sorting libraries, and SRFI-64 tests.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| [`src/efficient_sort.scm`](src/efficient_sort.scm) | Módulo GNU Guile (`define-module`): las cuatro operaciones del contrato más el nodo `<red-black-node>` y las ayudas internas de paso / GNU Guile module: the four contract operations plus the `<red-black-node>` record and internal step helpers |
| [`test/efficient_sort_tests_guile.scm`](test/efficient_sort_tests_guile.scm) | Suite unitaria SRFI-64 con los casos de la especificación, invariantes de heap y de rojo-negro, y la comprobación de propiedad de la entrada / SRFI-64 suite with the specification cases, heap and red-black invariants, and input-ownership checks |
| [`.gitignore`](.gitignore) | Excluye el registro generado por SRFI-64 (`*.log`) / Ignores the SRFI-64 log (`*.log`) |

```text
efficient_sort/
├── src/
│   └── efficient_sort.scm
├── test/
│   └── efficient_sort_tests_guile.scm
├── .gitignore
└── README.md
```

> **Nota de desviación / Deviation note:**
> **ES:** La especificación propone `src/efficient_sort.ext`, `test/efficient_sort_test.ext` y `test/run_tests.ext`. El layout real conserva la separación `src/` ↔ `test/`, pero no existe `run_tests`: la suite se ejecuta invocando `guile` sobre el archivo del framework, como en la base homologada `data_structures_basics`. El nombre del archivo de pruebas termina en `_tests_guile.scm` porque nombra el framework (SRFI-64) y el intérprete verificado, y el runner del sprint descubre cualquier `test/*_guile.scm`.
> **EN:** The specification proposes `src/efficient_sort.ext`, `test/efficient_sort_test.ext`, and `test/run_tests.ext`. The real layout keeps the `src/` ↔ `test/` split but has no `run_tests`: the suite runs by invoking `guile` on the framework file, as in the homologated `data_structures_basics` base. The test file name ends in `_tests_guile.scm` because it names the framework (SRFI-64) and the verified interpreter, and the sprint runner discovers any `test/*_guile.scm`.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** Proyecto creado a mano, sin generadores ni andamiaje externo. No hubo comandos de inicialización: se escribieron el módulo y la suite directamente y se verificaron con el intérprete. El contrato se declara en la lista `#:export` del módulo (Quick, Merge, Heap y rojo-negro); los nodos y las ayudas de paso quedan fuera de la exportación y la suite los alcanza con `@@`, que es la vía que la especificación describe como **Vía A** (pruebas internas del módulo).

**EN:** Hand-written project, no generators or external scaffolding. No initialisation commands were run: the module and suite were written directly and verified with the interpreter. The contract is declared in the module's `#:export` list (Quick, Merge, Heap, red-black); nodes and step helpers stay unexported and the suite reaches them with `@@`, the route the specification describes as **Path A** (internal module tests).

---

## 📄 Configuración clave / Key Configuration

**ES:** No hay archivos de build, manifiestos ni gestores de paquetes. La configuración efectiva son tres decisiones verificadas en el código y en la ejecución: (1) `define-module (efficient_sort)` con `#:use-module (srfi srfi-9)` fija el registro `<red-black-node>`; (2) el módulo se carga con `(load "src/efficient_sort.scm")` seguido de `(use-modules (efficient_sort))`, sin ruta de instalación ni `GUILE_LOAD_PATH`; (3) la suite usa `(srfi srfi-64)`, que Guile 3.0.9 incluye en su instalación estándar. `.gitignore` excluye `*.log`, el registro que SRFI-64 escribe en `test/`.

**EN:** There are no build files, manifests, or package managers. The effective configuration is three decisions verified in code and execution: (1) `define-module (efficient_sort)` with `#:use-module (srfi srfi-9)` fixes the `<red-black-node>` record; (2) the module is loaded with `(load "src/efficient_sort.scm")` followed by `(use-modules (efficient_sort))`, with no install path or `GUILE_LOAD_PATH`; (3) the suite uses `(srfi srfi-64)`, which Guile 3.0.9 ships in its standard installation. `.gitignore` excludes `*.log`, the log SRFI-64 writes under `test/`.

---

## 🚀 Compilación y ejecución / Build & Run

**Requisitos / Requirements:** GNU Guile 3.0.9 y SRFI-64 (incluida en la instalación estándar) / GNU Guile 3.0.9 and SRFI-64 (bundled with the standard installation).

```bash
cd scheme/core/algorithms/efficient_sort
guile -c '(use-modules (system base compile)) (compile-file "src/efficient_sort.scm")'
cd test && guile --no-auto-compile -s efficient_sort_tests_guile.scm
```

**Salida real / Actual output:**

```text
%%%% Starting test efficient_sort  (Writing full log to "efficient_sort.log")
# of expected passes      332
```

**ES:** Compilación y suite salieron con código `0` y sin warnings; la salida de compilación está vacía. El runner de evidencia del sprint ejecuta además cada `test/*_guile.scm` con un envoltorio de SRFI-64 que devuelve código distinto de cero si hay fallos, porque la suite directa termina en `0` con SRFI-64 aunque una aserción falle; su salida coincide con la de arriba. Acta: [`docs/evidence/algorithms/efficient_sort/scheme.md`](../../../../docs/evidence/algorithms/efficient_sort/scheme.md).

**EN:** Compilation and suite exited `0` with no warnings; compilation output is empty. The sprint evidence runner also drives each `test/*_guile.scm` through an SRFI-64 wrapper that exits non-zero on failures, because a plain SRFI-64 run still exits `0` when an assertion fails; its output matches the block above. Record: [`docs/evidence/algorithms/efficient_sort/scheme.md`](../../../../docs/evidence/algorithms/efficient_sort/scheme.md).

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quick-sort` | `vector de enteros o #f → vector nuevo o #f` | $O(n \log n)$ promedio, $O(n^2)$ peor / average, worst | Hoare con pivote central sobre una copia local; recursión en la partición menor y llamada de cola en la mayor; copia $O(n)$ / Hoare with middle pivot on a local copy; recurse into the smaller side, tail-call the larger; $O(n)$ copy |
| `merge-sort` | `vector de enteros o #f → vector nuevo o #f` | $O(n \log n)$ en todos los casos / all cases | Top-down, fusión manual estable (empate gana la izquierda); buffer de fusión $O(n)$ / Top-down, stable manual merge (ties pick left); $O(n)$ merge buffer |
| `heap-sort` | `vector de enteros o #f → vector nuevo o #f` | $O(n \log n)$ peor / worst | Max-heap plano sobre el vector; `heap-build` bottom-up $O(n)$; `sift-down` iterativo $O(1)$ auxiliar / Flat max-heap in the vector; bottom-up `heap-build` $O(n)$; iterative `sift-down` with $O(1)$ auxiliary space |
| `red-black-tree-sort` | `vector de enteros o #f → vector nuevo o #f` | $O(n \log(d+1))$ construir + $\Theta(n)$ emitir / build + emit | LLRB 2-3 persistente con `count` por clave; árbol $O(d)$ nodos vivos y salida $O(n)$ / Persistent LLRB 2-3 with per-key `count`; $O(d)$ live nodes and $O(n)$ output |

**ES:** `d` es el número de claves distintas y `n` el número de valores. Las cuatro operaciones leen el argumento y validan ausencia antes de mirar tamaño o contenido.

**EN:** `d` is the number of distinct keys and `n` the number of values. All four operations read the argument and check absence before looking at size or contents.

### Quick Sort: separar antes de ordenar / Separate before sorting

**ES:** El pivote no coloca cada valor en su posición final; solo divide. `partition` es la partición de Hoare con pivote tomado del **índice** central, elegido de nuevo en cada subproblema y nunca movido durante la partición. Dos recorridos (`up`/`down` en `let` con nombre) avanzan mientras el valor pertenece a su lado y se detienen en un valor mal colocado; el intercambio `swap!` los arregla a ambos y ambos índices avanzan incluso si los valores son iguales, de modo que los duplicados no bloquean el bucle. Cuando los índices se cruzan (`i >= j`) no queda región pendiente y se devuelve la frontera `j`, que es un índice, no la posición del pivote.

**EN:** The pivot does not place every value in its final slot; it only splits. `partition` is Hoare's scheme with the pivot taken from the **middle index**, reselected in every subproblem and never moved during the partition. Two scans (`up`/`down` as named `let` loops) advance while the value belongs to their side and stop on a misplaced value; `swap!` fixes both and both indices advance even on equal values, so duplicates cannot stall the loop. When the indices cross (`i >= j`) no pending region remains and the boundary `j` is returned — an index, not the pivot's position.

**ES:** Invariante: `arr[low..i)` contiene valores `<= pivote`, `arr(j..high]` contiene valores `>= pivote`, y la zona intermedia está pendiente. Al cruzar, `[low..j]` y `[j+1..high]` son subproblemas **estrictamente menores** que el actual, por lo que la recursión alcanza el caso de cero o un elemento. La partición cuesta $O(n)$; con divisiones comparables hay $\log_2 n$ niveles y $O(n \log n)$ comparaciones, pero un pivote determinista central admite entradas que dejan una parte de tamaño $n-1$ y suman $O(n^2)$.

**EN:** Invariant: `arr[low..i)` holds `<= pivot`, `arr(j..high]` holds `>= pivot`, and the middle zone is pending. After crossing, `[low..j]` and `[j+1..high]` are **strictly smaller** subproblems, so recursion reaches the zero/singleton case. Partitioning costs $O(n)$; comparable splits give $\log_2 n$ levels and $O(n \log n)$ comparisons, but a deterministic middle pivot admits inputs leaving a part of size $n-1$, summing to $O(n^2)$.

**ES:** Terminación y pila: `quick-sort-range` recurre primero en la partición menor (llamada no final) e itera la mayor (llamada de cola); el caso base es `low >= high`. Con la recursión de Scheme, la profundidad queda $O(\log n)$ y el peor caso de pila de la especificación se conserva. La implementación trabaja sobre `(vector-copy arr)`, así que el vector de entrada no se modifica y la copia añade $O(n)$ de memoria viva.

**EN:** Termination and stack: `quick-sort-range` recurses first into the smaller partition (non-tail call) and iterates the larger (tail call); the base case is `low >= high`. With Scheme's tail recursion the depth is $O(\log n)$, preserving the specification's worst-case stack bound. The implementation works on `(vector-copy arr)`, so the input vector is untouched and the copy adds $O(n)$ live memory.

### Merge Sort: ordenar antes de unir / Sort before joining

**ES:** `merge-sort-range` divide por tamaño `[lo, hi)` a la mitad hasta bloques de cero o un elemento y devuelve `(vector-copy arr lo hi)`: incluso el caso base es un vector **nuevo**, de modo que vacío y singleton también salen como contenedor distinto. `merge-vectors` recorre izquierda y derecha con tres índices (`i`, `j`, `k`) sobre una salida preasignada `(make-vector (+ ll rl) 0)`; no concatena listas ni desplaza elementos pendientes.

**EN:** `merge-sort-range` halves `[lo, hi)` by size down to zero/singleton blocks and returns `(vector-copy arr lo hi)`: even the base case is a **new** vector, so empty and singleton inputs also yield a different container. `merge-vectors` walks left and right with three indices (`i`, `j`, `k`) over a preallocated `(make-vector (+ ll rl) 0)` output; it neither concatenates lists nor shifts pending items.

**ES:** Invariante de fusión: la salida escrita está ordenada y contiene exactamente los elementos consumidos de ambas partes. La cabeza menor de las dos es el mínimo pendiente global porque cada cabeza es el mínimo de su parte ya ordenada; por eso tomar un elemento conserva la invariante y agotar ambas partes prueba orden y multiplicidad. El empate usa `<=`, que prefiere la cabeza izquierda: eso es estabilidad. Cada nivel consume $O(n)$ valores y la división por mitades da $O(\log n)$ niveles sin depender del orden inicial: la cota $O(n \log n)$ vale para todos los casos, a cambio de un buffer de fusión $O(n)$ además de la salida.

**EN:** Merge invariant: written output is sorted and contains exactly the consumed items of both parts. The smaller of the two heads is the global remaining minimum because each head is its own sorted part's minimum; taking one item therefore preserves the invariant, and exhausting both parts proves order and multiplicity. Ties use `<=`, preferring the left head: that is stability. Each level consumes $O(n)$ values and halving gives $O(\log n)$ levels regardless of the initial order: the $O(n \log n)$ bound holds in all cases, at the cost of an $O(n)$ merge buffer on top of the output.

### Heap Sort: conservar solo el orden necesario / Retain only the needed order

**ES:** El heap es una **cola de prioridad**: a diferencia de una cola FIFO, que atiende por llegada, sirve primero el máximo. Solo garantiza `padre >= hijos` en un max-heap; por transitividad la raíz es el máximo global y los hermanos no tienen orden entre sí. La forma es **completa**, así que los nodos viven implícitos en el vector, con hijos en `2i + 1` y `2i + 2`, sin objetos `Node` y con acceso y escritura $O(1)$.

**EN:** The heap is a **priority queue**: unlike a FIFO queue, which serves by arrival, it serves the maximum first. It only guarantees `parent >= children` in a max-heap; by transitivity the root is the global maximum, and siblings have no mutual order. The shape is **complete**, so nodes live implicitly in the vector at child indices `2i + 1` and `2i + 2`, with no `Node` objects and $O(1)$ access and writes.

**ES:** `heap-build` recorre los últimos padres hacia atrás (`i = n/2 … 1`, llamando a `sift-down` desde `i-1`): cuando se procesa un padre, sus subárboles hijos ya son heaps. No cuesta $n \log n$: cerca de la mitad de los nodos son hojas y la suma de costes por altura está acotada por $n \cdot \sum h/2^{h+1} = O(n)$. `sift-down` recibe el prefijo activo `[0, n)`, compara al padre con los hijos existentes, intercambia con el **mayor** y desciende por ese camino; se detiene en una hoja o en un padre ya suficiente. Elegir el hijo mayor es necesario: con el menor no se repararía el nivel. Es iterativo (bucle `let` sobre `root`), así que usa $O(1)$ de pila.

**EN:** `heap-build` walks the last parents backwards (`i = n/2 … 1`, calling `sift-down` from `i-1`): by the time a parent is processed, its child subtrees are already heaps. It does not cost $n \log n$: about half the nodes are leaves, and the height-weighted sum is bounded by $n \cdot \sum h/2^{h+1} = O(n)$. `sift-down` receives the active prefix `[0, n)`, compares the parent with the existing children, swaps with the **larger** one, and descends that path; it stops at a leaf or at an already sufficient parent. Picking the larger child is required: the smaller one would not repair the level. It is iterative (a `let` loop over `root`), so it uses $O(1)$ stack.

**ES:** Invariante de ordenación: «prefijo `[0, last)` es heap, sufijo `(last, n)` está ordenado, y todo valor del prefijo es `<=` todo valor del sufijo». Cada iteración intercambia la raíz máxima con `last`, reduce el prefijo y ejecuta `sift-down` sobre `last`, restaurando el heap; hay $O(n)$ extracciones de $O(\log n)$. Termina cuando `last = 0`. El vector de trabajo es `(vector-copy arr)`, así que la entrada no se modifica y la propiedad de la salida es del llamador.

**EN:** Sorting invariant: “prefix `[0, last)` is a heap, suffix `(last, n)` is sorted, and every prefix value is `<=` every suffix value”. Each iteration swaps the maximum root with `last`, shrinks the prefix, and runs `sift-down` over `last`, restoring the heap; there are $O(n)$ extractions of $O(\log n)$. It terminates at `last = 0`. The working vector is `(vector-copy arr)`, so the input is untouched and the caller owns the output.

### Rojo-negro LLRB: ordenar enlaces sin formar una cadena / Order links without forming a chain

**ES:** Un ABB ordena subárboles completos (todas las claves izquierdas menores, todas las derechas mayores), pero una entrada creciente lo convertiría en cadena y costaría $O(n^2)$ en total. Las reglas rojo-negro acotan la altura: raíz negra, hojas ausentes negras, ningún rojo con hijo rojo y la misma altura negra en todos los caminos; con `d` claves distintas la altura es $O(\log(d+1))$. La variante LLRB 2-3 lee un enlace rojo izquierdo como la unión de dos nodos binarios en un nodo lógico de dos claves, y además prohíbe enlaces rojos derechos al terminar la inserción.

**EN:** A BST orders whole subtrees (every left key smaller, every right key larger), but increasing input would turn it into a chain costing $O(n^2)$ overall. Red-black rules bound height: black root, black absent leaves, no red node with a red child, and equal black height on every path; with `d` distinct keys the height is $O(\log(d+1))$. The LLRB 2-3 variant reads a red left link as joining two binary nodes into a logical two-key node, and additionally forbids right-leaning red links once insertion completes.

**ES:** El nodo propio `(make-red-black-node key count color left right)` guarda clave, contador, color y dos hijos; el color es el símbolo `'red` o `'black` y `#f` es el hijo ausente. `llrb-insert` desciende por comparación (`<`, `>` y `=`), crea un nodo rojo con `count = 1` al llegar a `#f` y, en igualdad, reconstruye el nodo con `count + 1` sin crear otro. Al volver del descenso aplica las tres reparaciones en orden: rotación izquierda si el enlace derecho es rojo y el izquierdo no, rotación derecha si hay dos rojos izquierdos seguidos, y cambio de colores si ambos hijos son rojos. `rb-insert` ennegrece la raíz al cerrar cada inserción completa. Como los nodos son inmutables, la reparación **reconstruye el camino** y comparte los subárboles no tocados: el árbol es persistente.

**EN:** The own node `(make-red-black-node key count color left right)` stores key, count, colour, and two children; colour is the symbol `'red` or `'black`, and `#f` is the absent child. `llrb-insert` descends by comparison (`<`, `>`, `=`), creates a red node with `count = 1` on reaching `#f`, and on equality rebuilds the node with `count + 1` instead of creating another. On the way back up it applies the three repairs in order: left rotation when the right link is red and the left is not, right rotation on two consecutive left reds, and colour flip when both children are red. `rb-insert` blackens the root when each completed insertion closes. Because nodes are immutable, repair **rebuilds the path** and shares untouched subtrees: the tree is persistent.

**ES:** Rotaciones y cambio de colores preservan el orden in-order, así que las claves mantienen su secuencia aunque cambien de padre. `rb-to-sequence` recorre derecha → clave → izquierda, **antepone** con `cons` y emite la clave tantas veces como indica su contador; como lo último visitado va delante, el vector resultante queda ascendente. Emitir cuesta $\Theta(n)$ (un `cons` por aparición, más conversión a vector), **no** $O(\log n)$; construir cuesta $O(n \log(d+1))$ y deja $O(d)$ nodos vivos. Esa combinación fija la propiedad: entrada intacta y salida nueva del llamador.

**EN:** Rotations and colour flips preserve in-order, so keys keep their sequence even when parents change. `rb-to-sequence` walks right → key → left, **prepends** with `cons`, and emits the key as many times as its count says; since the last visited item goes first, the resulting vector is ascending. Emission costs $\Theta(n)$ (one `cons` per occurrence plus vector conversion), **not** $O(\log n)$; construction costs $O(n \log(d+1))$ and leaves $O(d)$ live nodes. That combination fixes ownership: input untouched, output owned by the caller.

### Ejemplo razonado / Worked example

**ES:** Salida real del intérprete sobre casos pequeños:

**EN:** Real interpreter output on small cases:

```text
quick-sort #(3 1 2) => #(1 2 3)
input intacta => #(3 1 2)
merge-sort #(0 -5 7 -2 3) => #(-5 -2 0 3 7)
heap-sort #(4 10 3 5 1 4) => #(1 3 4 4 5 10)
red-black-tree-sort #(2 2 1 3 2) => #(1 2 2 2 3)
quick-sort #f => #f
quick-sort #() => #()
heap-build #(1 2 3) => #(3 2 1)
```

**ES:** En `#(3 1 2)` el pivote es el índice central, `1`, que no se mueve; los recorridos quedan en `#(1 | 3 2)` y el subproblema `#(3 2)` se ordena después en su propia copia de trabajo: como las dos zonas ya están separadas, no hay fusión. En `#(1 2 3)` el padre `1` es menor que su único hijo `2`, y `heap-build` empieza por el último padre (índice 0), de modo que basta un `sift-down` que intercambia `1` con el hijo mayor `3`; el resultado `#(1 2 3)` con forma de heap es `#(3 2 1)`, y por eso el heap no se recorre in-order (daría `1 3 2`). En el árbol, insertar `2, 2, 1, 3, 2` deja tres nodos —`2` con `count = 3`— y la emisión repite la clave tres veces sin perder apariciones.

**EN:** In `#(3 1 2)` the pivot is the middle index, `1`, which never moves; the scans leave `#(1 | 3 2)`, and the `#(3 2)` subproblem is then sorted inside its own working copy: because both zones are already separated, there is no merge. In `#(1 2 3)` parent `1` is smaller than its only child `2`, and `heap-build` starts from the last parent (index 0), so a single `sift-down` swapping `1` with the larger child `3` suffices; the heap-shaped result is `#(3 2 1)`, which is why the heap is not traversed in-order (that would give `1 3 2`). In the tree, inserting `2, 2, 1, 3, 2` leaves three nodes — `2` with `count = 3` — and emission repeats the key three times without losing occurrences.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Vector de Scheme como secuencia plana / Scheme vector as the flat sequence | Listas enlazadas o listas de listas / Linked lists or lists of lists | El vector da acceso y escritura $O(1)$ por índice, que es lo que exigen el heap plano y la partición; con listas, `sift-down` degradaría a $O(n^2 \log n)$ / A vector gives $O(1)$ indexed access and writes, which the flat heap and partition require; with lists, `sift-down` would degrade to $O(n^2 \log n)$ |
| Copia local mutable y salida nueva en las cuatro operaciones / Local mutable copy with a new output in all four operations | Ordenar la entrada in-place en quick/heap / Sort the input in-place in quick/heap | La variante V2 del módulo declara devolver una secuencia nueva; la copia permite conservar el algoritmo in-place sobre el buffer sin exponer mutación al llamador / The module's V2 variant declares a new sequence; the copy keeps the in-place algorithm on the buffer without exposing mutation to the caller |
| Un contador `count` por clave en el nodo / One `count` per key in the node | Nodos duplicados por aparición / Duplicate nodes per occurrence | Mantiene $O(d)$ nodos, conserva multiplicidad y hace que reinsertar una clave no cambie la forma del árbol / Keeps $O(d)$ nodes, preserves multiplicity, and makes reinserting a key leave the tree shape unchanged |
| Ayudas de paso privadas, alcanzadas desde la suite con `@@` / Private step helpers reached from the suite with `@@` | Exportarlas como API de dominio o esconderlas tras un `is-valid?` / Exporting them as domain API or hiding them behind an `is-valid?` | La especificación pide comprobar invariantes en `test/`; `@@` da acceso sin ampliar la API pública y las comprobaciones viven en la suite, no en `src/` / The specification requires invariant checks in `test/`; `@@` grants access without widening the public API, and the checks live in the suite, not in `src/` |
| Suite agregada en un archivo con grupos lógicos / Aggregate suite in one file with logical groups | Varias suites o un archivo por algoritmo / Several suites or one file per algorithm | Los cuatro algoritmos comparten la tabla de casos y el mismo runner; SRFI-64 agrupa con `test-begin`/`test-end` y un solo archivo evita duplicar el aislamiento y la traza de casos / The four algorithms share the case table and runner; SRFI-64 groups with `test-begin`/`test-end`, and one file avoids duplicating isolation and case traceability |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| «La referencia de quick y heap usa un heap plano mutable … ordena **in-place** y devuelve la misma secuencia» / “Quick and heap use a flat mutable heap … sort **in-place** and return the same sequence” | Las cuatro operaciones devuelven un **vector nuevo**; quick y heap ordenan una copia local / All four operations return a **new vector**; quick and heap sort a local copy | Familia «sin mutación razonable» / variante V2: el contrato declara la nueva secuencia y la entrada nunca se muta. Se conserva el heap plano con acceso $O(1)$ y las cotas de tiempo; el coste añadido es $O(n)$ de copia, declarado arriba / “No reasonable mutation” family / V2 variant: the contract declares the new sequence and input is never mutated. The flat heap with $O(1)$ access and time bounds is retained; the added $O(n)$ copy is declared above |
| `absent` como ausencia conceptual / `absent` as conceptual absence | Booleano nativo `#f`, distinto de `#()` / Native `#f`, distinct from `#()` | En Scheme `#f` es el valor de ausencia y `#f` no puede confundirse con un vector vacío presente; no se usa `-1` ni la cadena `"absent"`, y no se introduce `Option`/`Maybe` / In Scheme `#f` is the absence value and cannot be confused with a present empty vector; `-1` and the string `"absent"` are not used, and no `Option`/`Maybe` is introduced |
| `node.left = llrb_insert(...)`, `node.color = RED`, `node.count = node.count + 1` / mutating node fields | Reconstrucción de un nodo nuevo con `make-red-black-node` en cada nivel del camino / Rebuilding a new node with `make-red-black-node` at each path level | Los registros SRFI-9 de este módulo se usan como valores inmutables; la reconstrucción conserva el orden in-order y la altura negra, y hace el árbol persistente / This module's SRFI-9 records are used as immutable values; rebuilding preserves in-order and black height and makes the tree persistent |
| Bucles con índices enteros (`while i < high`, `for i = n/2 downto 1`) / Integer-index loops | Bucles `let` con nombre y recursión / Named `let` loops and recursion | Scheme usa recursión con tail calls propias en lugar de `for`/`while`; los bucles nombrados mantienen el mismo recorrido y las mismas cotas / Scheme uses proper tail recursion instead of `for`/`while`; named loops keep the same traversal and bounds |
| Nombres `quick_sort`, `merge_sort`, `heap_sort`, `red_black_tree_sort` / snake_case names | `quick-sort`, `merge-sort`, `heap-sort`, `red-black-tree-sort` y `swap!`, `heap-build` / kebab-case names | Convención de Scheme/Lisp para identificadores, con `?` para predicados y `!` para procedimientos que mutan su argumento / Scheme/Lisp identifier convention, with `?` for predicates and `!` for procedures that mutate their argument |
| `test/run_tests.ext` como punto de entrada / `test/run_tests.ext` as entry point | Sin `run_tests`: `guile --no-auto-compile -s test/efficient_sort_tests_guile.scm` / No `run_tests`: `guile --no-auto-compile -s test/efficient_sort_tests_guile.scm` | La base homologada del lenguaje ejecuta la suite directamente con el intérprete; el runner del sprint descubre `test/*_guile.scm` y propaga los fallos / The homologated language base runs the suite directly with the interpreter; the sprint runner discovers `test/*_guile.scm` and propagates failures |
| Vía B: helpers declarados en el contrato público / Path B: helpers declared in the public contract | Vía A: helpers internos alcanzados con `@@` desde la suite / Path A: internal helpers reached with `@@` from the suite | Guile permite `(@@ (efficient_sort) nombre)`; así la suite comprueba invariantes leyendo los nodos internos sin exportar una API ajena al contrato / Guile allows `(@@ (efficient_sort) name)`; the suite therefore checks invariants by reading internal nodes without exporting API beyond the contract |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quick-sort` | Entrada ausente / Absent input | `#f` | `(quick-sort #f)` → `#f` |
| `merge-sort` | Entrada ausente / Absent input | `#f` | `(merge-sort #f)` → `#f` |
| `heap-sort` | Entrada ausente / Absent input | `#f` | `(heap-sort #f)` → `#f` |
| `red-black-tree-sort` | Entrada ausente / Absent input | `#f` | `(red-black-tree-sort #f)` → `#f` |
| `heap-build` (superficie de prueba / test surface) | Argumento que no es vector / Non-vector argument | `#f` | `(heap-build #f)` → `#f` |
| `sift-down` (superficie de prueba / test surface) | Precondición `0 <= root < n <= largo` incumplida, sin mutar el vector / Precondition `0 <= root < n <= length` violated, without mutating the vector | `#f` | `(sift-down #f 2 0)` → `#f` |

**ES:** No hay excepciones de validación ni códigos numéricos o booleanos de éxito: el éxito devuelve siempre la colección, y un vector vacío presente (`#()`) nunca se confunde con `#f`. La fila de ausencia es la de las cuatro operaciones; `heap-build` y `sift-down` son ayudas de paso declaradas en el contrato del módulo, no operaciones de dominio.

**EN:** There are no validation exceptions and no numeric or boolean success codes: success always returns the collection, and a present empty vector (`#()`) is never confused with `#f`. The absence row covers the four operations; `heap-build` and `sift-down` are step helpers declared in the module contract, not domain operations.

---

## ✅ Cobertura de pruebas / Test coverage

**ES:** Organización: **unidad/variante → casos → grupo lógico → archivo/suite → runner**. Una sola suite agregada (`test/efficient_sort_tests_guile.scm`, SRFI-64) recorre la tabla de casos para los cuatro algoritmos; los casos inválidos comparten archivo y runner. Cada caso construye su entrada con `fresh` (copia del fixture), de modo que no hay estado compartido entre aserciones.

**EN:** Organisation: **unit/variant → cases → logical group → file/suite → runner**. A single aggregate suite (`test/efficient_sort_tests_guile.scm`, SRFI-64) walks the case table for all four algorithms; invalid cases share the file and runner. Every case builds its input with `fresh` (fixture copy), so assertions share no state.

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada / Unordered sequence | Sí / Yes | `test/efficient_sort_tests_guile.scm:37` (tabla) y bucle `:81-88` | Orden, longitud y frecuencias para quick, merge, heap y rojo-negro; merge y rojo-negro además preservan la entrada y devuelven otro contenedor / Order, length, and frequencies for all four; merge and red-black also preserve input and return another container |
| Secuencia con duplicados / Sequence with duplicates | Sí / Yes | `:38`, bucle `:81-88` | `#(4 10 3 5 1 4)` → `#(1 3 4 4 5 10)`, con frecuencias / with frequencies |
| Todos iguales / All equal | Sí / Yes | `:39`, bucle `:81-88` | `#(5 5 5)` conserva las tres apariciones / keeps all three occurrences |
| Ascendente / Ascending | Sí / Yes | `:40`, bucle `:81-88` | Entrada ya ordenada, sin pérdida de elementos / Already-sorted input, no element loss |
| Secuencia ordenada inversamente / Reverse-ordered sequence | Sí / Yes | `:41`, bucle `:81-88` | Es también la entrada de propagación LLRB (`[7..1]`, `:232`) / Also the LLRB propagation input (`[7..1]`, `:232`) |
| Secuencia de tamaño impar y par / Odd and even sized sequences | Sí / Yes | `:42-43`, bucle `:81-88` | `#(3 1 2)` y `#(4 2 1 3)`; los tamaños pares e impares reaparecen en heap (`:157-159`) / `#(3 1 2)` and `#(4 2 1 3)`; odd/even sizes reappear under heap (`:157-159`) |
| Secuencia con negativos / Sequence with negatives | Sí / Yes | `:44`, bucle `:81-88` | `#(0 -5 7 -2 3)` → `#(-5 -2 0 3 7)`; el orden usual de enteros cubre los negativos / ordinary integer order covers negatives |
| Dos elementos / Two elements | Sí / Yes | `:45-47`, bucle `:81-88` | `#(2 1)`, `#(1 2)` y `#(1 1)` como tres filas / as three rows |
| Negativos repetidos / Repeated negatives | Sí / Yes | `:48`, bucle `:81-88` | `#(-1 0 -1)` → `#(-1 -1 0)` |
| Un solo elemento y vacía / Single element and empty | Sí / Yes | `:49-50`, bucle `:81-88` | Vacío y singleton también se cubren en propiedad (`:241-250`) y en heap (`:162-163`) / Empty and singleton also covered for ownership (`:241-250`) and heap (`:162-163`) |
| Entrada ausente, si es representable / Absent input, if representable | Sí / Yes | `:90-102` | `#f` → `#f` para las cuatro, **separado** de `#()`, `#(0)` y `#(-1)` / `#f` → `#f` for all four, **separate** from `#()`, `#(0)`, and `#(-1)` |
| Heap: propiedad tras construir y tras cada extracción / Heap: property after build and each extraction | Sí / Yes | `:132-163` | `heap-property?` (`:108`) sobre construcciones pares e impares; sufijo ordenado y prefijo `<=` sufijo con `sorted-suffix-ok?` (`:117`) / `heap-property?` (`:108`) on even and odd builds; sorted suffix and prefix `<=` suffix via `sorted-suffix-ok?` (`:117`) |
| Heap: nodo con solo hijo izquierdo / Heap: node with only a left child | Sí / Yes | `:172-177` | `sift-down` sobre el índice 1 de `#(9 1 8 3)`; además `:165-170` cubre una raíz que viola el heap / `sift-down` at index 1 of `#(9 1 8 3)`; `:165-170` also covers a root violating the heap |
| Árbol: invariantes tras cada inserción completa / Tree: invariants after each completed insertion | Sí / Yes | `:213-233` | `check-node` (`:185`) y `tree-valid?` (`:206`): orden ABB con límites, raíz negra, ausencia de rojo-rojo, igual altura negra, suma de contadores y ausencia de enlaces rojos derechos / subtree order with bounds, black root, no red-red, equal black height, count sum, no right red links |
| Árbol: casos de referencia LLRB / Tree: LLRB reference cases | Sí / Yes | `:228-233` | `[1, 2]`, `[3, 2, 1]`, `[3, 1, 2]`, `[1..7]`, su inversa y `[2, 2, 1, 3, 2]` / `[1, 2]`, `[3, 2, 1]`, `[3, 1, 2]`, `[1..7]`, its reverse, and `[2, 2, 1, 3, 2]` |
| Árbol: contadores y persistencia / Tree: counters and persistence | Sí / Yes | `:235-239`, `:241-247` | Reinsertar `2` deja `count = 2` sin nodo nuevo; insertar no muta el árbol previo y devuelve una raíz distinta / Reinserting `2` leaves `count = 2` without a new node; insertion does not mutate the previous tree and returns a different root |

**ES:** La suite tiene 332 aserciones; los casos de la especificación se agrupan en la tabla `sorting-cases` (`:35-50`) y en las listas de entrada de heap (`:157-163`) y de árbol (`:228-233`), no en 332 archivos ni 332 casos distintos. `frequencies` (`:52`) usa `(sort lst <)` **solo como ayuda de la prueba**; la implementación no usa `sort` ni `sort!`.

**EN:** The suite has 332 assertions; the specification cases live in the `sorting-cases` table (`:35-50`) and in the heap (`:157-163`) and tree (`:228-233`) input lists, not in 332 files or 332 distinct cases. `frequencies` (`:52`) uses `(sort lst <)` **only as a test helper**; the implementation uses neither `sort` nor `sort!`.

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| Peor caso $O(n^2)$ de Quick Sort / Quick Sort worst case | El pivote central determinista admite entradas que dejan una partición de tamaño $n-1$; es la cota de referencia de la especificación, no un defecto / The deterministic middle pivot admits inputs leaving a partition of size $n-1$; this is the specification's reference bound, not a defect | Mediana de tres o pivote aleatorio son alternativas para el lector, no garantías de peor caso / Median-of-three or random pivot are reader alternatives, not worst-case guarantees |
| Copia $O(n)$ en quick y heap / $O(n)$ copy in quick and heap | La variante V2 devuelve un vector nuevo, así que la memoria viva máxima incluye la copia además de la salida / The V2 variant returns a new vector, so peak live memory includes the copy on top of the output | La cota de la especificación cuenta la copia; la reducción a in-place queda para una variante V1 explícita / The specification's bound counts the copy; reducing it is an explicit V1 variant |
| Sin API general de árbol ni cola de prioridad completa / No general tree API or full priority queue | No hay búsqueda, borrado balanceado ni inserción en heap hacia arriba; la especificación no las exige en 08 / No search, balanced deletion, or upward heap insertion; the specification does not require them in 08 | Son ejercicios de referencia de módulos posteriores; `sift-down` es la base de esa cola / They are reference exercises for later modules; `sift-down` is that queue's building block |

---

## 📝 Notas de implementación / Implementation Notes

- **ES:** **Propiedad y copias.** `quick-sort` y `heap-sort` ordenan una copia local (`vector-copy`) y devuelven esa copia; `merge-sort` y `red-black-tree-sort` construyen la salida sin tocar la entrada. `merge-sort` copia también en el caso base, así que vacío y singleton salen como contenedor distinto. `rb-insert` reconstruye solo el camino recorrido y comparte los subárboles no tocados; compartir es seguro porque las claves y los contadores son enteros inmutables y los nodos no se mutan.
- **EN:** **Ownership and copying.** `quick-sort` and `heap-sort` sort a local copy (`vector-copy`) and return that copy; `merge-sort` and `red-black-tree-sort` build the output without touching the input. `merge-sort` also copies in the base case, so empty and singleton inputs yield a different container. `rb-insert` rebuilds only the traversed path and shares untouched subtrees; sharing is safe because keys and counts are immutable integers and nodes are never mutated.
- **ES:** **Recursión y TCO.** Scheme garantiza tail calls propias. Los bucles internos (`partition`, `merge-vectors`, `sift-down`, `collect-ascending`, el recorrido de `heap-sort`) usan `let` con nombre en posición de cola. `quick-sort-range` recurre primero en la partición menor y deja la mayor como llamada de cola, de modo que la profundidad es $O(\log n)$ y no $O(n)$. `merge-sort-range` no es de cola, sino de profundidad $\log n$.
- **EN:** **Recursion and TCO.** Scheme guarantees proper tail calls. Internal loops (`partition`, `merge-vectors`, `sift-down`, `collect-ascending`, the `heap-sort` walk) use named `let` in tail position. `quick-sort-range` recurses first into the smaller partition and leaves the larger as a tail call, so depth is $O(\log n)$ rather than $O(n)$. `merge-sort-range` is not tail-recursive but has depth $\log n$.
- **ES:** **Memoria.** Hay recolección de basura, así que no se libera nada a mano y no se necesita `rb-free`. El árbol de trabajo se descarta tras la emisión; su asignación acumulada es $O(d \log d)$ nodos, con $O(d)$ vivos a la vez. El buffer de fusión y las copias de quick/heap son $O(n)$.
- **EN:** **Memory.** Garbage collection is present, so nothing is freed by hand and no `rb-free` is needed. The working tree is dropped after emission; its cumulative allocation is $O(d \log d)$ nodes, with $O(d)$ live at once. The merge buffer and the quick/heap copies are $O(n)$.
- **ES:** **Superficie de prueba.** Los nodos `<red-black-node>` no se exportan; la suite accede a `heap-build`, `sift-down`, `rb-insert`, `rb-to-sequence` y a los accesores `red-black-node-*` mediante `(@@ (efficient_sort) nombre)`. La lógica que comprueba invariantes (`heap-property?`, `sorted-suffix-ok?`, `check-node`, `tree-valid?`) vive en `test/`, nunca en `src/`, y no existe un `is-valid?` opaco. `sift-down` valida sus límites y devuelve `#f` sin mutar ante una llamada inválida.
- **EN:** **Test surface.** `<red-black-node>` records are not exported; the suite reaches `heap-build`, `sift-down`, `rb-insert`, `rb-to-sequence`, and the `red-black-node-*` accessors through `(@@ (efficient_sort) name)`. The invariant-checking logic (`heap-property?`, `sorted-suffix-ok?`, `check-node`, `tree-valid?`) lives in `test/`, never in `src/`, and no opaque `is-valid?` exists. `sift-down` validates its bounds and returns `#f` without mutation on an invalid call.
- **ES:** **Ejecución de la suite.** La suite carga el módulo con una ruta relativa (`(load "../src/efficient_sort.scm")`), así que se ejecuta desde `test/`. SRFI-64 escribe `efficient_sort.log` en el directorio actual y no devuelve código distinto de cero por sí solo cuando falla una aserción; el runner de evidencia usa un envoltorio que comprueba el contador de fallos y termina en código distinto de cero. El `.gitignore` excluye el log.
- **EN:** **Running the suite.** The suite loads the module through a relative path (`(load "../src/efficient_sort.scm")`), so it runs from `test/`. SRFI-64 writes `efficient_sort.log` in the current directory and does not by itself exit non-zero when an assertion fails; the evidence runner wraps it, checks the failure count, and exits non-zero. `.gitignore` excludes the log.

---

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado cuando el módulo pertenece a Core. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example for Core modules.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_ (o `Omitido` con razón). / **EN:** Every specification case has its row in _Test coverage_ (or `Omitted` with a reason).
- [x] **ES:** Cada desviación del pseudocódigo, representación (incluyendo `Option`/`Maybe` por restricción para `absent`) o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation (including `Option`/`Maybe` by restriction for `absent`), or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](../../../../docs/core/algorithms/08_Efficient_Sort.md) |
| Guía por familias / Family guide | [`08_Efficient_Sort.md`](../../../../docs/implementations/08_Efficient_Sort.md) |
| Acta de evidencia / Evidence record | [`scheme.md`](../../../../docs/evidence/algorithms/efficient_sort/scheme.md) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`scheme/core/algorithms/data_structures_basics/`](../data_structures_basics/) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`scheme/core/foundations/numbers/`](../../foundations/numbers/) |
| Guía de inicialización / Initialisation guide | [`core/00_Project_Initialization_Guide.md`](../../../../docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](../../../../docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](../../../../docs/WORKFLOW.md) |
| Documentación oficial del lenguaje / Language official docs | [GNU Guile Reference Manual](https://www.gnu.org/software/guile/manual/) |

**ES:** La primera base aporta la estructura de secciones, la nota de desviación por ausencia de `run_tests` y el estilo de las tablas de fallo y cobertura; la segunda aporta el patrón de notas de implementación sobre recursión, acumulador y TCO. Ni el contrato ni los casos se tomaron de ellas.

**EN:** The first base supplies the section structure, the deviation note for the missing `run_tests`, and the style of the failure and coverage tables; the second supplies the implementation-notes pattern on recursion, accumulators, and TCO. Neither the contract nor the cases come from them.

---

## 🌐 Otras implementaciones / Other implementations

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el [repositorio principal](https://github.com/yorche3/programming_languages) para ver las demás versiones.

**EN:** This project is also implemented in other languages. Explore the [main repository](https://github.com/yorche3/programming_languages) to see the other versions.

---

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
