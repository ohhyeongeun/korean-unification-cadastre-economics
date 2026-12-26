# Cadastral Integration & Property-Rights Transition in Korean Unification

**남북한 통일 시 지적학·소유권 통합 및 재산권 전환 경제학**

Author: **Hyeon-Geun Oh (오현근)**, Department of Land Management, College of Humanities and Social Sciences, Cheongju University, Cheongju, Republic of Korea · ORCID: [https://orcid.org/0009-0007-6327-2520](https://orcid.org/0009-0007-6327-2520)

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25415166.svg)](https://doi.org/10.5281/zenodo.25415166)
[![Paper License: CC BY 4.0](https://img.shields.io/badge/Paper-CC%20BY%204.0-lightgrey.svg)](LICENSE)
[![Code License: MIT](https://img.shields.io/badge/Code-MIT-blue.svg)](LICENSE)

An original academic working paper, **Lean 4 formalization**, and **Python verification & simulation suite** extending the companion repository [`ohhyeongeun/post-labor-asi-political-economy`](https://github.com/ohhyeongeun/post-labor-asi-political-economy).

## 한국어 요약 (Korean Summary)

본 연구는 남북한 통일 시나리오에서 발생하는 **지적공부 통합(cadastral harmonization)**과 **재산권 전환(property-rights transition)**의 경제학적·법제도적·측지학적 문제를 통합적으로 분석하고, 이를 **Lean 4 형식 검증**과 **Python 시뮬레이션**으로 뒷받침합니다.

1. **남북 토지행정 비교**: 1910년대 일제강점기 토지조사사업을 공통 기원으로, 남한의 *Torrens*형·ISO 19152 LADM 호환 지적공부 및 「지적재조사에 관한 특별법」체계와 북한의 1946년 3월 5일 토지개혁·협동소유 및 1990년대 이후 비공식 시장화(사용권·주거권)를 구조적으로 비교합니다.
2. **비교 전환 사례**: 독일 통일 과정의 신탁청(Treuhandanstalt), *원물반환 우선 원칙(Rückgabe vor Entschädigung)*, *재산법(Vermögensgesetz)* 및 *보상법(EALG)*의 소송·투자지연 비용과 동유럽의 농지 반환/사유화 교훈을 검토합니다.
3. **기술적 지적 통합**: 북한의 Pulkovo 1942(Krassovsky 1940) 계열 측지좌표와 남한의 KGD2002(ITRF2000/GRS80) 간 7-매개변수 헬머트(Bursa-Wolf) 변환, AI/위성/UAV·LiDAR 기반 필지 경계 복원, 그리고 ISO 19152 LADM(2024 개정판)을 활용한 중첩 청구권(과거 소유권·선의의 점유권·협동농장 지분) 모델링을 제시합니다.
4. **경제·게임이론 모형 및 형식 검증**: 역사적 정의 가중치($J_{\mathrm{hist}}$), 반공유재(anticommons) 소송 지연 손실, FDI/자본 노후화 비용 간의 최적 선택 조건을 도출하고, 헨리 조지 정리 기반 토지가치환수(LVC)·공동체토지신탁(CLT) 재정 균형과 농촌 협동농장 전환 시 형평성(Gini) 대 효율성 상충관계를 분석합니다.

## Repository Structure

```text
korean-unification-cadastre-economics/
├── Formalization/
│   └── UnificationCadastre.lean   # Pure core Lean 4 proofs (11 theorems)
├── lakefile.lean                  # Minimal Lean 4 / Lake package file
├── paper/
│   ├── paper.tex                  # Academic working paper (LaTeX source)
│   └── references.bib             # 25 verified real references (DOIs/ISBNs/URLs)
├── PAPER.md                       # Readable Markdown edition of the paper
├── simulations/
│   ├── verify_model.py            # Numerical model, pytest suite & figure generator
│   └── figures/                   # Generated PNG/PDF figures (gitignored)
├── submission/
│   └── PREPRINT_CHECKLIST.md      # Pre-deposit verification checklist
├── LICENSE                        # MIT (code/Lean) + CC BY 4.0 (paper text)
└── README.md
```

## Build, Verification & Status Notes

> **Verification**: the Lean file was compiled with Lean 4.37.1 on 26 December 2026 (exit code 0, no `sorry`, no added axiom), and `pytest simulations/verify_model.py` passed 7 of 7 tests on the same day.

### 1. Lean 4 Formalization Check
```bash
lake build
```
`Formalization/UnificationCadastre.lean` uses pure core Lean 4 (zero external Mathlib dependency) and proves 11 structural theorems covering:
- Non-overlap, injectivity, and surjectivity of harmonized parcel partitions
- Reflexivity, transitivity, antisymmetry, and totality of ISO 19152 LADM claim-priority ordering
- Restitution-vs-compensation welfare dominance thresholds under litigation delay
- Henry George LVC fiscal sufficiency and monotonicity

### 2. Python Simulation & Pytest Suite
```bash
pytest simulations/verify_model.py -v
python3 simulations/verify_model.py
```
Outputs publication-ready figures into `simulations/figures/` (`fig1_regime_frontier.png`, `fig2_lvc_sustainability.png`).

### 3. LaTeX Build & arXiv/Overleaf Packaging
```bash
cd paper
pdflatex paper.tex
bibtex paper
pdflatex paper.tex
pdflatex paper.tex
```
For **arXiv / Overleaf**, upload `paper/paper.tex`, `paper/references.bib`, and (optionally) the generated `simulations/figures/*.png` files.

## How to Cite

> Oh, H.-G. (2026). *Cadastral Integration & Property-Rights Transition in Korean Unification: An Institutional, Geodetic, and Formal Economic Analysis* (Version v0.1.1). Zenodo. https://doi.org/10.5281/zenodo.25415166

```bibtex
@software{oh2026unificationcadastre,
  author       = {Oh, Hyeon-Geun},
  title        = {Cadastral Integration \& Property-Rights Transition in Korean Unification: An Institutional, Geodetic, and Formal Economic Analysis},
  year         = {2026},
  version      = {v0.1.1},
  publisher    = {Zenodo},
  doi          = {10.5281/zenodo.25415166},
  url          = {https://doi.org/10.5281/zenodo.25415166}
}
```

## License

- **Code, simulations, and Lean 4 formalization**: [MIT License](LICENSE).
- **Working paper text (`PAPER.md`, `paper/paper.tex`)**: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

## Companion Paper

- Hyeon-Geun Oh (2026), *Post-Labor ASI Political Economy*: [`ohhyeongeun/post-labor-asi-political-economy`](https://github.com/ohhyeongeun/post-labor-asi-political-economy)


## AI-Assistance Disclosure

Portions of literature verification, drafting, LaTeX formatting, Lean 4 encoding, and Python verification scripts received AI research assistance; the human author remains fully responsible for all claims, citations, proofs, and interpretations. The Lean file was compiled with Lean 4.37.1 on 26 December 2026 (exit code 0).

---

**중국어판 / 中文译本:** [PDF](paper/paper.zh.pdf) · [LaTeX](paper/paper.zh.tex) — 내용이 다르면 영어판을 따릅니다. 内容如有出入，以英文版为准。
