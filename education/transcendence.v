(******************************************************************************
 * Bakaford/TranscendenceProof: The formal proof of the transcendence.        *
 * @Author: classzheng@github                                                 *
 * @Date: 2026.12.12 (latest upd)                                             *
 * @Reference: https://classzheng.github.io/                                  *
 * @Modules: { MainProof }                                                    *
 ******************************************************************************)

From Coq Require Import Reals Psatz QArith List.
Import ListNotations.
Open Scope R_scope.

(* Coefficients are listed from highest degree to constant term. Thus
   EvalPoly [a_n; ...; a_0] x is sum_i a_i * x^i. Q2R embeds rational
   coefficients into the real numbers. *)
Fixpoint EvalPoly (coeffs : list Q) (x : R) : R :=
  match coeffs with
  | [] => 0
  | a :: rest => Q2R a * x ^ (length rest) + EvalPoly rest x
  end.

Definition NonzeroCoeffs (coeffs : list Q) : Prop :=
  exists a, In a coeffs /\ a <> 0%Q.

(* The usual finite-decimal coefficients are a subset of Q, so working over
   all of Q proves the corresponding non-vanishing claim for finite decimals. *)
Definition Transcendental (x : R) : Prop :=
  forall coeffs, NonzeroCoeffs coeffs -> EvalPoly coeffs x <> 0.

(* Lindemann-Weierstrass consequence: if a nonzero real algebraic number is
   exponentiated, the result is transcendental. AlgebraicReal is left abstract
   because its full definition and analytic theorem are not proved here. *)
Parameter AlgebraicReal : R -> Prop.
Axiom Algebraic1 : AlgebraicReal 1.
Axiom LWLemma :
  forall x, AlgebraicReal x -> x <> 0 -> Transcendental (exp x).

Theorem Exp1Transcendental : Transcendental (exp 1).
Proof.
  apply LWLemma.
  - exact Algebraic1.
  - lra.
Qed.

(* The proof that pi is transcendental uses Lindemann-Weierstrass together
   with the complex Euler identity. The complex-analytic bridge is recorded as
   this explicit assumption rather than hidden in a purported proof. *)
Axiom PiTranscendental : Transcendental PI.

Theorem RationalLinearCombinationOfPowersNonzero
    (x : R) (hx : Transcendental x) (coeffs : list Q)
    (hcoeffs : NonzeroCoeffs coeffs) :
    EvalPoly coeffs x <> 0.
Proof.
  exact (hx coeffs hcoeffs).
Qed.

Corollary PiPowersRationallyIndependent :
    forall coeffs, NonzeroCoeffs coeffs -> EvalPoly coeffs PI <> 0.
Proof.
  intros coeffs hcoeffs.
  exact (RationalLinearCombinationOfPowersNonzero
           PI PiTranscendental coeffs hcoeffs).
Qed.

Corollary Exp1PowersRationallyIndependent :
    forall coeffs, NonzeroCoeffs coeffs -> EvalPoly coeffs (exp 1) <> 0.
Proof.
  intros coeffs hcoeffs.
  exact (RationalLinearCombinationOfPowersNonzero
           (exp 1) Exp1Transcendental coeffs hcoeffs).
Qed.

(* A prime-exponent collision needs the exponents to be distinct and the
   multiplier to be at least 2. Without these conditions the source claim is
   false, for example q = 1 * p when q = p. *)
Record PrimeNat (prime : nat) : Prop := {
  PrimeGt1 : (1 < prime)%nat;
  PrimeDivisors : forall div, Nat.divide div prime ->
    div = 1%nat \/ div = prime
}.

Lemma DistinctPrimesNoNontrivialMultiple
    (primeP primeQ multiplier : nat)
    (hp : PrimeNat primeP) (hq : PrimeNat primeQ)
    (hmultiplier : (1 < multiplier)%nat)
    (hpq : primeP <> primeQ) :
    primeQ <> (multiplier * primeP)%nat.
Proof.
  intros hEq.
  assert (hADiv : Nat.divide multiplier primeQ).
  { exists primeP. nia. }
  destruct (PrimeDivisors primeQ hq multiplier hADiv)
    as [hMultiplier1 | hMultiplierQ].
  - lia.
  - subst multiplier.
    pose proof (PrimeGt1 primeQ hq) as hqGt.
    pose proof (PrimeGt1 primeP hp) as hpGt.
    nia.
Qed.

(* Formalize straightedge-and-compass constructions with predicates.
   This proof assumes, rather than derives, the algebraic closure property
   of finite straightedge-and-compass constructions. *)

Definition EuclideanPoint : Type := (R * R)%type.

Parameter ConstructiblePoint : EuclideanPoint -> Prop.
Parameter ConstructibleSegment : EuclideanPoint -> EuclideanPoint -> Prop.

Definition PointDist (p q : EuclideanPoint) : R :=
  sqrt ((fst p - fst q) ^ 2 +
        (snd p - snd q) ^ 2).

(* A transcendental real number is not algebraic. *)
Axiom TranscendentalNotAlgebraic :
  forall x : R,
    Transcendental x -> ~ AlgebraicReal x.

(* From algebraic known quantities, a finite straightedge-and-compass
   construction produces points with algebraic coordinates. *)
Axiom ConstructiblePointCoordsAlgebraic :
  forall p : EuclideanPoint,
    ConstructiblePoint p ->
    AlgebraicReal (fst p) /\ AlgebraicReal (snd p).

(* A segment constructed by this process has algebraic length. *)
Axiom ConstructibleSegmentAlgebraic :
  forall p q : EuclideanPoint,
    ConstructibleSegment p q ->
    AlgebraicReal (PointDist p q).

Theorem TranscendentalPointCoordUnconstructible :
  forall p : EuclideanPoint,
    (Transcendental (fst p) \/ Transcendental (snd p)) ->
    ~ ConstructiblePoint p.
Proof.
  intros p hTrans hConstructible.
  pose proof
    (ConstructiblePointCoordsAlgebraic
       p hConstructible) as hCoords.
  destruct hTrans as [hx | hy].
  - destruct hCoords as [hxAlg _].
    exact (TranscendentalNotAlgebraic
             (fst p) hx hxAlg).
  - destruct hCoords as [_ hyAlg].
    exact (TranscendentalNotAlgebraic
             (snd p) hy hyAlg).
Qed.

Theorem TranscendentalSegmentUnconstructible :
  forall p q : EuclideanPoint,
    Transcendental (PointDist p q) ->
    ~ ConstructibleSegment p q.
Proof.
  intros p q hTrans hConstructible.
  pose proof
    (ConstructibleSegmentAlgebraic
       p q hConstructible) as hLengthAlg.
  exact (TranscendentalNotAlgebraic
           (PointDist p q)
           hTrans
           hLengthAlg).
Qed.

Definition MainProof :=
  TranscendentalSegmentUnconstructible.