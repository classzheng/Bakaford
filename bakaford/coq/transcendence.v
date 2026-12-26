(******************************************************************************
 * Bakaford/TranscendenceProof: The formal proof of the transcendence.        *
 * @Author: classzheng@github                                                 *
 * @Date: 2026.12.26 (latest upd)                                             *
 * @Reference: https://classzheng.github.io/                                  *
 * @Modules: { Bakaford }                                                     *
 ******************************************************************************)

From Coq Require Import Reals Psatz QArith List.
Import ListNotations.
Open Scope R_scope.

Module Bakaford.

  (* Coefficients are listed from highest degree to constant term.
     EvalPoly [a_n; ...; a_0] x is sum_i a_i * x^i. Q2R embeds rational
     coefficients into the real numbers. *)
  Fixpoint EvalPoly (coeffs : list Q) (x : R) : R :=
    match coeffs with
    | [] => 0
    | a :: rest => Q2R a * x ^ (length rest) + EvalPoly rest x
    end.

  Definition HasNonzeroCoeff (coeffs : list Q) : Prop :=
    exists a, In a coeffs /\ a <> 0%Q.

  (* Finite-decimal coefficients are rational, so working over Q covers them. *)
  Definition Transcendental (x : R) : Prop :=
    forall coeffs, HasNonzeroCoeff coeffs -> EvalPoly coeffs x <> 0.

  (* The analytic Lindemann-Weierstrass result is assumed here. *)
  Parameter AlgebraicReal : R -> Prop.
  Axiom Algebraic1 : AlgebraicReal 1.
  Axiom LWLemma :
    forall x, AlgebraicReal x -> x <> 0 -> Transcendental (exp x).

  Theorem Exp1Trans : Transcendental (exp 1).
  Proof.
    apply LWLemma.
    - exact Algebraic1.
    - lra.
  Qed.

  (* The complex Euler identity bridge is recorded as an explicit assumption. *)
  Axiom PiTranscendental : Transcendental PI.

  Theorem RatPowersNonzero
      (x : R) (hx : Transcendental x) (coeffs : list Q)
      (hcoeffs : HasNonzeroCoeff coeffs) :
      EvalPoly coeffs x <> 0.
  Proof.
    exact (hx coeffs hcoeffs).
  Qed.

  Corollary PiPowersRatIndep :
      forall coeffs, HasNonzeroCoeff coeffs -> EvalPoly coeffs PI <> 0.
  Proof.
    intros coeffs hcoeffs.
    exact (RatPowersNonzero PI PiTranscendental coeffs hcoeffs).
  Qed.

  Corollary Exp1PowersRatIndep :
      forall coeffs, HasNonzeroCoeff coeffs ->
        EvalPoly coeffs (exp 1) <> 0.
  Proof.
    intros coeffs hcoeffs.
    exact (RatPowersNonzero (exp 1) Exp1Trans coeffs hcoeffs).
  Qed.

  (* A prime-exponent collision needs distinct exponents and a multiplier
     of at least 2. *)
  Record PrimeNat (prime : nat) : Prop := {
    PrimeGt1 : (1 < prime)%nat;
    PrimeDivisors : forall div, Nat.divide div prime ->
      div = 1%nat \/ div = prime
  }.

  Lemma DistinctPrimesNoMult
      (p q mult : nat) (hp : PrimeNat p) (hq : PrimeNat q)
      (hmult : (1 < mult)%nat) (hpq : p <> q) :
      q <> (mult * p)%nat.
  Proof.
    intros hEq.
    assert (hDiv : Nat.divide mult q).
    { exists p. nia. }
    destruct (PrimeDivisors q hq mult hDiv) as [hMult1 | hMultQ].
    - lia.
    - subst mult.
      pose proof (PrimeGt1 q hq) as hqGt.
      pose proof (PrimeGt1 p hp) as hpGt.
      nia.
  Qed.

  (* Straightedge-and-compass constructions are formalized by predicates.
     The algebraicity of finite constructions is assumed, not proved here. *)
  Definition EuclideanPoint : Type := (R * R)%type.

  Parameter ConstructiblePoint : EuclideanPoint -> Prop.
  Parameter ConstructibleSegment : EuclideanPoint -> EuclideanPoint -> Prop.

  Definition PointDist (p q : EuclideanPoint) : R :=
    sqrt ((fst p - fst q) ^ 2 +
          (snd p - snd q) ^ 2).

  (* A transcendental real number is not algebraic. *)
  Axiom TransNotAlg :
    forall x : R, Transcendental x -> ~ AlgebraicReal x.

  (* Constructed points have algebraic coordinates. *)
  Axiom CPointCoordsAlg :
    forall p : EuclideanPoint,
      ConstructiblePoint p ->
      AlgebraicReal (fst p) /\ AlgebraicReal (snd p).

  (* Constructed segments have algebraic length. *)
  Axiom CSegmentLengthAlg :
    forall p q : EuclideanPoint,
      ConstructibleSegment p q ->
      AlgebraicReal (PointDist p q).

  Theorem TransPointNotConstructible :
    forall p : EuclideanPoint,
      (Transcendental (fst p) \/ Transcendental (snd p)) ->
      ~ ConstructiblePoint p.
  Proof.
    intros p hTrans hConstructible.
    pose proof (CPointCoordsAlg p hConstructible) as hCoords.
    destruct hTrans as [hx | hy].
    - destruct hCoords as [hxAlg _].
      exact (TransNotAlg (fst p) hx hxAlg).
    - destruct hCoords as [_ hyAlg].
      exact (TransNotAlg (snd p) hy hyAlg).
  Qed.

  Theorem TransSegNotConstructible :
    forall p q : EuclideanPoint,
      Transcendental (PointDist p q) ->
      ~ ConstructibleSegment p q.
  Proof.
    intros p q hTrans hConstructible.
    pose proof (CSegmentLengthAlg p q hConstructible) as hLengthAlg.
    exact (TransNotAlg (PointDist p q) hTrans hLengthAlg).
  Qed.

  (* A constructed segment has constructible endpoints. *)
  Axiom ConstructibleSegmentEndpoints :
    forall p q : EuclideanPoint,
      ConstructibleSegment p q ->
      ConstructiblePoint p /\ ConstructiblePoint q.

  (* Two constructible points determine a constructible segment. *)
  Axiom ConstructiblePointsSegment :
    forall p q : EuclideanPoint,
      ConstructiblePoint p ->
      ConstructiblePoint q ->
      ConstructibleSegment p q.

  Definition GeoCond (p q : EuclideanPoint) : Prop :=
    (ConstructiblePoint p /\ ConstructiblePoint q)
      \/ ConstructibleSegment p q.  (* Unconstructible conditions are excluded. *)

  Theorem MainProof :
    (forall p : EuclideanPoint,
      (Transcendental (fst p) \/ Transcendental (snd p)) ->
      ~ GeoCond p p) /\
    (forall p q : EuclideanPoint,
      Transcendental (PointDist p q) ->
      ~ GeoCond p q).
  Proof.
    split.
    - intros p hTrans hGeo.
      destruct hGeo as [[hp _] | hSeg].
      + exact (TransPointNotConstructible p hTrans hp).
      + destruct (ConstructibleSegmentEndpoints p p hSeg) as [hp _].
        exact (TransPointNotConstructible p hTrans hp).
    - intros p q hTrans hGeo.
      destruct hGeo as [[hp hq] | hSeg].
      + exact (TransSegNotConstructible p q hTrans
                 (ConstructiblePointsSegment p q hp hq)).
      + exact (TransSegNotConstructible p q hTrans hSeg).
  Qed.

End Bakaford.