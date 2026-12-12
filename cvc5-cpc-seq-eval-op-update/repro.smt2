(set-logic QF_SLIA)
(assert (not (= (seq.update (seq.++ (seq.unit 1) (seq.unit 2) (seq.unit 3)) 1 (seq.unit 4))
                (seq.++ (seq.unit 1) (seq.unit 4) (seq.unit 3)))))
(check-sat)
