# Beamforming for NOMA under similar channel conditions

> Á. Pendás-Recondo, R. González Ayestarán and J. A. López-Fernández, “Beamforming for NOMA Under Similar Channel Conditions Including Near-Field Formulation,” *IEEE Access*, vol. 11, pp. 71250–71259, 2023. DOI [10.1109/ACCESS.2023.3293489](https://doi.org/10.1109/ACCESS.2023.3293489).

MATLAB code for Figures 2–7 and Tables 1–4. The six figures closely follow the published plots. The main difference is the **sum-rate comparison in Table 2**, explained [below](#table-2-sum-rate-comparison). The proposed solution in that table agrees with the paper.

## A little bit of Context
This paper was published in 2023. In 2026, and with a little (much) help from Codex, I got back to the code to make it into something presentable. Along the way, I identified a bug when reproducing Table II, which is explained below. In short, it slightly affects the comparison (for that scenario) between optimizing the sum and the geometric mean of the rates, but the comparisons between NOMA and TDMA, the main contribution and focus of the paper, remain unchanged.


## Run

Open this folder in MATLAB with Optimization Toolbox installed. Tested with MATLAB R2025b.

```matlab
reproduce                  % All figures, tables and scenario files
reproduce(5)               % One figure, numbered 2 to 7
S = reproduce("tables");   % Both scenarios without plotting
```

The commands recompute the selected outputs in [results](results/). No input files or random samples are required. The figures are available as vector PDFs and PNGs. The CSVs retain more digits than the printed tables.

## Model and implementation

[reproduce.m](reproduce.m) sets the Section IV parameters. The 12 × 12 isotropic array lies in the XY plane with spacing 0.63λ. Coordinates below are in wavelengths. The total power is 0 dBm, both noise powers are −70 dBm and each element is limited to 3/144 of the total power.

| Scenario | User 1 | User 2 | Saved solution |
|---|---|---|---|
| 1 | (8, 0, 16) | (−40, 0, 72) | [Scenario1.mat](results/Scenario1.mat) |
| 2 | (16, 0, 32) | (−12, 0, 40) | [Scenario2.mat](results/Scenario2.mat) |

[channel.m](channel.m) evaluates the spherical and plane-wave models in (7) and (8). Each row of H is one user's channel. The common beam w gives the two effective gains `abs(H*w).^2`. [rates.m](rates.m) implements (5), (10) and (14), including the **squared** residual amplitude β².

[design.m](design.m) uses `fmincon` with SQP. The proposed method starts with the conjugate matched beam for user 1 and a = p₂/p₁ = 100. It maximizes R₁R₂, equivalent to maximizing the reported geometric mean R = √(R₁R₂). The optimizer uses log(a) for numerical scaling. The sum-rate comparison also checks a second start at the upper limit. BF 1 fixes the beam and optimizes only a. TDMA uses one optimized beam with equal time slots.

To explore another receiver location without overwriting the results, for example,

```matlab
load('results/Scenario2.mat','c','s')
rx = s.rx;
rx(2,:) = [-14 0 42];
H = channel(c.tx,rx);
q = design(H,c,0.01,"product");
disp([q.rates q.goal q.a])
```

Each scenario file contains the configuration `c` and solution `s`. For example, `s.prop.w` holds the complex weights, `s.noma` contains the three β cases and `s.points` gives the gains in the order NB, proposed, FF and upper bound. [drawFigure.m](drawFigure.m) can redraw a figure from these variables, e.g. `drawFigure(5,s,c)` for scenario 2.

## Figures

| Figure | What is reproduced |
|---|---|
| [2](results/Fig2.pdf) | Scenario 1, proposed NOMA beam. The XZ and YZ contours follow the published main lobes and side lobes. |
| [3](results/Fig3.pdf) | Scenario 1, both rate curves and four operating points per user. The proposed and FF markers nearly coincide for user 2. |
| [4](results/Fig4.pdf) | Scenario 2, proposed NOMA beam. The main lobe toward user 1 and the weaker lobe toward user 2 agree with the paper. |
| [5](results/Fig5.pdf) | Scenario 2, both rate curves and all four markers per user. The plotted gains agree with the scale of the published figure. |
| [6](results/Fig6.pdf) | Scenario 2, equal-slot TDMA. Both main lobes and the YZ cut agree with the paper. |
| [7](results/Fig7.pdf) | Scenario 2 with β = 0.001, 0.01 and 0.1. All three optimizations return a = 100. The user 2 curves overlap because (5) has no explicit β term for that user. The markers move with the optimized beam. |

In Figures 2, 4 and 6, the contours show 10 log₁₀(g/g_NB) in dB on a 0.25λ grid. The green and red diamonds mark users 1 and 2, projected onto the displayed plane. Fine contours near nulls depend on grid spacing. In Figures 3 and 5, the FF beam is designed with (8) and evaluated in the physical channel (7). The upper bound is individual to each user.

**Reading the numbers alongside the plots.** In scenario 2, (7) gives channel norms 0.0266 and 0.0228. The exponents in Section IV-B are one decade smaller. Squaring the computed norms gives the upper bounds plotted in Figure 5. The single element at the origin gives R₁ = 0.573 bps/Hz, hence R₁/R₁,NB ≈ 9.27 versus 10.526 in the text. The large improvement remains visible.

The NF/FF ratios 1.114 and 1.048 reported alongside Figures 3 and 5 correspond to the **product** R₁R₂. Taking the square root gives **1.055 and 1.023** for the geometric mean R defined in (11). The individual rate curves are unaffected.

## Tables

- [Table 1](results/Table1.csv) reproduces the three rate comparisons within 0.01 bps/Hz. The sum-rate gains differ slightly.
- [Table 2](results/Table2.csv) reproduces the proposed and BF 1 rates within 0.01 bps/Hz. The sum-rate row is discussed below.
- [Table 3](results/Table3.csv) reproduces the geometric means to the printed precision. At β = 0.001, the individual rates are 7.716 and 6.263 versus 7.69 and 6.28 in the paper. Both pairs give R ≈ 6.95.
- [Table 4](results/Table4.csv) reproduces the TDMA and NOMA rates within 0.01 bps/Hz.

### Table 2 sum-rate comparison

**What changes in Section IV-B?** In scenario 2, the published sum-rate solution strongly favors user 2. In the reproduction, maximizing the sum and maximizing the geometric mean give nearly the same rate balance. Both select the minimum power ratio, a = 100. The paper's conclusion that sum-rate maximization drives a to its upper limit and severely penalizes user 1 does not hold for this scenario.

| Scenario 2 | R | R₁ | R₂ | g₁ | g₂ | a |
|---|---:|---:|---:|---:|---:|---:|
| Paper, S. Max. | 1.77 | 0.27 | 11.55 | 1.68e−4 | 5.20e−4 | ≈7090 |
| Reproduction, S. Max. | 5.871 | 5.297 | 6.507 | 6.275e−4 | 9.037e−5 | 100 |
| Reproduction, proposed | 5.872 | 5.309 | 6.494 | 6.363e−4 | 8.269e−5 | 100 |

R is the geometric mean in every row, including S. Max. Switching from the proposed method to sum-rate maximization reduces R₁ by 0.012 and increases R₂ by 0.013 bps/Hz. The proposed method still achieves a slightly higher geometric mean, but the difference is less than 0.001 bps/Hz. The comparison with BF 1 in Table 2 and the NOMA versus TDMA comparisons in Tables 3 and 4 remain unchanged.

#### Why the published gains are inconsistent

The published gains cannot occur together under (11). Let U contain the two unit-normalized channel rows. For any feasible beam, the sum of the normalized gains satisfies

`g₁/g₁,max + g₂/g₂,max = ‖Uw‖² ≤ ‖U‖₂² = 1 + |u₁u₂ᴴ|.`

The last equality follows from the largest eigenvalue of the two-by-two matrix UUᴴ. The published gains give **1.236**, above the **1.083** limit even before imposing per-element caps. This check is independent of SQP.

```matlab
load('results/Scenario2.mat','s')
U = s.H ./ vecnorm(s.H,2,2);
disp([sum([1.68e-4 5.20e-4]./s.gMax), norm(U,2)^2])
disp([sum(s.sumLow.rates), sum(s.sumHigh.rates)])
```

#### What explains the difference?

Equation (5) uses the same gain g₁ in the desired signal and the residual interference. In an earlier MATLAB implementation, the optimizer stored the power ratio a before the real and imaginary beam weights. The residual-interference term read those weights one position too early, treating a as part of the beam. This inflated the interference estimate and made improving user 1's rate appear to have little value.

Replaying that calculation reproduced a ≈ 7092 and R₂ ≈ 11.55 bps/Hz. Evaluating the resulting beam with (5) gave R₁ ≈ 0.010 bps/Hz, whereas Table 2 reports 0.27. **The indexing error explains only part of the row.** The origin of the remaining difference is unknown.

Initialization also matters because the problem is nonconvex. With (5) implemented consistently, starting SQP at the paper's a_min = 100 gives a sum of 11.804 bps/Hz. Starting at a_max/2, as in the earlier implementation, leads to a_max and a lower sum of 11.658 bps/Hz. The repository checks both endpoints as initial values and retains the higher sum. Both solutions are saved as `s.sumLow` and `s.sumHigh`.
