import Std

/- A trajectory in the (d+1)-cycle, recording rotations, active merges and
wraps. The input consists of a state and a list of commands in time order. -/
namespace Reset

inductive Letter where
  | rotate | merge

structure Trace where
  state : Nat
  rotations : Nat
  active : Nat
  wraps : Nat

def step (d : Nat) (p : Trace) : Letter → Trace
  | .rotate =>
    if p.state = d then
      { p with state := 0, rotations := p.rotations + 1, wraps := p.wraps + 1 }
    else
      { p with state := p.state + 1, rotations := p.rotations + 1 }
  | .merge =>
    if p.state = d then
      { p with state := 0, active := p.active + 1, wraps := p.wraps + 1 }
    else p

def Inv (d x : Nat) (p : Trace) : Prop :=
  d * p.active + p.state ≤ x + p.rotations ∧
  x + p.rotations + p.active = p.state + (d+1)*p.wraps

theorem step_preserves (d x : Nat) (p : Trace) (l : Letter)
    (h : Inv d x p) : Inv d x (step d p l) := by
  rcases h with ⟨cost, total⟩
  cases l <;> simp only [step] <;> split <;>
    simp_all [Inv, Nat.mul_add] <;> omega

theorem path_preserves (d x : Nat) (w : List Letter) (p : Trace)
    (hp : Inv d x p) : Inv d x (w.foldl (step d) p) := by
  induction w generalizing p with
  | nil => exact hp
  | cons l tail ih => exact ih _ (step_preserves d x p l hp)

theorem trajectory_accounting (d x : Nat) (w : List Letter) :
    Inv d x (w.foldl (step d) ⟨x,0,0,0⟩) := by
  apply path_preserves
  simp [Inv]

#print axioms trajectory_accounting

def rot : List Letter → Nat
  | [] => 0
  | .rotate :: w => rot w + 1
  | .merge :: w => rot w

def move (d x : Nat) : Letter → Nat
  | .rotate => if x = d then 0 else x+1
  | .merge => if x = d then 0 else x

def run (d x : Nat) (w : List Letter) := w.foldl (move d) x

theorem readout (d : Nat) (p : Trace) (w : List Letter) :
    (w.foldl (step d) p).rotations = p.rotations + rot w ∧
    (w.foldl (step d) p).state = run d p.state w := by
  induction w generalizing p with
  | nil => simp [rot,run]
  | cons l w ih =>
    have h := ih (step d p l)
    cases l <;> by_cases e : p.state = d <;>
      simp_all [step,move,run,rot,Nat.add_assoc,Nat.add_comm]

theorem run_valid (d x : Nat) (hx : x ≤ d) (w : List Letter) : run d x w ≤ d := by
  induction w generalizing x with
  | nil => exact hx
  | cons l w ih =>
    apply ih
    cases l <;> simp only [move] <;> split <;> omega

theorem to_top (d : Nat) (w : List Letter)
    (resets : ∀ x ≤ d, run d x w = d) : d*d ≤ rot w := by
  let n := d+1
  let s := rot w
  let x := (n - s % n) % n
  have hn : 0 < n := by dsimp [n]; omega
  have hx : x ≤ d := by have := Nat.mod_lt (n - s % n) hn; dsimp [x,n] at *; omega
  have hrem := Nat.mod_lt s hn
  have hx0 : (x+s)%n = 0 := by
    rw [Nat.add_mod]
    simp only [x, Nat.mod_mod]
    have h := Nat.add_mod (n-s%n) (s%n) n
    rw [Nat.mod_mod] at h
    rw [← h, Nat.sub_add_cancel (Nat.le_of_lt hrem), Nat.mod_self]
  let p : Trace := w.foldl (step d) ⟨x,0,0,0⟩
  have hr := readout d ⟨x,0,0,0⟩ w
  have hs : p.rotations = s := by simpa [p,s] using hr.1
  have he : p.state = d := hr.2.trans (resets x hx)
  have inv : Inv d x p := trajectory_accounting d x w
  rcases inv with ⟨cost,total⟩
  rw [he, hs] at cost total
  have hmod := congrArg (fun k => k % n) total
  change (x+s+p.active)%n = (d+n*p.wraps)%n at hmod
  rw [Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt (show d<n by simp [n]),
      Nat.add_mod (x+s) p.active n, hx0] at hmod
  simp only [Nat.zero_add, Nat.mod_mod] at hmod
  have hk : d ≤ p.active := by
    rw [← hmod]
    exact Nat.mod_le _ _
  have := Nat.mul_le_mul_left d hk
  change d*d ≤ s
  omega

theorem trailing_merges (d x k : Nat) :
    run d x (List.replicate k Letter.merge) = 0 → x = 0 ∨ x = d := by
  induction k generalizing x with
  | zero => exact fun h => Or.inl h
  | succ k ih =>
    rw [List.replicate_succ]
    intro h
    have hm := ih (move d x .merge) h
    by_cases e : x = d
    · exact Or.inr e
    · simpa [move,e] using hm

/-- The two executions keeping or deleting the last rotation suffice. -/
theorem last_rotation_bound (d : Nat) (hd : 2 ≤ d) (v : List Letter) (k : Nat)
    (keep : ∀ x ≤ d, run d x (v ++ [.rotate] ++ List.replicate k .merge) = 0)
    (deleted : ∀ x ≤ d, run d x (v ++ List.replicate k .merge) = 0) :
    d*d+1 ≤ rot v+1 := by
  have top : ∀ x ≤ d, run d x v = d := by
    intro x hx
    specialize keep x hx
    specialize deleted x hx
    simp only [run, List.foldl_append, List.foldl_cons, List.foldl_nil] at keep deleted
    have h := trailing_merges d (run d x v) k deleted
    have g := trailing_merges d (move d (run d x v) .rotate) k keep
    rcases h with hzero | htop
    · simp [move,hzero,show 0 ≠ d by omega] at g
      omega
    · exact htop
  have := to_top d v top
  omega
#print axioms last_rotation_bound

/-- Every starting state reaches zero, intact or with any one occurrence omitted. -/
def Robust (d : Nat) (w : List Letter) : Prop :=
  (∀ x ≤ d, run d x w = 0) ∧
  ∀ (u : List Letter) (l : Letter) (v : List Letter), w = u ++ l :: v →
    ∀ x ≤ d, run d x (u ++ v) = 0

theorem rot_append (u v : List Letter) : rot (u ++ v) = rot u + rot v := by
  induction u with
  | nil => simp [rot]
  | cons l u ih => cases l <;> simp [rot, ih, Nat.add_right_comm]

theorem rot_merges (k : Nat) : rot (List.replicate k .merge) = 0 := by
  induction k with
  | zero => rfl
  | succ k ih => simpa [List.replicate_succ, rot] using ih

theorem split_last_rotation (w : List Letter) :
    (∃ k, w = List.replicate k .merge) ∨
    ∃ v k, w = v ++ .rotate :: List.replicate k .merge := by
  induction w with
  | nil => exact Or.inl ⟨0, rfl⟩
  | cons l w ih =>
    rcases ih with ⟨k, rfl⟩ | ⟨v, k, rfl⟩
    · cases l with
      | rotate => exact Or.inr ⟨[], k, rfl⟩
      | merge => exact Or.inl ⟨k+1, List.replicate_succ.symm⟩
    · exact Or.inr ⟨l :: v, k, rfl⟩

theorem robust_rotations (d : Nat) (hd : 2 ≤ d) (w : List Letter)
    (h : Robust d w) : d*d + 1 ≤ rot w := by
  rcases split_last_rotation w with ⟨k, rfl⟩ | ⟨v, k, rfl⟩
  · have hx := trailing_merges d 1 k (h.1 1 (by omega))
    omega
  · have hb := last_rotation_bound d hd v k (by simpa using h.1)
        (h.2 v .rotate _ rfl)
    simpa [rot_append, rot, rot_merges] using hb

#print axioms robust_rotations

/-- The backwards two-layer calculation. The intact layer accepts from x
    when the word ends at zero. The safe layer also accepts every one-deletion run. -/
def intact (d : Nat) (w : List Letter) (x : Nat) : Bool := run d x w == 0

def safe (d : Nat) : List Letter → Nat → Bool
  | [], x => x == 0
  | l :: w, x => safe d w (move d x l) && intact d w x

theorem safe_of_runs (d x : Nat) (w : List Letter)
    (ok : run d x w = 0)
    (deleted : ∀ (u : List Letter) (l : Letter) (v : List Letter),
       w = u ++ l :: v → run d x (u ++ v) = 0) : safe d w x = true := by
  induction w generalizing x with
  | nil => simpa [safe, run] using ok
  | cons l w ih =>
    have h := deleted [] l w rfl
    simp only [List.nil_append] at h
    simp only [safe, Bool.and_eq_true, intact, beq_iff_eq]
    refine ⟨ih _ ok ?_, h⟩
    intro u a v e
    exact deleted (l :: u) a v (by simp [e])

def merges : List Letter → Nat
  | [] => 0
  | .rotate :: w => merges w
  | .merge :: w => merges w + 1

def mass : Nat → (Nat → Nat) → Nat
  | 0, _ => 0
  | n+1, f => mass n f + f n

theorem mass_mono {n : Nat} {f g : Nat → Nat} (h : ∀ i < n, f i ≤ g i) :
    mass n f ≤ mass n g := by
  induction n with
  | zero => exact Nat.le_refl _
  | succ n ih =>
    simp only [mass]
    exact Nat.add_le_add (ih (fun i hi => h i (by omega))) (h n (by omega))

theorem mass_shift (n : Nat) (f : Nat → Nat) :
    mass n (fun i => f (i+1)) + f 0 = mass (n+1) f := by
  induction n with
  | zero => simp [mass]
  | succ n ih =>
    change mass n (fun i => f (i+1)) + f (n+1) + f 0 = mass (n+1) f + f (n+1)
    omega

def score (d : Nat) (w : List Letter) (x : Nat) : Nat :=
  (intact d w x).toNat + (safe d w x).toNat

theorem score_cons_le (d x : Nat) (l : Letter) (w : List Letter) :
    score d (l :: w) x ≤ score d w (move d x l) := by
  change (intact d w (move d x l)).toNat + (_ && _).toNat ≤ _
  unfold score
  cases safe d w (move d x l) <;> cases intact d w x <;> simp

theorem rotate_mass (d : Nat) (w : List Letter) :
    mass (d+1) (score d (.rotate :: w)) ≤ mass (d+1) (score d w) := by
  rw [← mass_shift d (score d w)]
  apply Nat.add_le_add
  · apply mass_mono
    intro i hi
    simpa [move, Nat.ne_of_lt hi] using score_cons_le d i .rotate w
  · simpa [move] using score_cons_le d d .rotate w

theorem merge_mass (d : Nat) (w : List Letter) :
    mass (d+1) (score d (.merge :: w)) ≤ mass (d+1) (score d w) + 1 := by
  have small : mass d (score d (.merge :: w)) ≤ mass d (score d w) := by
    apply mass_mono
    intro i hi
    simpa [move, Nat.ne_of_lt hi] using score_cons_le d i .merge w
  have last : score d (.merge :: w) d ≤ score d w d + 1 := by
    change (intact d w (move d d .merge)).toNat +
      (safe d w (move d d .merge) && intact d w d).toNat ≤ _
    rw [show move d d .merge = 0 by simp [move]]
    unfold score
    cases intact d w 0 <;> cases intact d w d <;> cases safe d w 0 <;>
      cases safe d w d <;> decide
  simp only [mass]
  omega

theorem empty_mass (d : Nat) : mass (d+1) (score d []) = 2 := by
  have val (x : Nat) : score d [] x = if x = 0 then 2 else 0 := by
    by_cases h : x = 0 <;> simp [score, intact, run, safe, h]
  have all (k : Nat) : mass (k+1) (score d []) = 2 := by
    induction k with
    | zero => simp [mass, val]
    | succ k ih => simpa only [mass, val, Nat.succ_ne_zero, if_false, Nat.add_zero]
                     using ih
  exact all d

theorem mass_budget (d : Nat) (w : List Letter) :
    mass (d+1) (score d w) ≤ 2 + merges w := by
  induction w with
  | nil => simp [empty_mass, merges]
  | cons l w ih =>
    cases l with
    | rotate => exact Nat.le_trans (rotate_mass d w) ih
    | merge =>
      have := merge_mass d w
      simp only [merges]
      omega

theorem robust_merges (d : Nat) (w : List Letter) (h : Robust d w) :
    2*d ≤ merges w := by
  have both (x : Nat) (hx : x ≤ d) : score d w x = 2 := by
    have s := safe_of_runs d x w (h.1 x hx) (fun u l v e => h.2 u l v e x hx)
    simp [score, intact, h.1 x hx, s]
  have calcMass (k : Nat) (hk : k ≤ d+1) : mass k (score d w) = 2*k := by
    induction k with
    | zero => rfl
    | succ k ih =>
      rw [mass, both k (by omega), ih (by omega)]
      omega
  have := mass_budget d w
  rw [calcMass (d+1) (by omega)] at this
  omega

theorem count_letters (w : List Letter) : w.length = rot w + merges w := by
  induction w with
  | nil => rfl
  | cons l w ih => cases l <;> simp [rot, merges, ih] <;> omega

theorem robust_length (d : Nat) (hd : 2 ≤ d) (w : List Letter)
    (h : Robust d w) : (d+1)*(d+1) ≤ w.length := by
  have hr := robust_rotations d hd w h
  have hm := robust_merges d w h
  rw [count_letters]
  simp only [Nat.add_mul, Nat.mul_add, Nat.mul_one, Nat.one_mul]
  omega

#print axioms robust_merges
#print axioms robust_length
end Reset
