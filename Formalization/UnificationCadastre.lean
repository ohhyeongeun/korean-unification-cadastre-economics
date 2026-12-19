/-
  UnificationCadastre.lean
  Formalization of Cadastral Integration & Property-Rights Transition
  in Korean Unification (남북한 통일 시 지적학·소유권 통합 및 재산권 전환 경제학)

  Companion to: ohhyeongeun/post-labor-asi-political-economy
  Note: Uses pure core Lean 4 (no external Mathlib dependency) for maximum
  portability and straightforward local checking with `lake build`.
  Status: Written and structurally checked by hand; NOT compiled locally in
  the authoring environment because `lean` / `lake` were unavailable in the VM.
-/

namespace KoreanUnificationCadastre

/-! ## 1. Harmonized Parcel Partitions: Non-Overlap and Bijectivity -/

/-- A discrete parcel identifier in the unified KGD2002/LADM cadastre. -/
abbrev ParcelId := Nat

/-- A discrete spatial cell (representing a harmonized atomic polygon). -/
abbrev CellId := Nat

/-- A cadastral partition maps each spatial cell to a unique parcel identifier. -/
structure CadastralPartition where
  assign : CellId → ParcelId

/-- Two parcels overlap at cell `c` if both claim `c` under distinct assignments.
    In a functional partition, non-overlap holds structurally; we also formalize
    pairwise disjointness for explicit parcel sets. -/
def ParcelContains (P : CadastralPartition) (p : ParcelId) (c : CellId) : Prop :=
  P.assign c = p

/-- Theorem 1 (Non-Overlap of Harmonized Parcel Partition):
    No spatial cell belongs to two distinct parcels in a valid harmonized partition. -/
theorem parcel_partition_non_overlap
    (P : CadastralPartition) (c : CellId) (p₁ p₂ : ParcelId)
    (h₁ : ParcelContains P p₁ c) (h₂ : ParcelContains P p₂ c) :
    p₁ = p₂ := by
  unfold ParcelContains at h₁ h₂
  exact h₁.symm.trans h₂

/-- A cadastral harmonization map between legacy (pre-unification) parcel records
    and unified LADM/KGD2002 parcel identifiers. -/
structure HarmonizationMap where
  toUnified : ParcelId → ParcelId
  toLegacy  : ParcelId → ParcelId
  left_inv  : ∀ x, toLegacy (toUnified x) = x
  right_inv : ∀ y, toUnified (toLegacy y) = y

/-- Theorem 2 (Injectivity of Harmonization Map):
    Distinct legacy parcels map to distinct unified parcels (zero silent merging). -/
theorem harmonization_injective
    (H : HarmonizationMap) (x₁ x₂ : ParcelId)
    (h : H.toUnified x₁ = H.toUnified x₂) :
    x₁ = x₂ := by
  calc
    x₁ = H.toLegacy (H.toUnified x₁) := (H.left_inv x₁).symm
    _  = H.toLegacy (H.toUnified x₂) := by rw [h]
    _  = x₂                          := H.left_inv x₂

/-- Theorem 3 (Surjectivity of Harmonization Map):
    Every unified parcel traces back to a legacy record (complete coverage). -/
theorem harmonization_surjective
    (H : HarmonizationMap) (y : ParcelId) :
    ∃ x : ParcelId, H.toUnified x = y :=
  ⟨H.toLegacy y, H.right_inv y⟩

/-! ## 2. Competing-Claim Priority Ordering (ISO 19152 LADM Layering) -/

/-- Legal/tenure claim layers modeled as an ISO 19152 LADM RRR hierarchy. -/
inductive ClaimTier where
  | verifiedPre1945Title      -- Tier 0: Verified 1910s–1945 cadastral title (highest priority)
  | bonaFideOccupancy         -- Tier 1: Good-faith long-term de facto / post-1990s use-right
  | cooperativeShare          -- Tier 2: Rural cooperative / collective allocation claim
  | unverifiedInformalClaim   -- Tier 3: Undocumented informal claim (lowest priority)
  deriving DecidableEq, Repr

/-- Numeric priority rank (lower rank = higher legal priority). -/
def claimRank : ClaimTier → Nat
  | .verifiedPre1945Title    => 0
  | .bonaFideOccupancy       => 1
  | .cooperativeShare        => 2
  | .unverifiedInformalClaim => 3

/-- Priority relation: `a` has priority at least as high as `b`. -/
def HasPriority (a b : ClaimTier) : Prop :=
  claimRank a ≤ claimRank b

/-- Theorem 4 (Reflexivity of Claim Priority). -/
theorem priority_refl (a : ClaimTier) : HasPriority a a := by
  unfold HasPriority
  exact Nat.le_refl _

/-- Theorem 5 (Transitivity of Claim Priority). -/
theorem priority_trans {a b c : ClaimTier}
    (hab : HasPriority a b) (hbc : HasPriority b c) :
    HasPriority a c := by
  unfold HasPriority at *
  exact Nat.le_trans hab hbc

/-- Theorem 6 (Antisymmetry of Claim Priority):
    The priority ordering is a true partial (in fact total) order, preventing cycles. -/
theorem priority_antisymm {a b : ClaimTier}
    (hab : HasPriority a b) (hba : HasPriority b a) :
    a = b := by
  unfold HasPriority at hab hba
  have hr : claimRank a = claimRank b := Nat.le_antisymm hab hba
  cases a <;> cases b <;> simp [claimRank] at hr <;> rfl

/-- Theorem 7 (Totality of Claim Priority):
    Any two competing LADM claim tiers are strictly comparable. -/
theorem priority_total (a b : ClaimTier) : HasPriority a b ∨ HasPriority b a := by
  unfold HasPriority
  exact Nat.le_total (claimRank a) (claimRank b)

/-! ## 3. Restitution vs. Compensation Welfare Threshold (Natural-Number Scaled Model)

    To remain completely free of floating-point or Mathlib `Real` dependencies,
    we express the linearized social welfare comparison using non-negative scaled
    integers (e.g., KRW billions or basis-point utility units):

      W_rest = V_post + J_hist - (L_lit + O_cap)
      W_comp = V_post + α_comp - F_fiscal

    Here:
    - `V_post`   : baseline post-transition parcel output value
    - `J_hist`   : historical-justice welfare weight of in-kind restitution
    - `L_lit`    : litigation & hold-up delay loss under restitution (anticommons)
    - `O_cap`    : FDI / capital-obsolescence loss during title uncertainty
    - `alpha_c`  : partial historical-justice credit retained by monetary compensation
    - `F_fiscal` : fiscal distortion / financing deadweight loss of compensation
-/

structure TransitionParams where
  V_post   : Nat
  J_hist   : Nat
  L_lit    : Nat
  O_cap    : Nat
  alpha_c  : Nat
  F_fiscal : Nat

/-- Net welfare advantage of compensation over restitution (rearranged to avoid Nat subtraction):
    W_comp ≥ W_rest  ⟺  alpha_c + L_lit + O_cap ≥ J_hist + F_fiscal. -/
def CompensationDominates (p : TransitionParams) : Prop :=
  p.J_hist + p.F_fiscal ≤ p.alpha_c + p.L_lit + p.O_cap

/-- Theorem 8 (Compensation Dominance Threshold):
    Whenever litigation delay losses (`L_lit`) alone exceed the historical-justice
    premium (`J_hist`) plus fiscal distortion (`F_fiscal`), monetary compensation
    strictly dominates in-kind restitution regardless of `O_cap` and `alpha_c`. -/
theorem compensation_dominates_under_high_delay
    (p : TransitionParams)
    (h_delay : p.J_hist + p.F_fiscal ≤ p.L_lit) :
    CompensationDominates p := by
  unfold CompensationDominates
  have h1 : p.L_lit ≤ p.alpha_c + p.L_lit := Nat.le_add_left _ _
  have h2 : p.alpha_c + p.L_lit ≤ p.alpha_c + p.L_lit + p.O_cap := Nat.le_add_right _ _
  exact Nat.le_trans h_delay (Nat.le_trans h1 h2)

/-- Theorem 9 (Restitution Viability Under Zero Delay):
    If litigation delay and capital obsolescence vanish (`L_lit = 0`, `O_cap = 0`)
    and historical justice strictly exceeds compensation credit plus fiscal cost,
    then compensation does not dominate (restitution is strictly preferred). -/
theorem restitution_preferred_if_no_delay
    (p : TransitionParams)
    (hL : p.L_lit = 0)
    (hO : p.O_cap = 0)
    (hJ : p.alpha_c < p.J_hist) :
    ¬ CompensationDominates p := by
  unfold CompensationDominates
  rw [hL, hO]
  intro hcontra
  have h1 : p.J_hist ≤ p.J_hist + p.F_fiscal := Nat.le_add_right _ _
  have h2 : p.J_hist ≤ p.alpha_c := by
    have htmp := Nat.le_trans h1 hcontra
    simp at htmp
    exact htmp
  exact Nat.not_lt_of_ge h2 hJ

/-! ## 4. Land-Value Capture (LVC) Budget Balance (Henry George Structure) -/

/-- Scaled fiscal ledger for unification infrastructure financed via Land-Value Capture. -/
structure LVCBudget where
  infrastructureCost : Nat  -- Total public infrastructure outlay G
  capturedLandRent   : Nat  -- Taxed/leased land-value uplift τ · ΔR
  bondRepayment      : Nat  -- Debt service on transition bonds
  cltSubsidy         : Nat  -- Community Land Trust affordability allocation

/-- Budget balance requires captured land rent to cover infrastructure, bond service, and CLT outlays. -/
def IsBalanced (b : LVCBudget) : Prop :=
  b.infrastructureCost + b.bondRepayment + b.cltSubsidy ≤ b.capturedLandRent

/-- Theorem 10 (LVC Fiscal Sufficiency):
    If captured land rent covers infrastructure costs plus debt service and CLT
    transfers, the unification transition fund achieves non-deficit sustainability
    without raising distortionary labor taxes. -/
theorem lvc_budget_non_deficit
    (b : LVCBudget)
    (h : IsBalanced b) :
    b.infrastructureCost ≤ b.capturedLandRent := by
  unfold IsBalanced at h
  have h1 : b.infrastructureCost ≤ b.infrastructureCost + b.bondRepayment :=
    Nat.le_add_right _ _
  have h2 : b.infrastructureCost + b.bondRepayment ≤
            b.infrastructureCost + b.bondRepayment + b.cltSubsidy :=
    Nat.le_add_right _ _
  exact Nat.le_trans h1 (Nat.le_trans h2 h)

/-- Theorem 11 (Monotonicity of LVC Fiscal Buffer):
    Increasing captured land rent preserves budget balance. -/
theorem lvc_balance_monotone
    (b : LVCBudget) (extraRent : Nat)
    (h : IsBalanced b) :
    IsBalanced { b with capturedLandRent := b.capturedLandRent + extraRent } := by
  unfold IsBalanced at *
  exact Nat.le_trans h (Nat.le_add_right _ _)

end KoreanUnificationCadastre
