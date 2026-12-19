"""
Verification and simulation suite for:
  Cadastral Integration & Property-Rights Transition in Korean Unification
  (남북한 통일 시 지적학·소유권 통합 및 재산권 전환 경제학)

Companion to: ohhyeongeun/post-labor-asi-political-economy

Run tests:
    pytest simulations/verify_model.py -v
Generate publication figures:
    python3 simulations/verify_model.py
"""

from __future__ import annotations

import os
from dataclasses import dataclass
from typing import Tuple

import numpy as np
import pytest

try:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    HAS_MPL = True
except ImportError:
    HAS_MPL = False


FIG_DIR = os.path.join(os.path.dirname(__file__), "figures")


@dataclass(frozen=True)
class ModelParams:
    """Normalized parameters for parcel-level restitution vs. compensation model."""
    v_post: float = 1.0          # Baseline post-transition parcel value (normalized)
    r_discount: float = 0.06     # Social discount rate (6% annual)
    alpha_comp: float = 0.35     # Historical-justice credit retained by compensation
    lit_cost_rate: float = 0.04  # Annual litigation/anticommons deadweight cost rate
    fdi_decay: float = 0.08      # Annual FDI / capital-obsolescence rate under title cloud
    fiscal_shadow: float = 0.12  # Marginal cost of public funds (MCF - 1) on payouts
    comp_ratio: float = 0.50     # Monetary compensation payout as fraction of v_post


def welfare_restitution(
    j_hist: float | np.ndarray,
    delay_years: float | np.ndarray,
    p: ModelParams = ModelParams(),
) -> float | np.ndarray:
    """Present-value welfare under in-kind restitution ('Rückgabe vor Entschädigung')."""
    discounted_v = p.v_post * np.exp(-(p.r_discount + p.fdi_decay) * delay_years)
    litigation_loss = p.lit_cost_rate * delay_years * p.v_post
    return discounted_v + j_hist - litigation_loss


def welfare_compensation(
    j_hist: float | np.ndarray,
    p: ModelParams = ModelParams(),
) -> float | np.ndarray:
    """Present-value welfare under fast-track monetary compensation + clean title."""
    fiscal_distortion = p.fiscal_shadow * p.comp_ratio * p.v_post
    return p.v_post + p.alpha_comp * j_hist - fiscal_distortion


def critical_delay_years(j_hist: float, p: ModelParams = ModelParams()) -> float:
    """Solve for the delay T* (years) at which W_rest(T*) == W_comp."""
    target = welfare_compensation(j_hist, p)
    # Bisection over [0, 40] years (monotonically decreasing in delay)
    lo, hi = 0.0, 40.0
    if welfare_restitution(j_hist, lo, p) <= target:
        return 0.0
    if welfare_restitution(j_hist, hi, p) >= target:
        return hi
    for _ in range(80):
        mid = 0.5 * (lo + hi)
        if welfare_restitution(j_hist, mid, p) > target:
            lo = mid
        else:
            hi = mid
    return 0.5 * (lo + hi)


def lvc_coverage_ratio(
    capture_rate: float | np.ndarray,
    uplift_multiple: float | np.ndarray,
    infra_cost_ratio: float = 0.40,
) -> float | np.ndarray:
    """Ratio of captured land-value uplift to unification infrastructure cost."""
    return (capture_rate * uplift_multiple) / infra_cost_ratio


def helmert_7param_transform(
    xyz: np.ndarray,
    tx: float,
    ty: float,
    tz: float,
    rx_arcsec: float,
    ry_arcsec: float,
    rz_arcsec: float,
    scale_ppm: float,
) -> np.ndarray:
    """Linearized Bursa-Wolf 7-parameter 3D Helmert datum transformation."""
    arcsec_to_rad = np.pi / (180.0 * 3600.0)
    rx, ry, rz = rx_arcsec * arcsec_to_rad, ry_arcsec * arcsec_to_rad, rz_arcsec * arcsec_to_rad
    s = scale_ppm * 1e-6
    rot = np.array([
        [1.0 + s, -rz,      ry],
        [rz,       1.0 + s, -rx],
        [-ry,      rx,      1.0 + s],
    ])
    t = np.array([tx, ty, tz])
    return (rot @ xyz.T).T + t


def simulate_rural_cooperative_equity(
    n_households: int = 200,
    pre1945_gini: float = 0.65,
    equal_share_weight: float = 0.5,
) -> Tuple[float, float]:
    """Compare post-transition Gini coefficient under pure restitution vs. hybrid share model."""
    rng = np.random.default_rng(42)
    # Skewed log-normal proxy for pre-1945 land holdings
    raw_hist = rng.lognormal(mean=0.0, sigma=pre1945_gini * 1.8, size=n_households)
    raw_hist = raw_hist / raw_hist.sum()
    equal_alloc = np.ones(n_households) / n_households
    hybrid = (1.0 - equal_share_weight) * raw_hist + equal_share_weight * equal_alloc

    def gini(x: np.ndarray) -> float:
        xs = np.sort(x)
        n = len(xs)
        idx = np.arange(1, n + 1)
        return float((2.0 * np.sum(idx * xs) / (n * np.sum(xs))) - (n + 1.0) / n)

    return gini(raw_hist), gini(hybrid)


# ---------------------------------------------------------------------------
# Pytest verification suite
# ---------------------------------------------------------------------------

def test_welfare_monotone_in_delay():
    p = ModelParams()
    delays = np.linspace(0.0, 10.0, 21)
    vals = welfare_restitution(j_hist=0.4, delay_years=delays, p=p)
    assert np.all(np.diff(vals) < 0), "Restitution welfare must strictly decline with delay."


def test_compensation_dominates_at_high_delay():
    p = ModelParams()
    assert welfare_compensation(0.3, p) > welfare_restitution(0.3, delay_years=5.0, p=p)


def test_restitution_preferred_at_zero_delay_high_justice():
    p = ModelParams()
    assert welfare_restitution(0.6, delay_years=0.0, p=p) > welfare_compensation(0.6, p)


def test_critical_delay_increases_with_justice_weight():
    p = ModelParams()
    t1 = critical_delay_years(0.2, p)
    t2 = critical_delay_years(0.5, p)
    assert t2 > t1 >= 0.0


def test_lvc_henry_george_threshold():
    # At uplift = 0.8 and infra_cost_ratio = 0.4, 50% capture exactly balances budget
    ratio = lvc_coverage_ratio(capture_rate=0.50, uplift_multiple=0.80, infra_cost_ratio=0.40)
    assert np.isclose(ratio, 1.0)


def test_helmert_identity():
    pts = np.array([[3040000.0, 4050000.0, 3850000.0], [3050000.0, 4040000.0, 3860000.0]])
    out = helmert_7param_transform(pts, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
    assert np.allclose(pts, out)


def test_hybrid_cooperative_reduces_gini():
    g_rest, g_hybrid = simulate_rural_cooperative_equity(equal_share_weight=0.5)
    assert g_hybrid < g_rest


# ---------------------------------------------------------------------------
# Figure generation
# ---------------------------------------------------------------------------

def generate_figures() -> None:
    if not HAS_MPL:
        print("matplotlib not installed; skipping figure generation.")
        return

    os.makedirs(FIG_DIR, exist_ok=True)
    p = ModelParams()

    # Figure 1: Restitution vs. Compensation Regime Map
    j_vals = np.linspace(0.0, 0.8, 120)
    t_star = np.array([critical_delay_years(float(j), p) for j in j_vals])

    fig, ax = plt.subplots(figsize=(7.2, 4.4))
    ax.plot(j_vals, t_star, color="#1b4965", linewidth=2.4, label=r"Indifference frontier $T^*(J_{\mathrm{hist}})$")
    ax.fill_between(j_vals, t_star, 6.5, color="#cae9ff", alpha=0.55, label="Monetary Compensation Preferred")
    ax.fill_between(j_vals, 0.0, t_star, color="#f4a261", alpha=0.35, label="In-Kind Restitution Preferred")
    ax.set_ylim(0, 6.5)
    ax.set_xlabel(r"Historical-Justice Welfare Weight ($J_{\mathrm{hist}} / V_{\mathrm{post}}$)")
    ax.set_ylabel(r"Litigation & Title-Cloud Delay $T$ (Years)")
    ax.set_title("Restitution vs. Compensation Optimal Policy Frontier")
    ax.legend(loc="upper left", frameon=True)
    ax.grid(True, linestyle="--", alpha=0.4)
    fig.tight_layout()
    fig.savefig(os.path.join(FIG_DIR, "fig1_regime_frontier.png"), dpi=300)
    plt.close(fig)

    # Figure 2: LVC Fiscal Coverage Contour
    cap = np.linspace(0.1, 0.9, 100)
    uplift = np.linspace(0.2, 1.4, 100)
    CC, UU = np.meshgrid(cap, uplift)
    COV = lvc_coverage_ratio(CC, UU, infra_cost_ratio=0.40)

    fig, ax = plt.subplots(figsize=(7.2, 4.4))
    cs = ax.contourf(CC, UU, COV, levels=[0.0, 0.5, 0.75, 1.0, 1.25, 1.5, 2.5], cmap="YlGnBu", alpha=0.85)
    cbar = fig.colorbar(cs, ax=ax)
    cbar.set_label("LVC / Infrastructure Cost Coverage Ratio")
    line = ax.contour(CC, UU, COV, levels=[1.0], colors="#d62828", linewidths=2.2)
    ax.clabel(line, fmt={1.0: "Balance = 1.0"}, inline=True, fontsize=9)
    ax.set_xlabel(r"Land-Value Capture Rate ($\tau$)")
    ax.set_ylabel(r"Infrastructure-Induced Land-Value Uplift ($\Delta R / V_0$)")
    ax.set_title("Henry George LVC Fiscal Sustainability Frontier")
    fig.tight_layout()
    fig.savefig(os.path.join(FIG_DIR, "fig2_lvc_sustainability.png"), dpi=300)
    plt.close(fig)
    print(f"Saved figures to {FIG_DIR}")


if __name__ == "__main__":
    generate_figures()
