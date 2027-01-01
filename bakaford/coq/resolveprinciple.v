(******************************************************************************
 * Bakaford/ResolvePrincipleProof: The formal proof of the Resolve Principle. *
 * @Author: classzheng@github                                                 *
 * @Date: 2027.01.01 (latest upd)                                             *
 * @Reference: https://classzheng.github.io/                                  *
 * @Modules: { Bakaford }                                                     *
 ******************************************************************************)

Module Bakaford.

  Theorem resolveprinciple:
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

  Lemma disjcomm : forall P Q:Prop, P\/Q -> Q\/P.
  Proof.
    intros P Q hyp.
    destruct hyp.
      - right.
        exact H.
      - left.
        exact H.
  Qed.

End Bakaford.
