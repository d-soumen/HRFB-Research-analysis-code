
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
replace young=1 if age_at_birth < 18

* (ii) Mother's age > 34 at childbirth
replace old=1 if age_at_birth > 34

* (iii) Birth interval < 24 months since preceding birth
* First births have v222 missing -> correctly excluded from "soon" risk
replace soon=1 if v222 < 24 & v222!=.

* (iv) Birth order 3 or higher
replace many=1 if v201 > 2 & v201!=.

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






drop if hrfb==.



drop if v701==8


drop if mi(v714, contra_type, husband_occupation, v701, age_marriage)



//vif check :
regress hrfb i.all_media i.v025 i.v106 i.v024 i.hhsize i.v151 i.v701 i.v714 i.v190 i.religion_cat i.age_marriage i.v228 i.rh_anc_4vs i.contra_type i.community_wealth i.we_dvjustify_onereas i.we_decide_all i.husband_occupation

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
svy: tab age_cat_w hrfb, row pearson
svy: tab age_marriage hrfb, row pearson
svy: tab v106 hrfb, row pearson
svy: tab v701 hrfb, row pearson
svy: tab v714 hrfb, row pearson
svy: tab husband_occupation hrfb, row pearson
svy: tab v190 hrfb, row pearson
svy: tab religion_cat hrfb, row pearson
svy: tab hist_preg_loss hrfb, row pearson

svy: tab rh_anc_4vs hrfb, row pearson
svy: tab contra_type hrfb, row pearson
svy: tab all_media hrfb, row pearson

svy: tab we_dvjustify_onereas hrfb, row pearson
svy: tab we_decide_all hrfb, row pearson
//Household char:
svy: tab hhsize hrfb, row pearson
svy: tab v151 hrfb, row pearson
//Community char:
svy: tab community_edu hrfb, row pearson
svy: tab community_wealth hrfb, row pearson
svy: tab v025 hrfb, row pearson
svy: tab v024 hrfb, row pearson



//descriptive statistics with percentage and frequencies:
tab age_cat_w hrfb[iw=wgt], row 
tab age_marriage hrfb [iw=wgt],row
tab v106 hrfb [iw=wgt], row 
tab v701 hrfb [iw=wgt], row 
tab v714 hrfb [iw=wgt], row 
tab husband_occupation hrfb[iw=wgt], row
tab v190 hrfb [iw=wgt], row 
tab religion_cat hrfb [iw=wgt], row
tab hist_preg_loss hrfb [iw=wgt], row
tab ideal_child hrfb [iw=wgt], row
tab rh_anc_4vs hrfb [iw=wgt], row
tab contra_type hrfb [iw=wgt], row
tab all_media hrfb [iw=wgt], row
tab fp_media hrfb [iw=wgt], row
tab we_dvjustify_onereas hrfb [iw=wgt], row
tab we_decide_all hrfb [iw=wgt], row
//Household char:
tab hhsize hrfb [iw=wgt], row
tab v151 hrfb [iw=wgt], row
//Community char:
tab community_edu hrfb [iw=wgt], row
tab community_wealth hrfb [iw=wgt], row
tab v025 hrfb [iw=wgt], row
tab v024 hrfb [iw=wgt], row 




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


keep hrfb ///
v012 all_media v025 v106 v024 community_edu community_wealth ///
v701 v714 husband_occupation v190 hist_preg_loss v151 age_marriage ///
we_dvjustify_onereas we_decide_all religion_cat hhsize rh_anc_4vs contra_type ///
//
// //
// //
//
//
//
rename v012 Respondents_age
rename all_media media_exposure
rename v024 Division
rename v025 Living_place
rename v106 Woman_edu_level
rename v701 Husbands_edu_level
rename v714 Working_status
rename v190 Wealth_index

rename v151 sex_HH_head
rename we_dvjustify_onereas Wife_beating_justified
rename we_decide_all HH_decision_making
rename rh_anc_4vs ANC_visit
//



cd "D:\Research(MJU)\Project-2\datasets"
save "HRFB_ML_Dataset(revised3).dta",replace

//
//










