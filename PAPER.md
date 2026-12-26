# Cadastral Integration & Property-Rights Transition in Korean Unification

**An Institutional, Geodetic, and Formal Economic Analysis**  
*(남북한 통일 시 지적학·소유권 통합 및 재산권 전환 경제학)*

**Author:** Hyeon-Geun Oh (오현근), Department of Land Management, College of Humanities and Social Sciences, Cheongju University, Cheongju, Republic of Korea  
**ORCID:** [https://orcid.org/0009-0007-6327-2520](https://orcid.org/0009-0007-6327-2520)  
**Version:** Working Paper v1.0 (December 2026)  
**Companion Paper:** [`ohhyeongeun/post-labor-asi-political-economy`](https://github.com/ohhyeongeun/post-labor-asi-political-economy)

## Abstract

Korean unification would require reconciling two fundamentally divergent land administration regimes separated since 1945: South Korea's Torrens-inspired, LADM-compatible digital cadastre anchored on KGD2002 (ITRF2000/GRS80), and North Korea's socialist state-and-cooperative ownership regime overlaying post-1990s informal marketized use-rights and legacy Pulkovo-era cartography. Extending the companion framework on post-labor political economy and distributive justice, this paper integrates historical-institutional comparison, comparative lessons from German reunification and Central/Eastern European agrarian transitions, geodetic and ISO 19152 LADM harmonization architecture, and a formal economic model of restitution versus compensation. Eleven structural lemmas are formalized in pure core Lean 4 (`Formalization/UnificationCadastre.lean`), accompanied by a reproducible Python verification and figure-generation suite (`simulations/verify_model.py`).

## 1. Structural Comparison of South & North Korean Land Administration

| Dimension | South Korea (ROK) | North Korea (DPRK) |
|---|---|---|
| **Historical Baseline** | 1910–1918 Joseon Land Survey (Fedman, 2012) | 1910–1918 Survey + 1946 Land Reform |
| **Core Legal Regime** | Private ownership; digital registry | Socialist state / cooperative ownership |
| **Key Modernization** | Special Act on Cadastral Resurvey (2011) | Post-1990s informal housing & use-rights |
| **Geodetic Datum** | KGD2002 (ITRF2000 / GRS80) | Legacy Pulkovo 1942 / Krassovsky 1940 |
| **Standard Alignment** | ISO 19152 LADM compatible | Non-interoperable legacy records |

## 2. Comparative Transitional Precedents

- **Germany (Treuhandanstalt & *Rückgabe vor Entschädigung*):** Under the 1990 *Vermögensgesetz* and 1994 *EALG*, Germany prioritized physical restitution over monetary compensation. As documented by Akerlof et al. (1991), Sinn & Sinn (1992), Stack (1997), and the Federal Constitutional Court (*BVerfG*, 2000), unresolved claims generated severe title uncertainty, litigation delays, and investment freeze.
- **Central & Eastern Europe (CEE) & FSU:** Cross-country analyses by Swinnen (1999), Swinnen & Heinegg (2002), Lerman (2001), and Rozelle & Swinnen (2004) show that restitution and fragmented co-ownership slowed farm restructuring relative to clean-title or rapid distributive reforms. Multiple overlapping exclusion rights create a *tragedy of the anticommons* (Heller, 1998; Buchanan & Yoon, 2000).

## 3. Technical Cadastral Harmonization

1. **7-Parameter Helmert / Bursa–Wolf Datum Transformation:** Transforms legacy Pulkovo 1942 (EPSG:4284, Krassovsky 1940) coordinates into KGD2002 (ITRF2000/GRS80) via weighted least squares across common control points (Reit, 1998).
2. **AI / Satellite / UAV / LiDAR Boundary Reconstruction:** High-resolution imagery and deep fully convolutional networks (Crommelinck et al., 2016; Xia et al., 2019) generate rapid fit-for-purpose visible boundary layers ahead of field resurvey.
3. **ISO 19152 LADM (2024) Multi-Layered Claims:** Preserves competing legal and *de facto* tenure layers (`LA_Party`, `LA_RRR`, `LA_BAUnit`, `LA_SpatialUnit`) across four strictly ordered tiers:
   - Tier 0: `verifiedPre1945Title`
   - Tier 1: `bonaFideOccupancy`
   - Tier 2: `cooperativeShare`
   - Tier 3: `unverifiedInformalClaim`

## 4. Formal Economic Model & Verification

- **Restitution vs. Compensation:**
  - $W_{\mathrm{rest}}(T) = V_{\mathrm{post}} e^{-(r+\delta)T} + J_{\mathrm{hist}} - c_{\mathrm{lit}} T V_{\mathrm{post}}$
  - $W_{\mathrm{comp}} = V_{\mathrm{post}} + \alpha J_{\mathrm{hist}} - \phi \kappa V_{\mathrm{post}}$
  - Monetary compensation dominates whenever litigation and title-cloud delay $T > T^*(J_{\mathrm{hist}})$.
- **Henry George Land-Value Capture (LVC):** Grounded in Arnott & Stiglitz (1979), infrastructure financing achieves non-deficit balance when $\tau \Delta R \ge G + B + S_{\mathrm{CLT}}$.
- **Rural Cooperative Equity:** Combining historical-share recognition with egalitarian household shares reduces post-transition Gini inequality without blocking plot transferability.

See `Formalization/UnificationCadastre.lean` for the 11 Lean 4 theorems, `simulations/verify_model.py` for pytest verification and figures, and `paper/references.bib` for all 25 verified references.


## Limitations

- The model is not calibrated. Output value, the justice weight, litigation cost and the buyout ratio are symbols or illustrative inputs, so the delay threshold $T^{*}$ has no estimated value for Korea.
- Historical justice enters as a single monetary weight $J_{\mathrm{hist}}$. That simplification makes the comparison possible and also settles part of the moral question by assumption.
- German and Central European restitution took place under different income gaps, records and institutions, so these cases suggest mechanisms and do not predict outcomes.
- The description of current North Korean registers and datums rests on secondary literature. The transformation parameters would have to be measured at common control points.

## AI-Assistance Disclosure

Portions of literature verification, drafting, LaTeX formatting, Lean 4 encoding, and Python verification scripts received AI research assistance; the human author remains fully responsible for all claims, citations, proofs, and interpretations. The Lean file was compiled with Lean 4.37.1 on 26 December 2026 (exit code 0).

In the revision of 26 December 2026, Claude (Anthropic) was used to check the bibliographic records against Crossref, to compile the Lean file (Lean 4.37.1, exit code 0), and to draft the added source notes, keywords and limitations.
