(******************************************************************************
 * Bakaford/BracketRulesProof: The formal proof of the bracket prover.        *
 * @Author: classzheng@github                                                 *
 * @Date: 2026.12.26 (latest upd)                                             *
 * @Reference: https://classzheng.github.io/                                  *
 * @Modules: { Bakaford }                                                     *
 ******************************************************************************)

From Coq Require Import Reals Psatz QArith List.
Import ListNotations.
Open Scope R_scope.

Module Bakaford.

  Record point : Set := pointcons{
    x : R;
    y : R;
  }.

  Definition bracketeval (a b c:point) :=
    0.5 * (a.(x)*(b.(y)-c.(y))
          +b.(x)*(c.(y)-a.(y))
          +c.(x)*(a.(y)-b.(y))).

  Notation "[ a ; b ; c ]" := (bracketeval a b c).

  Theorem expansion : forall a1 a2 a3 x y z : point,
    [a1;a2;a3] * [x;y;z] = 
      [x;a2;a3] * [y;z;a1] +
      [x;a3;a1] * [y;z;a2] +
      [x;a1;a2] * [y;z;a3].
  Proof.
    intros.
    unfold bracketeval.
    ring.  (* not cheating! *)
  Qed.

  Theorem contraction : forall a1 a2 a3 a3 a4 a5 : point,
    [a1;a2;a5]*[a3;a4;a5] +
      [a1;a3;a5]*[a4;a2;a5] =
                              [a1;a4;a5]*[a3;a2;a5].
  Proof.
    intros.
    unfold bracketeval.
    ring.
  Qed.

End Bakaford.