# Preprint & Repository Submission Checklist

- [x] **Original Research Scope**: Cadastral harmonization, property-rights transition economics, ISO 19152 LADM modeling, and comparative German/Eastern European lessons tailored to Korean unification.
- [x] **Companion Linkage**: Explicitly references and extends `ohhyeongeun/post-labor-asi-political-economy`.
- [x] **Bibliography Verification**: All 25 entries in `paper/references.bib` verified against real publications, standards, statutes, court press releases, and DOIs/ISBNs/URLs (zero fabricated citations).
- [x] **Lean 4 Formalization**: `Formalization/UnificationCadastre.lean` provided in pure core Lean 4 (zero external Mathlib dependency).
  - [ ] *Pending local verification*: Run `lake build` on a workstation with Lean 4 installed (not installed in authoring VM).
- [x] **Python Simulation & Verification Suite**: `simulations/verify_model.py` includes 7 pytest assertions and generates `fig1_regime_frontier.png` and `fig2_lvc_sustainability.png`.
  - [ ] *Pending local execution*: Run `pytest simulations/verify_model.py -v` and `python3 simulations/verify_model.py` locally.
- [ ] **LaTeX Compilation**: Run `pdflatex` + `bibtex` twice in `paper/` to verify PDF output and zero warnings/errors.
- [ ] **Packaging for arXiv / Overleaf**:
  - Bundle `paper/paper.tex`, `paper/references.bib`, and generated `simulations/figures/*.png` (updating graphic paths if placed flat).
  - Confirm author ORCID, institutional affiliation (`Cheongju University` / 청주대학교), and CC BY 4.0 license metadata before external deposit.
- [ ] **External Submissions**: Do NOT auto-submit to arXiv, SSRN, or Zenodo without explicit author review and sign-off.
