* ECO 350 final paper: ONE do-file for everything (clear variable names, regions, uncentered check)
* Put the starting data file (1_STARTING_gravity_class_short_variable_names.dta) in the working folder. This file builds the final data file and runs regressions 1 to 4.
clear all
set more off
capture log close
log using "final_log.smcl", replace
use "1_STARTING_gravity_class_short_variable_names.dta", clear

* ---------- 1. clearer variable names (origin = _orig, destination = _dest) ----------
rename (flow lflow dist ldist) (movers ln_movers_plus1 dist_miles ln_dist)
rename (pop_o pop_d lpop_o lpop_d) (pop_orig pop_dest ln_pop_orig ln_pop_dest)
rename (inc_o inc_d linc_o linc_d) (real_income_pc_orig real_income_pc_dest ln_real_income_pc_orig ln_real_income_pc_dest)
rename (unemp_o unemp_d) (unemploy_rate_orig unemploy_rate_dest)
rename (ice_o ice_d icec_o icec_d) (ice_arrest_rate_orig ice_arrest_rate_dest ice_arrest_rate_centered_orig ice_arrest_rate_centered_dest)
rename (fbsh_o fbsh_d) (fb_share_centered_orig fb_share_centered_dest)
rename (icefb_o icefb_d) (ice_x_fb_share_orig ice_x_fb_share_dest)
rename (ba_o ba_d) (bach_share_orig bach_share_dest)
rename (rent_o rent_d lrent_o lrent_d) (median_rent_orig median_rent_dest ln_median_rent_orig ln_median_rent_dest)
rename (lep_o lep_d) (limited_english_share_orig limited_english_share_dest)

label var movers "People who moved from origin to destination, 2024"
label var ln_movers_plus1 "ln(movers + 1)"
label var ln_pop_orig "ln population, origin"
label var ln_pop_dest "ln population, destination"
label var ln_dist "ln distance (miles)"
label var ln_real_income_pc_orig "ln real income per capita, origin"
label var ln_real_income_pc_dest "ln real income per capita, destination"
label var unemploy_rate_orig "Unemployment rate, origin"
label var unemploy_rate_dest "Unemployment rate, destination"
label var ice_arrest_rate_orig "ICE arrests per 1,000 foreign-born, origin"
label var ice_arrest_rate_dest "ICE arrests per 1,000 foreign-born, destination"
label var fb_share_centered_orig "Foreign-born share, centered, origin"
label var fb_share_centered_dest "Foreign-born share, centered, destination"
label var ice_x_fb_share_orig "ICE x Share, origin"
label var ice_x_fb_share_dest "ICE x Share, destination"
label var bach_share_orig "Share age 25+ with a bachelor's degree, origin"
label var bach_share_dest "Share age 25+ with a bachelor's degree, destination"
label var ln_median_rent_orig "ln median gross rent, origin"
label var ln_median_rent_dest "ln median gross rent, destination"
label var limited_english_share_orig "Share age 5+ limited English, origin"
label var limited_english_share_dest "Share age 5+ limited English, destination"

* ---------- 2. Census region dummies (Northeast is the base group) ----------
gen byte midwest_orig = inlist(orig,"Illinois","Indiana","Michigan","Ohio","Wisconsin","Iowa") | inlist(orig,"Kansas","Minnesota","Missouri","Nebraska","North Dakota","South Dakota")
gen byte south_orig = inlist(orig,"Delaware","Florida","Georgia","Maryland","North Carolina","South Carolina","Virginia","West Virginia") | inlist(orig,"Alabama","Kentucky","Mississippi","Tennessee","Arkansas","Louisiana","Oklahoma","Texas")
gen byte west_orig = inlist(orig,"Arizona","Colorado","Idaho","Montana","Nevada","New Mexico") | inlist(orig,"Utah","Wyoming","California","Oregon","Washington")
gen byte midwest_dest = inlist(dest,"Illinois","Indiana","Michigan","Ohio","Wisconsin","Iowa") | inlist(dest,"Kansas","Minnesota","Missouri","Nebraska","North Dakota","South Dakota")
gen byte south_dest = inlist(dest,"Delaware","Florida","Georgia","Maryland","North Carolina","South Carolina","Virginia","West Virginia") | inlist(dest,"Alabama","Kentucky","Mississippi","Tennessee","Arkansas","Louisiana","Oklahoma","Texas")
gen byte west_dest = inlist(dest,"Arizona","Colorado","Idaho","Montana","Nevada","New Mexico") | inlist(dest,"Utah","Wyoming","California","Oregon","Washington")
label var midwest_orig "Midwest, origin"
label var south_orig "South, origin"
label var west_orig "West, origin"
label var midwest_dest "Midwest, destination"
label var south_dest "South, destination"
label var west_dest "West, destination"
tab orig if midwest_orig==0 & south_orig==0 & west_orig==0   // should list the 9 Northeast states only

* ---------- 3. uncentered share and interaction (for the centering check, comment 12) ----------
* the 48-state mean foreign-born share is 0.112 (rounded to 3 decimals), so the uncentered share is the centered share plus 0.112
gen fb_share_orig = fb_share_centered_orig + 0.112
gen fb_share_dest = fb_share_centered_dest + 0.112
gen ice_x_fb_share_uncentered_orig = ice_arrest_rate_orig*fb_share_orig
gen ice_x_fb_share_uncentered_dest = ice_arrest_rate_dest*fb_share_dest
label var fb_share_orig "Foreign-born share, not centered, origin"
label var fb_share_dest "Foreign-born share, not centered, destination"
label var ice_x_fb_share_uncentered_orig "ICE x Share, not centered, origin"
label var ice_x_fb_share_uncentered_dest "ICE x Share, not centered, destination"

save "2_FINAL_gravity_migration_clear_names_region_dummies_uncentered.dta", replace

describe
summarize
correlate ln_pop_orig ln_pop_dest ln_dist ln_real_income_pc_orig ln_real_income_pc_dest unemploy_rate_orig unemploy_rate_dest ice_arrest_rate_orig ice_arrest_rate_dest fb_share_centered_orig fb_share_centered_dest ice_x_fb_share_orig ice_x_fb_share_dest bach_share_orig bach_share_dest ln_median_rent_orig ln_median_rent_dest limited_english_share_orig limited_english_share_dest

* ---------- 4. summary statistics tables ----------
outreg2 using fp_sumstat.doc, replace sum(log) keep(ln_movers_plus1 ln_dist ln_pop_orig ln_pop_dest ln_real_income_pc_orig ln_real_income_pc_dest unemploy_rate_orig unemploy_rate_dest ice_arrest_rate_orig ice_arrest_rate_dest fb_share_centered_orig fb_share_centered_dest ice_x_fb_share_orig ice_x_fb_share_dest bach_share_orig bach_share_dest ln_median_rent_orig ln_median_rent_dest limited_english_share_orig limited_english_share_dest) eqkeep(N mean sd min max)
dtable ln_movers_plus1 ln_dist ln_pop_dest ln_real_income_pc_dest unemploy_rate_dest ice_arrest_rate_dest fb_share_centered_dest ice_x_fb_share_dest bach_share_dest ln_median_rent_dest limited_english_share_dest, continuous(ln_movers_plus1 ln_dist ln_pop_dest ln_real_income_pc_dest unemploy_rate_dest ice_arrest_rate_dest fb_share_centered_dest ice_x_fb_share_dest bach_share_dest ln_median_rent_dest limited_english_share_dest, statistics(mean sd min max)) title(Descriptive Statistics, 2,043 State Pairs) nformat(%9.3f mean sd min max) note(Mean (Standard Deviation) Min Max) export(fp_dtable.docx, replace)

* ---------- 5. regressions 1 to 4 (Table 3) ----------
global main ln_pop_orig ln_pop_dest ln_dist ln_real_income_pc_orig ln_real_income_pc_dest unemploy_rate_orig unemploy_rate_dest ice_arrest_rate_orig ice_arrest_rate_dest fb_share_centered_orig fb_share_centered_dest ice_x_fb_share_orig ice_x_fb_share_dest
global marg bach_share_orig bach_share_dest ln_median_rent_orig ln_median_rent_dest limited_english_share_orig limited_english_share_dest
global regs midwest_orig south_orig west_orig midwest_dest south_dest west_dest

regress ln_movers_plus1 $main
outreg2 using fp_table, replace word 10pct adjr2 addstat(F test, e(F))
regress ln_movers_plus1 $main $marg
outreg2 using fp_table, word 10pct adjr2 addstat(F test, e(F))

test bach_share_orig bach_share_dest ln_median_rent_orig ln_median_rent_dest limited_english_share_orig limited_english_share_dest
test bach_share_orig bach_share_dest
test ln_median_rent_orig ln_median_rent_dest
test limited_english_share_orig limited_english_share_dest
test ice_x_fb_share_dest
test ice_arrest_rate_orig ice_x_fb_share_orig

regress ln_movers_plus1 ln_pop_orig ln_pop_dest ln_dist ln_real_income_pc_orig ln_real_income_pc_dest unemploy_rate_orig unemploy_rate_dest ice_arrest_rate_orig ice_arrest_rate_dest fb_share_centered_orig fb_share_centered_dest ice_x_fb_share_dest $marg
outreg2 using fp_table, word 10pct adjr2 addstat(F test, e(F))

regress ln_movers_plus1 $main $marg
estat ovtest
estat hettest
estat imtest, white

regress ln_movers_plus1 $main $marg, robust
outreg2 using fp_table, word 10pct adjr2 addstat(F test, e(F))

* ---------- 6. regressions 5 to 8 (region dummies, p > 0.5 rule, robust SE) are in 2_Do_Regressions_5_to_8_and_Tests_Final_Model.do ----------
* They run on the final data file (2_FINAL_gravity_migration_clear_names_region_dummies_uncentered.dta), which this file creates. Run this file first, then 2_Do_Regressions_5_to_8_and_Tests_Final_Model.do.

* ---------- 7. regression 2 without centering (comment 12) ----------
regress ln_movers_plus1 ln_pop_orig ln_pop_dest ln_dist ln_real_income_pc_orig ln_real_income_pc_dest unemploy_rate_orig unemploy_rate_dest ice_arrest_rate_orig ice_arrest_rate_dest fb_share_orig fb_share_dest ice_x_fb_share_uncentered_orig ice_x_fb_share_uncentered_dest $marg
outreg2 using fp_table_uncentered, replace word 10pct adjr2 addstat(F test, e(F))

log close
translate "final_log.smcl" "final_log.pdf", replace
