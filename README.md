# ICE Arrests and Interstate Migration: A Gravity Model, 2024

Final paper for ECO 350 (Econometrics), Berea College, Fall 2026. Author: Alain Irumva.

The paper asks whether people move away from, or toward, states with more immigration enforcement. It uses a gravity model of moves between the 48 contiguous U.S. states in 2024. Enforcement is measured as ICE arrests per 1,000 foreign-born residents, and it is interacted with each state's foreign-born share.

## Main results

- Sample: 2,043 ordered state pairs. The Census suppressed 213 of the 2,256 possible pairs, and 197 of the remaining pairs have zero moves.
- Model: OLS on ln(moves + 1). The best equation is regression 7 (adjusted R-squared 0.639), and regression 8 repeats it with robust standard errors.
- The destination interaction is positive (1.275), which is the opposite sign to the hypothesis.
- Destination ICE is positive (0.064, robust p = 0.020). Origin ICE is not significant.
- The RESET test rejects the specification, and the standard errors are probably still too small. All results are associations in one year, not causal effects.

## Folder guide

| Folder | What is in it |
|---|---|
| `paper/` | The final paper, corrected copy with an abstract. |
| `1_Stata_Log_Files/` | Stata logs (.smcl) and PDF copies for each stage of the analysis. |
| `3_Stata_Data_Files/` | Starting data, final data, final data plus regional price parities, and the regional price parity input file. |
| `4_Outreg_Tables_Used_in_Paper/` | The tables exported from Stata that appear in the paper. |

## Code

The do-files are not included in this repository. The Stata logs in `1_Stata_Log_Files/` show every command and result behind the paper.

## Data sources

The source tables are not stored here. The data come from Census state-to-state migration flows (2024 ACS 1-year), Census state of residence by place of birth, Deportation Data Project ICE arrests, BEA real per capita personal income and regional price parities, BLS state unemployment rates, Census median gross rent, education and English proficiency tables, and Census centers of population. The `.dta` files in `3_Stata_Data_Files/` hold the combined data that the analysis uses.

## Notes

- The data set was built together with classmates. The regressions, tables, literature review and paper are my own work.
- Stata is needed to open the `.dta` files. The `.smcl` logs open in Stata's viewer, and the PDF copies open anywhere.
