(* Disable universe checking so that Type : Type *)
Unset Universe Checking.

(* Hurkens' Paradox in System U- (using Type : Type) *)
Section Hurkens.

  (* Assume any target proposition/type B (we will instantiate B := False) *)
  Variable B : Type.

  (* Preliminary definitions *)
  Definition V : Type :=
    forall (A : Type), ((A -> Type) -> A -> Type) -> A -> Type.

  Definition U : Type := V -> Type.

  Definition sb (z : V) : V :=
    fun (A : Type) (r : (A -> Type) -> A -> Type) (a : A) =>
      r (z A r) a.

  Definition le (i : U -> Type) (x : U) : Type :=
    x (fun (A : Type) (r : (A -> Type) -> A -> Type) (a : A) =>
         i (fun (v : V) => sb v A r a)).

  Definition induct (i : U -> Type) : Type :=
    forall (x : U), le i x -> i x.

  Definition WF : U :=
    fun (z : V) => induct (z U le).

  Definition I (x : U) : Type :=
    (forall (i : U -> Type), le i x -> i (fun (v : V) => sb v U le x)) -> B.

  (* Lemma 1: WF is inductive (well-founded) *)
  Lemma Omega : forall (i : U -> Type), induct i -> i WF.
  Proof.
    intros i y.
    apply y.
    unfold le, WF, induct.
    intros x H0.
    apply y.
    exact H0.
  Qed.

  (* Lemma 2: I is inductive *)
  Lemma lemma1 : induct I.
  Proof.
    unfold induct.
    intros x p.
    unfold I.
    intros q.
    apply (q I p).
    intros i H0.
    apply (q (fun y => i (fun v => sb v U le y))).
    exact H0.
  Qed.

  (* Lemma 3: I WF holds *)
  Lemma lemma2 : I WF.
  Proof.
    exact (Omega I lemma1).
  Qed.

  (* Derive B *)
  Theorem paradox : B.
  Proof.
    apply lemma2.
    intros i H0.
    apply (Omega (fun y => i (fun v => sb v U le y))).
    intros x H1.
    apply H0.
    exact H1.
  Qed.

End Hurkens.

(* Instantiate B with False to get a closed proof of False *)
Theorem false_proof : False.
Proof.
  exact (paradox False).
Qed.
