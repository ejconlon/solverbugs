(set-logic QF_ALL)
(set-option :sets-exp true)
(assert (not (= (set.card (set.union (set.singleton 0) (set.singleton 1))) 2)))
(check-sat)
