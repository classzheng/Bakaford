(******************************************************************************
 * Bakaford/Robinson's1stProof: The formal proof of the Resolve Principle.    *
 * @Author: classzheng@github                                                 *
 * @Date: 2026.12.26 (latest upd)                                             *
 * @Reference: https://classzheng.github.io/                                  *
 * @Modules: { Bakaford }                                                     *
 ******************************************************************************)

Module Bakaford.

  Theorem robinson's1st:
    forall (P Q R:Prop),
      (P \/ Q) /\ (~P \/ R) ->
        (Q \/ R).
  Proof.
    intros P Q R.
    intros hyp.
    destruct hyp as [ h0 h1 ].
    destruct h0.
      - destruct h1.
        tauto.
        right.
        exact H0.
      - destruct h1.
        tauto.
        right.
        exact H0.
  Qed.

End Bakaford.