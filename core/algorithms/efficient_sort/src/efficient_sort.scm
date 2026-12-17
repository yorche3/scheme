;; efficient_sort — Quick, Merge, Heap y árbol rojo-negro LLRB 2-3.
;;
;; Especificación: docs/core/algorithms/08_Efficient_Sort.md
;; Guía por familias: docs/implementations/08_Efficient_Sort.md
;;
;; Contrato: las cuatro funciones reciben un vector de enteros o #f y devuelven
;; un vector NUEVO con los valores en orden ascendente, conservando todas las
;; repeticiones, o #f si la entrada es ausente. El vector vacío #() es una
;; salida presente, distinguible de #f. No hay excepciones de validación y no se
;; ordena con `sort` ni con `sort!` de la biblioteca estándar.
;;
;; Propiedad y mutación (V2 funcional, familia F6):
;;   las cuatro funciones devuelven un vector nuevo y nunca mutan la entrada.
;;   `quick-sort` y `heap-sort` trabajan sobre una copia local mutable (buffer
;;   con acceso y escritura O(1), que la especificación admite en V2) y
;;   devuelven esa copia; `merge-sort` y `red-black-tree-sort` construyen la
;;   salida nueva sin tocar la entrada.
;;
;; Superficie de prueba (Vía A): `heap-build` y `sift-down` mutan el vector de
;; la suite y lo devuelven (entrada inválida -> #f); `rb-insert` es persistente
;; (devuelve un árbol nuevo con la raíz negra) y `rb-to-sequence` emite
;; in-order. Los nodos <red-black-node> no se exportan: la suite usa sus
;; accesores desde el módulo.

(define-module (efficient_sort)
  #:use-module (srfi srfi-9)
  #:export (quick-sort
            merge-sort
            heap-sort
            red-black-tree-sort))

(define-record-type <red-black-node>
  (make-red-black-node key count color left right)
  red-black-node?
  (key red-black-node-key)
  (count red-black-node-count)
  (color red-black-node-color)
  (left red-black-node-left)
  (right red-black-node-right))

;; Intercambio O(1) sobre el vector mutable local.
(define (swap! v i j)
  (let ((temp (vector-ref v i)))
    (vector-set! v i (vector-ref v j))
    (vector-set! v j temp)))

;; --- Quick Sort ------------------------------------------------------------

(define (quick-sort arr)
  (if (not (vector? arr))
      #f
      (let ((work (vector-copy arr)))
        (if (> (vector-length work) 1)
            (quick-sort-range work 0 (- (vector-length work) 1)))
        work)))

;; Hoare con pivote en el índice central. Recurre en la partición MENOR (no es
;; llamada de cola) e itera la mayor (llamada de cola): con las llamadas de cola
;; propias de Scheme la pila queda en O(log n).
(define (quick-sort-range arr low high)
  (if (< low high)
      (let ((p (partition arr low high)))
        (if (< (- p low) (- high p 1))
            (begin
              (quick-sort-range arr low p)
              (quick-sort-range arr (+ p 1) high))
            (begin
              (quick-sort-range arr (+ p 1) high)
              (quick-sort-range arr low p))))))

;; Devuelve una frontera `p` con low <= p < high (no la posición final del
;; pivote). El pivote está en el índice central y no cambia durante la partición.
(define (partition arr low high)
  (let ((pivot (vector-ref arr (quotient (+ low high) 2))))
    (let loop ((i low) (j high))
      (let ((i (let up ((i i))
                 (if (and (< i high) (< (vector-ref arr i) pivot))
                     (up (+ i 1))
                     i)))
            (j (let down ((j j))
                 (if (and (> j low) (> (vector-ref arr j) pivot))
                     (down (- j 1))
                     j))))
        (if (>= i j)
            j
            (begin
              (swap! arr i j)
              (loop (+ i 1) (- j 1))))))))

;; --- Merge Sort ------------------------------------------------------------

(define (merge-sort arr)
  (if (not (vector? arr))
      #f
      (merge-sort-range arr 0 (vector-length arr))))

;; Top-down: divide a la mitad y fusiona. El caso base copia (también el vacío y
;; el de un elemento), así que el resultado siempre es un vector nuevo.
(define (merge-sort-range arr lo hi)
  (let ((n (- hi lo)))
    (if (<= n 1)
        (vector-copy arr lo hi)
        (let* ((mid (+ lo (quotient n 2)))
               (left (merge-sort-range arr lo mid))
               (right (merge-sort-range arr mid hi)))
          (merge-vectors left right)))))

;; Fusión manual estable: en caso de empate gana la izquierda.
(define (merge-vectors left right)
  (let* ((ll (vector-length left))
         (rl (vector-length right))
         (out (make-vector (+ ll rl) 0)))
    (let loop ((i 0) (j 0) (k 0))
      (cond ((and (< i ll) (< j rl))
             (if (<= (vector-ref left i) (vector-ref right j))
                 (begin
                   (vector-set! out k (vector-ref left i))
                   (loop (+ i 1) j (+ k 1)))
                 (begin
                   (vector-set! out k (vector-ref right j))
                   (loop i (+ j 1) (+ k 1)))))
            ((< i ll)
             (vector-set! out k (vector-ref left i))
             (loop (+ i 1) j (+ k 1)))
            ((< j rl)
             (vector-set! out k (vector-ref right j))
             (loop i (+ j 1) (+ k 1)))
            (else out)))))

;; --- Heap Sort -------------------------------------------------------------

(define (heap-sort arr)
  (if (not (vector? arr))
      #f
      (let ((work (vector-copy arr)))
        (if (> (vector-length work) 1)
            (begin
              (heap-build work)
              (let loop ((last (- (vector-length work) 1)))
                (if (> last 0)
                    (begin
                      (swap! work 0 last)
                      (sift-down work last 0)
                      (loop (- last 1)))))))
        work)))

;; Construcción bottom-up del max-heap sobre el vector recibido: O(n).
(define (heap-build arr)
  (if (not (vector? arr))
      #f
      (let ((n (vector-length arr)))
        (let loop ((i (quotient n 2)))
          (if (> i 0)
              (begin
                (sift-down arr n (- i 1))
                (loop (- i 1)))))
        arr)))

;; Restaura el max-heap sobre el prefijo [0, n) descendiendo desde `root`.
;; Precondición: 0 <= root < n <= (vector-length arr); si no se cumple devuelve
;; #f sin mutar el vector. Iterativo (sin pila) y O(log n).
(define (sift-down arr n root)
  (if (and (vector? arr)
           (integer? n)
           (integer? root)
           (>= n 0)
           (<= n (vector-length arr))
           (>= root 0)
           (< root n))
      (let ((half (quotient n 2)))
        (let loop ((root root))
          (if (< root half)
              (let* ((left (+ (* 2 root) 1))
                     (right (+ left 1))
                     (largest (if (> (vector-ref arr left) (vector-ref arr root))
                                  left
                                  root))
                     (largest (if (and (< right n)
                                       (> (vector-ref arr right)
                                          (vector-ref arr largest)))
                                  right
                                  largest)))
                (if (= largest root)
                    arr
                    (begin
                      (swap! arr root largest)
                      (loop largest))))
              arr)))
      #f))

;; --- Árbol rojo-negro LLRB (2-3) -------------------------------------------

(define (red-black-tree-sort arr)
  (if (not (vector? arr))
      #f
      (let ((n (vector-length arr)))
        (let loop ((i 0) (tree #f))
          (if (>= i n)
              (rb-to-sequence tree)
              (loop (+ i 1) (rb-insert tree (vector-ref arr i))))))))

;; Inserción completa: el árbol es persistente (los nodos no se mutan), así que
;; se construye una raíz nueva y se pinta de negro.
(define (rb-insert tree value)
  (blacken (llrb-insert tree value)))

(define (red-node? node)
  (and node (eq? (red-black-node-color node) 'red)))

(define (opposite-color color)
  (if (eq? color 'red) 'black 'red))

(define (recolor node)
  (if (not node)
      #f
      (make-red-black-node (red-black-node-key node)
                           (red-black-node-count node)
                           (opposite-color (red-black-node-color node))
                           (red-black-node-left node)
                           (red-black-node-right node))))

(define (blacken node)
  (if (not node)
      #f
      (make-red-black-node (red-black-node-key node)
                           (red-black-node-count node)
                           'black
                           (red-black-node-left node)
                           (red-black-node-right node))))

;; Inserción LLRB 2-3 de referencia, sin enlaces al padre. Devuelve la raíz del
;; subárbol, que puede ser roja: ennegrecerla es tarea de `rb-insert`.
(define (llrb-insert node value)
  (if (not node)
      (make-red-black-node value 1 'red #f #f)
      (let* ((key (red-black-node-key node))
             (count (red-black-node-count node))
             (color (red-black-node-color node))
             (left (red-black-node-left node))
             (right (red-black-node-right node))
             (inserted (cond ((< value key)
                              (make-red-black-node key count color
                                                   (llrb-insert left value) right))
                             ((> value key)
                              (make-red-black-node key count color
                                                   left (llrb-insert right value)))
                             (else
                              (make-red-black-node key (+ count 1) color left right))))
             (after-left (if (and (red-node? (red-black-node-right inserted))
                                  (not (red-node? (red-black-node-left inserted))))
                             (rotate-left inserted)
                             inserted))
             (after-right (if (and (red-node? (red-black-node-left after-left))
                                   (red-node? (red-black-node-left
                                               (red-black-node-left after-left))))
                              (rotate-right after-left)
                              after-left)))
        (if (and (red-node? (red-black-node-left after-right))
                 (red-node? (red-black-node-right after-right)))
            (flip-colors after-right)
            after-right))))

(define (rotate-left node)
  (let ((child (red-black-node-right node)))
    (make-red-black-node (red-black-node-key child)
                         (red-black-node-count child)
                         (red-black-node-color node)
                         (make-red-black-node (red-black-node-key node)
                                              (red-black-node-count node)
                                              'red
                                              (red-black-node-left node)
                                              (red-black-node-left child))
                         (red-black-node-right child))))

(define (rotate-right node)
  (let ((child (red-black-node-left node)))
    (make-red-black-node (red-black-node-key child)
                         (red-black-node-count child)
                         (red-black-node-color node)
                         (red-black-node-left child)
                         (make-red-black-node (red-black-node-key node)
                                              (red-black-node-count node)
                                              'red
                                              (red-black-node-right child)
                                              (red-black-node-right node)))))

(define (flip-colors node)
  (make-red-black-node (red-black-node-key node)
                       (red-black-node-count node)
                       (opposite-color (red-black-node-color node))
                       (recolor (red-black-node-left node))
                       (recolor (red-black-node-right node))))

;; Emisión in-order en O(n): recorre derecha -> clave -> izquierda y antepone,
;; así que el resultado queda ascendente (lo último visitado va delante).
(define (rb-to-sequence tree)
  (list->vector (collect-ascending tree '())))

(define (collect-ascending node acc)
  (if (not node)
      acc
      (let* ((acc (collect-ascending (red-black-node-right node) acc))
             (acc (let loop ((remaining (red-black-node-count node)) (acc acc))
                    (if (<= remaining 0)
                        acc
                        (loop (- remaining 1) (cons (red-black-node-key node) acc)))))
             (acc (collect-ascending (red-black-node-left node) acc)))
        acc)))
