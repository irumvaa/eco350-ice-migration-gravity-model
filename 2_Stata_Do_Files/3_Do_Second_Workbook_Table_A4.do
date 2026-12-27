* 3_Do_Second_Workbook_Table_A4.do: the same kind of model on the group workbook (appendix table).
* The workbook must be in Stata's working folder. Type  pwd  to see the folder and  dir *.xlsx  to see the exact file name.
* If the name or folder is different, change the next line to the full path, for example "C:/Users/yourname/Downloads/file.xlsx".
clear all
set more off
capture log close
log using "final_groupdata_log.smcl", replace

local f "5_INPUT_second_workbook_Table_A4_noncitizen_model.xlsx"
confirm file "`f'"

* 48-state means for centering, from the states sheet
import excel using "`f'", sheet("states") firstrow clear
summarize Enf
local mE = r(mean)
summarize FB_pct
local mF = r(mean)

import excel using "`f'", sheet("data") firstrow clear
foreach s in o d {
    gen Enf_`s'_c   = Enf_`s' - `mE'
    gen FB_`s'_c    = FBpct_`s' - `mF'
    gen EnfFB_`s'_c = Enf_`s'_c * FB_`s'_c
}

* BA and limited English are not in the group workbook, so they are not in this model.
regress ln_Migrants ln_Pop_o ln_Pop_d ln_Dist Unemp_o Unemp_d ln_Income_o ln_Income_d Enf_o_c Enf_d_c FB_o_c FB_d_c EnfFB_o_c EnfFB_d_c ln_Rent_o ln_Rent_d MW_o South_o West_o MW_d South_d West_d
outreg2 using fp_table_groupdata, replace word 10pct adjr2 addstat(F test, e(F))
regress ln_Migrants ln_Pop_o ln_Pop_d ln_Dist Unemp_o Unemp_d ln_Income_o ln_Income_d Enf_o_c Enf_d_c FB_o_c FB_d_c EnfFB_o_c EnfFB_d_c ln_Rent_o ln_Rent_d MW_o South_o West_o MW_d South_d West_d, robust
outreg2 using fp_table_groupdata, word 10pct adjr2 addstat(F test, e(F))

log close
translate "final_groupdata_log.smcl" "final_groupdata_log.pdf", replace
