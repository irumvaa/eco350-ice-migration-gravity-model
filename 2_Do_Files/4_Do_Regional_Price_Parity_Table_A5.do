* ECO 350 final paper: add the Regional Price Parity (RPP) to the data and test it in regression 7.
* Put these two files in the working folder: 2_FINAL_gravity_migration_clear_names_region_dummies_uncentered.dta and 4_INPUT_rpp_state_2024_regional_price_parity_by_state.dta
* orig and dest in the final data file must be the state names (for example Alabama).
* The final data file is not changed. The new data are saved as 3_FINAL_plus_RPP_gravity_migration_rpp_regional_price_parity.dta.
clear all
set more off
capture log close

* If the final data file is not in the folder, build it first with 1_Do_Starting_to_Final_Data_and_Regressions_1_to_4.do (same folder).
capture confirm file "2_FINAL_gravity_migration_clear_names_region_dummies_uncentered.dta"
if _rc != 0 do "1_Do_Starting_to_Final_Data_and_Regressions_1_to_4.do"

log using "rpp_log.smcl", replace

* ---------- 1. Add RPP for the origin state and for the destination state ----------
* Run this whole file with:  do "4_Do_Regional_Price_Parity_Table_A5.do"   (do not run selected lines only)
* It makes two small helper files in the folder (rpp_orig_help.dta and rpp_dest_help.dta) and deletes them at the end.
use "4_INPUT_rpp_state_2024_regional_price_parity_by_state.dta", clear
rename state orig
rename rpp rpp_orig
rename ln_rpp ln_rpp_orig
save rpp_orig_help.dta, replace

use "4_INPUT_rpp_state_2024_regional_price_parity_by_state.dta", clear
rename state dest
rename rpp rpp_dest
rename ln_rpp ln_rpp_dest
save rpp_dest_help.dta, replace

use "2_FINAL_gravity_migration_clear_names_region_dummies_uncentered.dta", clear
merge m:1 orig using rpp_orig_help.dta, keep(master match) generate(merge_o)
assert merge_o == 3
merge m:1 dest using rpp_dest_help.dta, keep(master match) generate(merge_d)
assert merge_d == 3
drop merge_o merge_d
erase rpp_orig_help.dta
erase rpp_dest_help.dta

label variable rpp_orig "RPP 2024 (US = 100), origin"
label variable rpp_dest "RPP 2024 (US = 100), destination"
label variable ln_rpp_orig "ln(rpp_orig)"
label variable ln_rpp_dest "ln(rpp_dest)"
save "3_FINAL_plus_RPP_gravity_migration_rpp_regional_price_parity.dta", replace

* Check: 2,043 observations, no missing RPP
count
summarize rpp_orig rpp_dest ln_rpp_orig ln_rpp_dest
correlate ln_rpp_orig ln_median_rent_orig ln_real_income_pc_orig
correlate ln_rpp_dest ln_median_rent_dest ln_real_income_pc_dest

* ---------- 2. Regression 7, and regression 7 with RPP ----------
global main ln_pop_orig ln_pop_dest ln_dist ln_real_income_pc_orig ln_real_income_pc_dest unemploy_rate_orig unemploy_rate_dest ice_arrest_rate_orig ice_arrest_rate_dest fb_share_centered_orig fb_share_centered_dest ice_x_fb_share_orig ice_x_fb_share_dest
global marg7 bach_share_orig ln_median_rent_orig ln_median_rent_dest limited_english_share_dest
global regs midwest_orig south_orig west_orig midwest_dest south_dest west_dest

* Regression 7 (best equation). The numbers should match Table 4 in the paper (adjusted R-squared 0.6389).
regress ln_movers_plus1 $main $marg7 $regs
estimates store r7
* Safety check: stops with an error if this is not the paper's regression 7
assert abs(e(r2_a) - 0.6389) < 0.0005
display "Check passed: regression 7 adjusted R-squared = " %6.4f e(r2_a)
outreg2 using fp_table_rpp, replace word 10pct adjr2 addstat(F test, e(F))

* Regression 7 plus ln RPP at both ends
regress ln_movers_plus1 $main $marg7 $regs ln_rpp_orig ln_rpp_dest
estimates store r7_rpp
outreg2 using fp_table_rpp, word 10pct adjr2 addstat(F test, e(F))
test ln_rpp_orig ln_rpp_dest
estat vif

* Regression 7 plus ln RPP, with rent taken out (RPP and rent are highly correlated)
regress ln_movers_plus1 $main bach_share_orig limited_english_share_dest $regs ln_rpp_orig ln_rpp_dest
estimates store r7_rpp_norent
outreg2 using fp_table_rpp, word 10pct adjr2 addstat(F test, e(F))

* ---------- 3. Same models with robust standard errors ----------
regress ln_movers_plus1 $main $marg7 $regs ln_rpp_orig ln_rpp_dest, robust
estimates store r7_rpp_rob
outreg2 using fp_table_rpp, word 10pct adjr2 addstat(F test, e(F))
test ln_rpp_orig ln_rpp_dest
display "one-sided p (robust), H1 destination interaction < 0: " 1-ttail(e(df_r), _b[ice_x_fb_share_dest]/_se[ice_x_fb_share_dest])

* ---------- 4. What changed: the key coefficients side by side ----------
estimates table r7 r7_rpp r7_rpp_norent, keep(ice_arrest_rate_orig ice_arrest_rate_dest ice_x_fb_share_orig ice_x_fb_share_dest ln_real_income_pc_orig ln_real_income_pc_dest ln_median_rent_orig ln_median_rent_dest ln_rpp_orig ln_rpp_dest) b(%9.3f) se(%9.3f) stats(N r2_a)

log close
translate "rpp_log.smcl" "rpp_log.pdf", replace
