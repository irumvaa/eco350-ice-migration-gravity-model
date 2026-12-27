* ECO 350 final paper: regression 5 becomes the starting point, then the p > 0.5 rule and the tests.
* Run 1_Do_Starting_to_Final_Data_and_Regressions_1_to_4.do first (it creates the final data file). Keep 2_FINAL_gravity_migration_clear_names_region_dummies_uncentered.dta in the working folder.
* The group-workbook check is in a separate file, 3_Do_Second_Workbook_Table_A4.do.
clear all
set more off
capture log close
log using "final_reg5_log.smcl", replace
use "2_FINAL_gravity_migration_clear_names_region_dummies_uncentered.dta", clear

global main ln_pop_orig ln_pop_dest ln_dist ln_real_income_pc_orig ln_real_income_pc_dest unemploy_rate_orig unemploy_rate_dest ice_arrest_rate_orig ice_arrest_rate_dest fb_share_centered_orig fb_share_centered_dest ice_x_fb_share_orig ice_x_fb_share_dest
global marg bach_share_orig bach_share_dest ln_median_rent_orig ln_median_rent_dest limited_english_share_orig limited_english_share_dest
global regs midwest_orig south_orig west_orig midwest_dest south_dest west_dest

* ---------- 1. Regression 5 (regression 2 plus the six region dummies), the starting point ----------
regress ln_movers_plus1 $main $marg $regs
outreg2 using fp_table_final, replace word 10pct adjr2 addstat(F test, e(F))
test $regs
* Marginal variables with p > 0.5 in regression 5 (check the output): bach_share_dest and limited_english_share_orig
test bach_share_dest limited_english_share_orig

* ---------- 2. Omit one at a time, highest p-value first ----------
* Regression 6: drop bach_share_dest
regress ln_movers_plus1 $main bach_share_orig ln_median_rent_orig ln_median_rent_dest limited_english_share_orig limited_english_share_dest $regs
outreg2 using fp_table_final, word 10pct adjr2 addstat(F test, e(F))
test limited_english_share_orig

* Regression 7: also drop limited_english_share_orig. Check that no marginal variable has p > 0.5 now.
regress ln_movers_plus1 $main bach_share_orig ln_median_rent_orig ln_median_rent_dest limited_english_share_dest $regs
outreg2 using fp_table_final, word 10pct adjr2 addstat(F test, e(F))
test bach_share_orig ln_median_rent_orig ln_median_rent_dest limited_english_share_dest
test $regs
test ice_x_fb_share_dest
test ice_arrest_rate_orig ice_x_fb_share_orig
test ice_arrest_rate_dest ice_x_fb_share_dest
display "one-sided p, H1 destination interaction < 0: " 1-ttail(e(df_r), _b[ice_x_fb_share_dest]/_se[ice_x_fb_share_dest])

* ---------- 3. Tests on regression 7, then robust standard errors (regression 8) ----------
estat ovtest
estat hettest
estat imtest, white
regress ln_movers_plus1 $main bach_share_orig ln_median_rent_orig ln_median_rent_dest limited_english_share_dest $regs, robust
outreg2 using fp_table_final, word 10pct adjr2 addstat(F test, e(F))
display "one-sided p (robust), H1 destination interaction < 0: " 1-ttail(e(df_r), _b[ice_x_fb_share_dest]/_se[ice_x_fb_share_dest])

* For comparison only, not exported: regression 5 with robust standard errors
regress ln_movers_plus1 $main $marg $regs, robust

log close
translate "final_reg5_log.smcl" "final_reg5_log.pdf", replace
