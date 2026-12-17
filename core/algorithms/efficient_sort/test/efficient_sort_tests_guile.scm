;; Casos de prueba de la especificación 08_Efficient_Sort.md — GNU Guile + SRFI-64.
;;
;; Contrato (src/efficient_sort.scm): vector de enteros o #f -> vector nuevo o #f.
;; Un vector vacío presente (#()) es distinto de la ausencia (#f), que es
;; representable y se prueba aparte de #(), #(0) y #(-1).
;; Adaptación: el contrato declara siempre un vector nuevo, así que de quick/heap no
;; se aserta identidad; de merge/rojo-negro sí se aserta que la entrada no cambia y
;; que el resultado es otro contenedor (también en vacío/singleton).
;; Aislamiento: cada caso construye su entrada con `fresh` (copia del fixture).
;; Los nodos rojo-negro no se exportan: la suite usa los accesores privados del
;; módulo mediante `@@` (superficie de prueba autorizada por la especificación).

(use-modules (srfi srfi-64))
(load "../src/efficient_sort.scm")
(use-modules (efficient_sort))

(define heap-build (@@ (efficient_sort) heap-build))
(define sift-down (@@ (efficient_sort) sift-down))
(define rb-insert (@@ (efficient_sort) rb-insert))
(define rb-to-sequence (@@ (efficient_sort) rb-to-sequence))
(define node-key (@@ (efficient_sort) red-black-node-key))
(define node-count (@@ (efficient_sort) red-black-node-count))
(define node-color (@@ (efficient_sort) red-black-node-color))
(define node-left (@@ (efficient_sort) red-black-node-left))
(define node-right (@@ (efficient_sort) red-black-node-right))

(test-begin "efficient_sort")

;; ---------------------------------------------------------------------------
;; Ordenamiento y propiedad: cada caso de la tabla para los cuatro algoritmos
;; ---------------------------------------------------------------------------

(define (fresh lst) (list->vector lst))

(define sorting-cases
  ;; (nombre entrada esperada); los casos de varias entradas son varias filas.
  '(("Unordered sequence" (12 11 13 5 6 7) (5 6 7 11 12 13))
    ("Sequence with duplicates" (4 10 3 5 1 4) (1 3 4 4 5 10))
    ("All equal" (5 5 5) (5 5 5))
    ("Ascending" (1 2 3 4 5) (1 2 3 4 5))
    ("Reverse-ordered sequence" (9 8 7 6 5 4) (4 5 6 7 8 9))
    ("Odd sized sequence" (3 1 2) (1 2 3))
    ("Even sized sequence" (4 2 1 3) (1 2 3 4))
    ("Sequence with negatives" (0 -5 7 -2 3) (-5 -2 0 3 7))
    ("Two elements unordered" (2 1) (1 2))
    ("Two elements ordered" (1 2) (1 2))
    ("Two elements equal" (1 1) (1 1))
    ("Repeated negatives" (-1 0 -1) (-1 -1 0))
    ("Single element" (1) (1))
    ("Empty" () ())))

(define (frequencies lst)
  (let loop ((rest (sort lst <)) (acc '()))
    (cond ((null? rest) (reverse acc))
          ((and (pair? acc) (= (caar acc) (car rest)))
           (loop (cdr rest) (cons (cons (caar acc) (+ 1 (cdar acc))) (cdr acc))))
          (else (loop (cdr rest) (cons (cons (car rest) 1) acc))))))

(define (run-sorting-case label sort-fn name input expected preserves-input?)
  (let* ((arr (fresh input))
         (result (sort-fn arr))
         (out (and (vector? result) (vector->list result))))
    (test-equal (string-append label " should sort: " name) expected out)
    (test-equal (string-append label " should keep the length: " name)
                (length input) (and out (length out)))
    (test-equal (string-append label " should keep the frequencies: " name)
                (frequencies input) (and out (frequencies out)))
    (when preserves-input?
      (test-equal (string-append label " should leave the input unchanged: " name)
                  input (vector->list arr))
      (test-assert (string-append label " should return a different container: " name)
                   (not (eq? arr result))))))

(define sorters
  ;; (etiqueta función preserva-entrada?)
  (list (list "quick-sort" quick-sort #f)
        (list "merge-sort" merge-sort #t)
        (list "heap-sort" heap-sort #f)
        (list "red-black-tree-sort" red-black-tree-sort #t)))

(for-each
 (lambda (sorter)
   (for-each
    (lambda (c)
      (run-sorting-case (car sorter) (cadr sorter) (car c) (cadr c) (caddr c)
                        (caddr sorter)))
    sorting-cases))
 sorters)

;; Ausencia separada de #(), #(0) y #(-1)
(for-each
 (lambda (sorter)
   (let ((label (car sorter)) (sort-fn (cadr sorter)))
     (test-equal (string-append label " should return absent for absent input")
                 #f (sort-fn #f))
     (test-equal (string-append label " should keep a present empty vector distinct from absent")
                 '() (let ((r (sort-fn (fresh '())))) (and (vector? r) (vector->list r))))
     (test-equal (string-append label " should sort [0] without confusing it with absent")
                 '(0) (let ((r (sort-fn (fresh '(0))))) (and (vector? r) (vector->list r))))
     (test-equal (string-append label " should sort [-1] without confusing it with absent")
                 '(-1) (let ((r (sort-fn (fresh '(-1))))) (and (vector? r) (vector->list r))))))
 sorters)

;; ---------------------------------------------------------------------------
;; Heap: heap-build y sift-down (helpers de paso)
;; ---------------------------------------------------------------------------

(define (heap-property? v n)
  (let loop ((i 0))
    (cond ((>= i n) #t)
          (else
           (let ((l (+ (* 2 i) 1)) (r (+ (* 2 i) 2)))
             (and (or (>= l n) (>= (vector-ref v i) (vector-ref v l)))
                  (or (>= r n) (>= (vector-ref v i) (vector-ref v r)))
                  (loop (+ i 1))))))))

(define (sorted-suffix-ok? v n)
  (let ((len (vector-length v)))
    (and (let loop ((i n))
           (or (>= (+ i 1) len)
               (and (<= (vector-ref v i) (vector-ref v (+ i 1))) (loop (+ i 1)))))
         (or (= n 0) (= n len)
             (<= (let max-loop ((i 0) (m (vector-ref v 0)))
                   (if (>= i n) m (max-loop (+ i 1) (max m (vector-ref v i)))))
                 (vector-ref v n))))))

(define (swap! v i j)
  (let ((t (vector-ref v i)))
    (vector-set! v i (vector-ref v j))
    (vector-set! v j t)))

(for-each
 (lambda (input)
   (let* ((name (object->string input))
          (arr (fresh input))
          (built (heap-build arr)))
     (test-assert (string-append "heap-build should satisfy parent >= children: " name)
                  (and (vector? built) (heap-property? built (vector-length built))))
     (test-equal (string-append "heap-build should keep the frequencies: " name)
                 (frequencies input)
                 (and (vector? built) (frequencies (vector->list built))))
     ;; extracciones sucesivas: tras cada una, heap en el prefijo y sufijo ordenado
     (when (vector? built)
       (let loop ((n (vector-length built)))
         (when (> n 1)
           (swap! built 0 (- n 1))
           (sift-down built (- n 1) 0)
           (test-assert (string-append "heap should satisfy parent >= children after extraction "
                                       (number->string (- (vector-length built) n -1))
                                       ": " name)
                        (heap-property? built (- n 1)))
           (test-assert (string-append "heap should keep a sorted suffix with prefix <= suffix after extraction "
                                       (number->string (- (vector-length built) n -1))
                                       ": " name)
                        (sorted-suffix-ok? built (- n 1)))
           (loop (- n 1)))))))
 '((12 11 13 5 6 7)        ; par
   (3 1 2 9 4)             ; impar
   (4 2 1 3)               ; par: nodo con solo hijo izquierdo en n=2..
   (5 5 5)
   (0 -5 7 -2 3 -2)
   (1)
   ()))

(let* ((arr (vector 1 9 8 3 4 7 6))
       (r (sift-down arr 7 0)))
  (test-assert "sift-down should restore the heap when only the root violates it"
               (and (vector? r) (heap-property? r 7)))
  (test-equal "sift-down should keep the frequencies"
              (frequencies '(1 9 8 3 4 7 6)) (frequencies (vector->list arr))))

;; La raíz 9 ya cumple el heap: el único nodo que lo viola es el 1, que tiene
;; solo hijo izquierdo (índice 3 de 4), que es lo que el sift-down debe reparar.
(let* ((arr (vector 9 1 8 3))
       (r (sift-down arr 4 1)))
  (test-assert "sift-down should handle a node with only a left child"
               (and (vector? r) (heap-property? r 4))))

;; ---------------------------------------------------------------------------
;; Árbol rojo-negro (LLRB): invariantes tras cada inserción completa
;; ---------------------------------------------------------------------------

;; Devuelve la altura negra o #f si falla alguna invariante local; acumula en `state`
;; la suma de contadores en el primer elemento de la pareja y comprueba orden por límites.
(define (check-node node lo hi llrb?)
  ;; -> (altura-negra . suma-contadores) o #f
  (if (not node)
      (cons 1 0)
      (let ((k (node-key node)) (c (node-count node))
            (color (node-color node)) (l (node-left node)) (r (node-right node)))
        (and (integer? c) (> c 0)
             (memq color '(red black))
             (or (not lo) (> k lo))
             (or (not hi) (< k hi))
             (not (and (eq? color 'red)
                       (or (and l (eq? (node-color l) 'red))
                           (and r (eq? (node-color r) 'red)))))
             (not (and llrb? r (eq? (node-color r) 'red)))
             (let ((lres (check-node l lo k llrb?))
                   (rres (check-node r k hi llrb?)))
               (and lres rres
                    (= (car lres) (car rres))
                    (cons (+ (car lres) (if (eq? color 'black) 1 0))
                          (+ c (cdr lres) (cdr rres)))))))))

(define (tree-valid? tree inserted)
  (or (and (not tree) (= inserted 0))
      (and tree
           (eq? (node-color tree) 'black)
           (let ((res (check-node tree #f #f #t)))
             (and res (= (cdr res) inserted))))))

(for-each
 (lambda (case)
   (let ((name (car case)) (input (cadr case)))
     (let loop ((rest input) (tree #f) (n 0))
       (if (null? rest)
           (test-equal (string-append "rb-to-sequence should return the sorted values: " name)
                       (sort input <)
                       (let ((s (rb-to-sequence tree)))
                         (and (vector? s) (vector->list s))))
           (let ((next (rb-insert tree (car rest))))
             (test-assert (string-append "rb-insert should keep the red-black invariants after inserting "
                                         (number->string (car rest)) " (step "
                                         (number->string (+ n 1)) "): " name)
                          (and next (tree-valid? next (+ n 1))))
             (loop (cdr rest) next (+ n 1)))))))
 '(("[1, 2] left rotation" (1 2))
   ("[3, 2, 1] right rotation and colors" (3 2 1))
   ("[3, 1, 2] combined rotations" (3 1 2))
   ("[1..7] propagation" (1 2 3 4 5 6 7))
   ("[7..1] reverse propagation" (7 6 5 4 3 2 1))
   ("[2, 2, 1, 3, 2] counters" (2 2 1 3 2))))

(let* ((t1 (rb-insert #f 2))
       (t2 (and t1 (rb-insert t1 2))))
  (test-equal "rb-insert should count a repeated key instead of adding a node"
              '(2 #f #f)
              (and t2 (list (node-count t2) (node-left t2) (node-right t2)))))

(let* ((t1 (rb-insert #f 1))
       (before (and t1 (node-key t1)))
       (t2 (and t1 (rb-insert t1 2))))
  (test-equal "rb-insert should not mutate the previous tree"
              (list 1 #f #f)
              (and t1 (list before (node-left t1) (node-right t1))))
  (test-assert "rb-insert should return a new tree" (and t2 (not (eq? t1 t2)))))

(test-equal "rb-to-sequence should return an empty vector for the empty tree"
            '() (let ((s (rb-to-sequence #f))) (and (vector? s) (vector->list s))))

(test-end "efficient_sort")
