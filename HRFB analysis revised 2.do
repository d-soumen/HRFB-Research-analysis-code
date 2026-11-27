clear all
set maxvar 10000
use "D:\BD_2022_DHS_09242024_90_219684\BDIR81DT\BDIR81FL.DTA"

gen wgt=v005/1000000
svyset [pw=wgt], psu(v021) strata(v023) singleunit(centered)



*** Indicators computed for currently married women ***
keep if v502==1

* Reference period: births in the last 5 years
gen period = 60
gen age = v008 - b3_01

* Use b19 if available (more precise child age in months)
scalar b19_included=1
capture confirm numeric variable b19_01, exact
if _rc>0 {
    scalar b19_included=0
}
if _rc==0 {
    summarize b19_01
    if r(sd)==0 | r(sd)==. {
        scalar b19_included=0
    }
}
if b19_included==1 {
    drop age
    gen age=b19_01
}

keep if age < period

*** (a) Maternal age AT THE TIME OF DELIVERY (most recent birth) ***
gen age_at_birth = int((b3_01 - v011)/12)
label var age_at_birth "Mother's age (years) at time of most recent childbirth"

*** Single risk criteria ***
gen young=0
gen old=0
gen soon=0
gen many=0

* (i) Mother's age < 18 at childbirth
replace young=1 if age_at_birth < 18 & age_at_birth!=.

* (ii) Mother's age > 34 at childbirth
replace old=1 if age_at_birth > 34 & age_at_birth!=.

* (iii) Birth interval < 24 months since preceding birth

replace soon=1 if b11_01<24 & b11_01!=.

* (iv) Birth order 4 or higher
replace many=1 if v201 > 3 & v201!=.

drop if v012<15 | v012>49

*** Outcome variable: High-Risk Fertility Behaviour (HRFB) ***
gen hrfb = 0
replace hrfb = 1 if (young==1 | old==1 | soon==1 | many==1)
label var hrfb "High-risk fertility behaviour (any of 4 conditions)"







** READING NEWSPAPERS (at least once a week)
cap drop news_once
recode v157 (2/3=1 "Yes") (else=0 "No"), gen(news_once)
label variable news_once "Reads a newspaper at least once a week?"
label values news_once news_once

//svy: tab v013 news_once, percent format(%4.1f) row

** WATCHES TV (at least once a week)
cap drop watch_tv
recode v159 (2/3=1 "Yes") (else=0 "No"), gen(watch_tv)
label variable watch_tv "Watches television at least once a week?"
label values watch_tv watch_tv

//svy: tab v013 watch_tv, percent format(%4.1f) row

** LISTENS TO THE RADIO (at least once a week)
cap drop listen_radio
recode v158 (2/3=1 "Yes") (else=0 "No"), gen(listen_radio)
label variable listen_radio "Listens to the radio at least once a week?"
label values listen_radio listen_radio

//svy: tab v013 listen_radio, percent format(%4.1f) row

***********************************************************

** ACCESSES ALL THREE MEDIA (at least once a week)

cap drop all_media
gen all_media = 0

foreach groupvar of varlist news_once watch_tv listen_radio {
	replace all_media=1 if (news_once==1 | watch_tv==1 | listen_radio==1)
}
*
label define all_media	0"No"  1"Yes"
label variable all_media "Accesses all three media at least once a week"
label values all_media all_media


cap label define yesno 0"No" 1"Yes"

*** Decision making ***

//Decides on own health
gen we_decide_health= v743a if v502==1
label values we_decide_health V743A
label var we_decide_health "Decides on own health care"

//Decides on household purchases
gen we_decide_hhpurch= v743b if v502==1
label values we_decide_hhpurch V743B
label var we_decide_hhpurch "Decides on large household purchases"

//Decides on visits
gen we_decide_visits= v743d if v502==1
label values we_decide_visits V743D
label var we_decide_visits "Decides on visits to family or relatives"

//Decides on own health either alone or jointly
gen we_decide_health_self= inlist(v743a,1,2) if v502==1
label values we_decide_health_self yesno
label var we_decide_health_self "Decides on own health care either alone or jointly with partner"

//Decides on household purchases either alone or jointly
gen we_decide_hhpurch_self= inlist(v743b,1,2) if v502==1
label values we_decide_hhpurch_self yesno
label var we_decide_hhpurch_self "Decides on large household purchases either alone or jointly with partner"

//Decides on visits either alone or jointly
gen we_decide_visits_self= inlist(v743d,1,2) if v502==1
label values we_decide_visits_self yesno
label var we_decide_visits_self "Decides on visits to family or relatives either alone or jointly with partner"

//Decides on all three: health, purchases, and visits  either alone or jointly with partner
gen we_decide_all= inlist(v743a,1,2) & inlist(v743b,1,2) & inlist(v743d,1,2) if v502==1
label values we_decide_all yesno
label var we_decide_all "Decides on all three: health, purchases, and visits  either alone or jointly with partner"

//Does not decide on any of the three decisions either alone or jointly with partner
gen we_decide_none= 0 if v502==1
replace we_decide_none=1 if (v743a!=1 & v743a!=2) & (v743b!=1 & v743b!=2) & (v743d!=1 & v743d!=2)& v502==1
label values we_decide_none yesno
label var we_decide_none "Does not decide on any of the three decisions either alone or jointly with partner"

*** Justification of violence ***

//Justify violence - burned food
gen we_dvjustify_burn= v744e==1
label values we_dvjustify_burn yesno
label var we_dvjustify_burn "Agree that husband is justified in hitting or beating his wife if she burns food"

//Justify violence - argues
gen we_dvjustify_argue= v744c==1
label values we_dvjustify_argue yesno
label var we_dvjustify_argue "Agree that husband is justified in hitting or beating his wife if she argues with him"

//Justify violence - goes out without saying
gen we_dvjustify_goout= v744a==1
label values we_dvjustify_goout yesno
label var we_dvjustify_goout "Agree that husband is justified in hitting or beating his wife if she goes out without telling him"

//Justify violence - neglects children 
gen we_dvjustify_neglect= v744b==1
label values we_dvjustify_neglect yesno
label var we_dvjustify_neglect "Agree that husband is justified in hitting or beating his wife if she neglects the children"

//Justify violence - no sex
gen we_dvjustify_refusesex= v744d==1
label values we_dvjustify_refusesex yesno
label var we_dvjustify_refusesex "Agree that husband is justified in hitting or beating his wife if she refuses to have sexual intercourse with him"

//Justify violence - at least one reason
gen we_dvjustify_onereas=0 
replace we_dvjustify_onereas=1 if v744a==1 | v744b==1 | v744c==1 | v744d==1 | v744e==1
label values we_dvjustify_onereas yesno
label var we_dvjustify_onereas "Agree that husband is justified in hitting or beating his wife for at least one of the reasons"

tab we_dvjustify_onereas
tab we_decide_none




 
	
cap label define yesno 0"no" 1"yes"
	
*** ANC visit indicators ***

//ANC by type of provider
** Note: Please check the final report for this indicator to determine the categories and adjust the code and label accordingly. 
// 	gen rh_anc_pv = 6 if m2a_1! = .
// 	replace rh_anc_pv 	= 4 	if m2f_1 == 1 | m2g_1 == 1 | m2h_1 == 1 | m2i_1 == 1 | m2j_1 == 1 | m2k_1 == 1 | m2l_1 == 1 | m2m_1 == 1
// 	replace rh_anc_pv 	= 3 	if m2c_1 == 1 | m2d_1 == 1 | m2e_1 == 1
// 	replace rh_anc_pv 	= 2 	if m2b_1 == 1
// 	replace rh_anc_pv 	= 1 	if m2a_1 == 1
// 	replace rh_anc_pv 	= 9 	if m2a_1 == 9
// 	replace rh_anc_pv	= .		if age>=period
//	
// 	label define rh_anc_pv ///
// 	1 "Doctor" 		///
// 	2 "Nurse/midwife"	///
// 	3 "Other health worker" ///
// 	4 "TBA/other/relative"		///
// 	9 "Missing" ///
// 	6 "No ANC" 
// 	label val rh_anc_pv rh_anc_pv
// 	label var rh_anc_pv "Person providing assistance during ANC"
	
//ANC by skilled provider
** Note: Please check the final report for this indicator to determine what provider is considered skilled.
// 	recode rh_anc_pv (1/2 = 1 "Skilled provider") (3/9 = 0 "Unskilled/no one") , gen(rh_anc_pvskill)
// 	replace rh_anc_pvskill = . if age>=period
// 	label var rh_anc_pvskill "Skilled assistance during ANC"	
	
//Number of ANC visits in 4 categories that match the table in the final report
	recode m14_1 (0=0 "none") (1=1) (2 3=2 "2-3") (4/90=3 "4+") (else=9 "don't know/missing"), gen(rh_anc_numvs)
	
	label var rh_anc_numvs "Number of ANC visits"
		
//4+ ANC visits  
	recode rh_anc_numvs (0 1 2 9=0 "no") (3=1 "yes"), gen(rh_anc_4vs)
	lab var rh_anc_4vs "Attended 4+ ANC visits"











//Age at first marriage:
gen age_marriage = .
replace age_marriage = 0 if v511 < 18
replace age_marriage = 1 if v511 >= 18 & v511 <= 24
replace age_marriage = 2 if v511 >= 25 & v511 != .
label define am_lbl 0 "Under 18" 1 "18-24" 2 "25+"
label values age_marriage am_lbl
label var age_marriage "Age at first marriage"




* Cluster-level mean of women's education
* Contextual effect beyond individual education
bysort v001: egen comm_edu = mean(v106)
recode comm_edu ///
    (0/1   = 0 "Low") ///
    (1/2   = 1 "Medium") ///
    (2/max = 2 "High") ///
    , gen(community_edu)
label var community_edu "Community education level"
svy: tab community_edu hrfb,row pearson



//Community wealth status
bysort v001: egen comm_wealth = mean(v190)
recode comm_wealth ///
    (0/2   = 0 "Low") ///
    (2/3   = 1 "Medium") ///
    (3/max = 2 "High") ///
    , gen(community_wealth)
label var community_wealth "Community wealth level"

svy:tab community_wealth hrfb,row pearson


//partener occupation:
gen husband_occupation = .

* Agricultural
replace husband_occupation = 1 if inlist(v704, 11,12,13,14,15)

* Non-agricultural
replace husband_occupation = 2 if inlist(v704, 16,21,22,23,31,41)

* Business
replace husband_occupation = 3 if inlist(v704, 51,52)

* Others
replace husband_occupation = 4 if inlist(v704, 0,61,62,96,99998)

label define occ_cat_lbl ///
    1 "Agricultural" ///
    2 "Non-agricultural" ///
    3 "Business" ///
    4 "Others"

label values husband_occupation occ_cat_lbl

tab husband_occupation

	
//Recode age variable:
recode v012 ///
(15/24=1 "15-24") ///
(25/34=2 "25-34") ///
(35/49=3 "35-49"), gen(age_cat_w)
label values age_cat_w age_cat_w

///Recode household size:
gen hhsize=.
replace hhsize=0 if v136<6 & v136!=.
replace hhsize=1 if v136>=6 & v136!=.
label define hhsize_lbl 0"Less then six" 1"Greater then or equal to six"
label values hhsize hhsize_lbl
label var hhsize "Household Size"

//Recode pregnancy loss:
gen hist_preg_loss=.
replace hist_preg_loss=0 if v245==0 & v245!=.
replace hist_preg_loss=1 if inlist(v245,1,2,3,4,5,6,7) & v245!=.
label define hpl 0"No pregnancy loss" 1 "Had pregnancy loss"
label values hist_preg_loss hpl
label var hist_preg_loss "History of Pregnancy Loss"



//Recode religion:
gen religion_cat=.
replace religion_cat=1 if v130==1 & v130!= .
replace religion_cat=0 if inlist(v130,2,3,4,96) & v130!=.
label define rlg 0"Non-muslim" 1 "Muslim"
label values religion_cat rlg
label var religion_cat "Religion categories"



cap drop contra_type
gen contra_type = .

* Not using
replace contra_type = 0 if v312==0

* Traditional methods
replace contra_type = 1 if inlist(v312, 8,9,10,12)

* Modern methods
replace contra_type = 2 if inlist(v312, ///
    1,2,3,4,5,6,7,11,13,14,15,16,17,18,19,20)

label define contra_lbl ///
    0 "Not using" ///
    1 "Traditional" ///
    2 "Modern"

label values contra_type contra_lbl
label var contra_type "Current contraceptive method type"



gen miss5 = missing(v701) + missing(v714 ) + missing(age_marriage) + missing(husband_occupation) + missing(contra_type)

* Included in final ML dataset
gen included = (miss5==0)
label define inc 0 "Excluded" 1 "Included"
label values included inc

//
stddiff i.v025, by(included)
stddiff i.v190, by(included)
stddiff i.v106, by(included)
stddiff i.v024, by(included)
stddiff i.religion_cat, by(included)
stddiff i.hhsize, by(included)
stddiff i.community_wealth, by(included)

//

svy: tab included v025, row
svy: tab included v190, row
svy: tab included v106, row
svy: tab included religion_cat, row
svy: tab included hhsize, row
svy: tab included community_wealth, row
svy: tab included v024, row



* ============================================================
* Program: for a given categorical variable, print
*   - weighted % of each category by included/excluded (svy: tab)
*   - a category-specific ASD (dichotomized dummy vs all other categories)
* ============================================================
capture program drop catbalance
program define catbalance
    syntax varname(numeric)
    local v `varlist'
    di as text _newline "=========================================="
    di as text "Variable: `v'"
    di as text "=========================================="

    * Overall variable-level design-based test (one P-value for the header row)
    svy: tab `v' included, row pearson se ci

    * Category-specific standardized differences
    quietly levelsof `v' if !missing(`v'), local(levels)
    foreach l of local levels {
        capture drop _dummy
        quietly gen _dummy = (`v'==`l') if !missing(`v')
        di as text _newline "-- Category `l' of `v': dichotomized ASD --"
        quietly stddiff _dummy, by(included)
        stddiff _dummy, by(included)
    }
    capture drop _dummy
end

* ============================================================
* Run for every predictor
* ============================================================
foreach v of varlist age_cat v025 v190 v106 v024 religion_cat hhsize ///
    community_wealth parity_cat {
    catbalance `v'
	}

drop if hrfb==.



drop if v701==8


drop if mi(v714, contra_type, husband_occupation, v701, age_marriage)



//vif check :
regress hrfb i.all_media i.v025 i.v106 i.v024 i.hhsize i.v151 i.v701 i.v714 i.v190 i.religion_cat i.age_marriage i.v228 i.rh_anc_4vs i.contra_type i.community_wealth i.we_dvjustify_onereas i.we_decide_all i.husband_occupation
//
vif

//Frequencies of the variables:

tab hrfb[iw=wgt]
tab age_cat_w[iw=wgt]
tab v106[iw=wgt]
tab all_media[iw=wgt]
tab v701[iw=wgt]
tab v714[iw=wgt]
tab husband_occupation[iw=wgt]
tab v190[iw=wgt]
tab religion_cat[iw=wgt]
tab age_marriage[iw=wgt]
tab rh_anc_4vs [iw=wgt]
tab hist_preg_loss[iw=wgt]
tab hhsize[iw=wgt]
tab v151[iw=wgt]
tab we_dvjustify_onereas[iw=wgt]
tab we_decide_none[iw=wgt]
tab we_decide_all[iw=wgt]

tab community_edu[iw=wgt]
tab community_wealth hrfb[iw=wgt]
tab v024[iw=wgt]
tab v025[iw=wgt]


//chi test of the independent variable with the dependent variable:
svy: tab age_cat_w hrfb, row ci pearson
svy: tab age_marriage hrfb, row ci pearson
svy: tab v106 hrfb, row ci pearson
svy: tab v701 hrfb, row ci pearson
svy: tab v714 hrfb, row ci pearson
svy: tab husband_occupation hrfb, row ci pearson
svy: tab v190 hrfb, row ci pearson
svy: tab religion_cat hrfb, row ci pearson
svy: tab hist_preg_loss hrfb, row ci pearson

svy: tab rh_anc_4vs hrfb, row ci pearson
svy: tab contra_type hrfb, row ci pearson
svy: tab all_media hrfb, row ci pearson

svy: tab we_dvjustify_onereas hrfb, row ci pearson
svy: tab we_decide_all hrfb, row ci pearson
//Household char:
svy: tab hhsize hrfb, row ci pearson
svy: tab v151 hrfb, row ci pearson
//Community char:
svy: tab community_wealth hrfb, row ci pearson
svy: tab v025 hrfb, row ci pearson
svy: tab v024 hrfb, row ci pearson



//descriptive statistics with percentage and frequencies:

tab age_marriage hrfb,row
tab v106 hrfb, row 
tab v701 hrfb, row 
tab v714 hrfb, row 
tab husband_occupation hrfb, row
tab v190 hrfb, row 
tab religion_cat hrfb, row
tab hist_preg_loss hrfb, row

tab rh_anc_4vs hrfb, row
tab contra_type hrfb, row
tab all_media hrfb, row

tab we_dvjustify_onereas hrfb, row
tab we_decide_all hrfb, row
//Household char:
tab hhsize hrfb, row
tab v151 hrfb, row
//Community char:
tab community_wealth hrfb, row
tab v025 hrfb, row
tab v024 hrfb, row 

cd "D:\Research(MJU)\Project-2\datasets"

*** ---- Complete 16-cell cross-tabulation ----
gen str4 pattern_str = string(young) + string(old) + string(soon) + string(many)

* 1. Unweighted counts and weighted proportions by observed pattern
preserve
    gen one = 1
    collapse (sum) n=one (sum) wsum=wgt, by(pattern_str)
    egen totw = total(wsum)
    egen totn = total(n)
    gen pct_unw = 100*n/totn
    gen pct_w   = 100*wsum/totw
    keep pattern_str n pct_unw pct_w
    tempfile observed
    save `observed'
restore

* 2. Build the full 16-row grid in young-old-soon-many order
clear
set obs 16
gen str4 pattern_str = ""
local i = 0
forvalues y = 0/1 {
  forvalues o = 0/1 {
    forvalues s = 0/1 {
      forvalues m = 0/1 {
        local ++i
        replace pattern_str = "`y'`o'`s'`m'" in `i'
      }
    }
  }
}

* 3. Merge observed counts; unmatched cells are true zeros
merge 1:1 pattern_str using `observed', nogen
replace n      = 0 if missing(n)
replace pct_unw = 0 if missing(pct_unw)
replace pct_w   = 0 if missing(pct_w)

* 4. Label every row
gen status = "Observed"
replace status = "Structurally impossible" if substr(pattern_str,1,2)=="11"
replace status = "Possible, zero observed" if n==0 & status=="Observed"

gen label = ""
replace label = "No risk"                                   if pattern_str=="0000"
replace label = "High birth order only"                     if pattern_str=="0001"
replace label = "Short interval only"                       if pattern_str=="0010"
replace label = "Short interval + high birth order"         if pattern_str=="0011"
replace label = "Older age (>34) only"                      if pattern_str=="0100"
replace label = "Older age + high birth order"              if pattern_str=="0101"
replace label = "Older age + short interval"                if pattern_str=="0110"
replace label = "Older age + short interval + high order"   if pattern_str=="0111"
replace label = "Young age (<18) only"                      if pattern_str=="1000"
replace label = "Young age + high birth order"              if pattern_str=="1001"
replace label = "Young age + short interval"                if pattern_str=="1010"
replace label = "Young age + short interval + high order"   if pattern_str=="1011"
replace label = "Young + older (impossible)"                if substr(pattern_str,1,2)=="11"

list pattern_str label n pct_unw pct_w status, sepby(status) noobs
export excel using "Table_S2_16cell.xlsx", firstrow(variables) replace



// svy:logit cm_riskw_any_single i.age_cat_w
// svy:logit cm_riskw_any_single i.all_media
// svy:logit cm_riskw_any_single i.v025
// svy:logit cm_riskw_any_single i.v106
// svy:logit cm_riskw_any_single i.v024
// svy:logit cm_riskw_any_single i.v701
// svy:logit cm_riskw_any_single i.v190
// svy:logit cm_riskw_any_single i.v714
// svy:logit cm_riskw_any_single i.religion_cat
// svy:logit cm_riskw_any_single i.v228
// svy:logit cm_riskw_any_single i.we_dvjustify_onereas
// svy:logit cm_riskw_any_single ib1.we_decide_none
// svy:logit cm_riskw_any_single i.hhsize
// svy:logit cm_riskw_any_single i.rh_anc_4vs
// svy:logit cm_riskw_any_single i.hist_preg_loss
// svy:logit cm_riskw_any_single i.v151
// svy:logit cm_riskw_any_single i.livingchild_cat
// svy:logit cm_riskw_any_single i.contra_type

//
// keep hrfb wgt ///
// v021 all_media v025 v106 v024 community_wealth ///
// v701 v714 husband_occupation v190 hist_preg_loss v151 age_marriage ///
// we_dvjustify_onereas we_decide_all religion_cat hhsize rh_anc_4vs contra_type ///
// //
// // //
// // //
// // //
// // //
// // //
// //
// rename all_media media_exposure
// rename v024 Division
// rename v025 Living_place
// rename v106 Woman_edu_level
// rename v701 Husbands_edu_level
// rename v714 Working_status
// rename v190 Wealth_index
//
// rename v151 sex_HH_head
// rename we_dvjustify_onereas Wife_beating_justified
// rename we_decide_all HH_decision_making
// rename rh_anc_4vs ANC_visit
// //

//
//
// cd "D:\Research(MJU)\Project-2\datasets"
// save "HRFB_ML_Dataset(revised4).dta",replace

//
//










