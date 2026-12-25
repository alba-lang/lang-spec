(* 1. Disable universe checking to get Type : Type *)
Unset Universe Checking.

(* 2. Custom Sigma (dependent pair) and False so zero libraries are needed *)
Inductive False : Prop := .

Inductive Sigma (A : Type) (B : A -> Type) : Type :=
  | exist : forall (x : A), B x -> Sigma A B.

(* 3. Inductive type of sets (W-type / Aczel sets) *)
Inductive USet : Type :=
  | mkSet : forall (A : Type), (A -> USet) -> USet.

(* 4. Define membership: x ∈ y iff exists a : A, x = f a *)
Inductive eq {A : Type} (x : A) : A -> Type :=
  | refl : eq x x.

Definition mem (x y : USet) : Type :=
  match y with
  | mkSet A f => Sigma A (fun a => eq x (f a))
  end.

(* 5. The Russell set R = { x : USet | mem x x -> False } *)
Definition R : USet :=
  mkSet (Sigma USet (fun x => mem x x -> False))
        (fun p => match p with exist _ _ x _ => x end).

(* 6. Proof that R ∈ R -> False *)
Definition R_not_in_R (H : mem R R) : False :=
  match H with
  | exist _ _ (exist _ _ x Hnot) Heq =>
      (* Heq has type: eq R x *)
      (* Transport H : mem R R along Heq to get mem x x *)
      let Hxx : mem x x :=
        match Heq in (eq _ z) return (mem z z) with
        | refl _ => H
        end
      in Hnot Hxx
  end.

(* 7. Proof that R ∈ R *)
Definition R_in_R : mem R R :=
  exist _ _ (exist _ _ R R_not_in_R) (refl R).

(* 8. Proof of False *)
Definition paradox : False :=
  R_not_in_R R_in_R.

