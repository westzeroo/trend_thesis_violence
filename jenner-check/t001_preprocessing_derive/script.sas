/* Adapted from "Data preprocessing.sas" (westzeroo/trend_thesis_violence).
   Original reads 11 yearly KYRBS extracts via `libname a/b 'C:\Users\...\KYRBS\data'`
   (a Korea Youth Risk Behavior Survey public-use file, not shipped in the repo)
   and derives region/bmi_g/alcohol_freq/smoking/depression/parents_edu/violence/
   period/weight from the raw coded survey columns. Here the eleven `data kyrbsYYYY;
   set a.kyrbsYYYY; keep ...; run;` steps are replaced by one inline mock dataset
   shaped like the KYRBS public-use extract (same kept columns, same value codes),
   and the LIBNAME-based `b.kyrbs_12_22` writes become a plain WORK dataset. The
   derivation logic itself — every IF/THEN branch, the BMI percentile cut points,
   the period grouping, the weight-ratio rule — is copied verbatim from the source. */

data kyrbs_12_22;
  input obs year ctype $ age sex ht wt ac_days tc_lt e_edu_m e_edu_f e_ses e_s_rcrd m_sad V_TRT strata cluster w;
  datalines;
1  2012 A 15 1 165 55 1 1 1 1 3 2 1 1 101 11 12.4
2  2012 A 16 2 158 48 2 2 2 1 2 1 2 1 101 12 11.8
3  2013 B 14 1 170 62 1 2 1 2 4 3 1 2 102 11 13.1
4  2013 B 17 2 160 50 3 1 3 3 1 4 2 1 102 13 10.9
5  2014 A 15 1 172 65 2 1 2 2 3 2 1 1 103 11 12.0
6  2015 B 16 2 155 45 1 2 1 1 2 1 2 2 103 14 11.5
7  2016 A 17 1 168 58 4 1 1 3 3 3 1 1 104 11 12.7
8  2017 B 15 2 162 52 2 2 2 2 4 2 2 1 104 12 11.2
9  2018 A 16 1 175 70 1 1 3 1 1 1 1 2 105 11 13.5
10 2019 B 17 2 157 47 3 2 1 2 2 4 2 1 105 15 10.6
11 2020 A 14 1 166 54 1 1 2 3 3 2 1 1 106 11 12.9
12 2021 B 15 2 159 49 2 2 1 1 4 3 2 2 106 16 11.0
13 2022 A 18 1 178 74 1 1 1 2 3 1 1 1 107 11 13.8
14 2022 B 16 2 161 51 3 1 2 1 2 2 2 1 107 17 11.4
15 2021 A 17 1 169 60 2 2 3 2 1 4 1 2 108 11 12.2
16 2020 B 15 2 156 46 1 1 1 3 4 3 2 1 108 18 10.8
17 2019 A 16 1 171 63 2 1 2 1 3 1 1 1 109 11 12.6
18 2018 B 17 2 163 53 8888 2 1 2 2 2 2 2 109 19 11.1
19 2013 A 15 1 . 57 1 2 2 2 4 4 1 1 110 11 12.3
20 2016 B 14 2 158 . 3 1 1 1 1 3 2 1 110 20 11.6
;
run;

proc freq data=kyrbs_12_22; table V_TRT; run;

proc means data=kyrbs_12_22 min max;
class sex;
var ht wt;
run;

proc freq data=kyrbs_12_22; table ctype age sex ac_days tc_lt e_edu_m e_edu_f e_ses e_s_rcrd m_sad; run;

/*residence*/
data kyrbs_12_22; set kyrbs_12_22;
if ctype='A' then region=1;
else region=2; run;
proc freq data=kyrbs_12_22; table region; run;

/*age*/
proc means data=kyrbs_12_22 min max; var age; run;
data kyrbs_12_22; set kyrbs_12_22;
if age in (8888 9999 .)  then delete; run;
proc freq data=kyrbs_12_22; table ctype age sex ac_days tc_lt e_edu_m e_edu_f e_ses e_s_rcrd m_sad; run;

/*sex*/
proc freq data=kyrbs_12_22; table sex; run;

/*bmi*/
data kyrbs_12_22; set kyrbs_12_22;
if ht=. or wt=. then delete;
h_100=ht/100;
bmi=wt/(h_100*h_100); run;
data kyrbs_12_22; set kyrbs_12_22;
drop h_100; run;

proc means data=kyrbs_12_22 min max; var bmi; run;
proc sort data=kyrbs_12_22; by bmi; run;

proc means data=kyrbs_12_22 p5 p95;
var bmi; run;

data kyrbs_12_22; set kyrbs_12_22;
if 10<=bmi< 16.4365549 then bmi_g=1; *underweight;
else if  16.4365549<bmi<24.524346347 then bmi_g=2; *normal;
else if 24.524346347<=bmi<27.6225028 then bmi_g=3; *overweight;
else if 27.6225028<=bmi then bmi_g=4; *obese;
else bmi_g=0; *unknown;
run;

/*drinking*/
proc freq data=kyrbs_12_22; table AC_DAYS; run;
data kyrbs_12_22; set kyrbs_12_22;
if AC_DAYS=2 or AC_DAYS=3 then alcohol_freq=1;
else if 4<=AC_DAYS<=7 then alcohol_freq=2;
else alcohol_freq=0; run;
proc freq data=kyrbs_12_22; table alcohol_freq; run;

/*smoking*/
proc freq data=kyrbs_12_22; table TC_LT; run;
data kyrbs_12_22; set kyrbs_12_22;
if TC_LT=1 then smoking =0;
else if TC_LT=2 then smoking=1;
run;

/*economic status*/
proc freq data=kyrbs_12_22; table e_ses; run;
data kyrbs_12_22; set kyrbs_12_22;
if e_ses=. then delete; run;
proc freq data=kyrbs_12_22; table e_ses; run;

/*academic*/
proc freq data=kyrbs_12_22; table e_s_rcrd; run;

/*depression*/
proc freq data=kyrbs_12_22; table m_sad; run;
data kyrbs_12_22; set kyrbs_12_22;
if m_sad=1 then depression=0;
else if m_sad=2 then depression=1;
run;
proc freq data=kyrbs_12_22; table depression; run;

/*parents academic*/
data kyrbs_12_22; set kyrbs_12_22;
if E_EDU_M=1 or E_EDU_M=2 then EDU_M=1;
else if E_EDU_M=3 then EDU_M=2;
else EDU_M=0;
run;
proc freq data=kyrbs_12_22; table EDU_M; run;

data kyrbs_12_22; set kyrbs_12_22;
if e_edu_f=1 or e_edu_f=2 then edu_f=1;
else if e_edu_f=3 then edu_f=2;
else edu_f=0;
run;

proc freq data=kyrbs_12_22; table edu_f; run;
proc freq data=kyrbs_12_22; table EDU_M edu_f; run;

/*parents academic setting using max*/
data kyrbs_12_22; set kyrbs_12_22;
PARENTS_EDU=max(EDU_M, edu_f); run;

proc freq data=kyrbs_12_22; table PARENTS_EDU; run;

/*violence*/
proc freq data=kyrbs_12_22; table V_TRT; run;
data kyrbs_12_22; set kyrbs_12_22;
if V_TRT=1 then violence=0;
else violence=1;
run;
proc freq data=kyrbs_12_22; table violence; run;

/*periods group 2012-2014 2015-2017 2018-2019 2020 2021 2022*/
data kyrbs_12_22; set kyrbs_12_22;
if 2012<=year<=2014 then period=1;
else if 2015<=year<=2017 then period=2;
else if 2018<=year<=2019 then period=3;
else if 2020=year then period=4;
else if 2021=year then period=5;
else if 2022=year then period=6; run;

/*weight ratio*/
data kyrbs_12_22; set kyrbs_12_22;
if period=1 then do;
weight=w*(1/3); end;
if period=2 then do;
weight=w*(1/3); end;
if period=3 then do;
weight=w*(1/2); end;
if period=4 then do;
weight=w; end;
if period=5 then do;
weight=w; end;
if period=6 then do;
weight=w; end;
run;

proc print data=kyrbs_12_22; run;
