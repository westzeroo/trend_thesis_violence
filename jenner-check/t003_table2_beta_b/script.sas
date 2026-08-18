/* Adapted from "Table2.sas" (westzeroo/trend_thesis_violence).
   Original derives ~29 binary vio_* indicator columns from the pipeline's
   `b.kyrbs_12_22` (violence crossed with sex/grade/economic-status/smoking/
   alcohol/BMI-group/region/depression/parents'-education), splits the data into
   before/during-pandemic subsets by `period`, then defines the repo's own
   %beta_b(var_name) macro and calls it once per vio_* column to fit a
   PROC SURVEYREG trend model (vio_dg = period) under the survey design. Here the
   LIBNAME-backed source dataset is replaced with an inline mock shaped like the
   already-derived extract; the vio_* derivation block, the %beta_b macro body,
   and a representative subset of its call list are copied verbatim from the
   source (trimmed to keep the bundle runtime small — the full script repeats the
   same macro call ~29 times per period-window, which is the same PROC over and
   over with a different target column). */

data kyrbs_12_22;
  input obs period region sex bmi_g alcohol_freq smoking PARENTS_EDU e_ses e_s_rcrd depression violence strata cluster weight;
  datalines;
1  1 1 1 2 0 0 1 3 2 1 0 101 11 4.1333333333
2  1 2 2 2 1 1 1 2 1 0 0 101 12 3.9333333333
3  1 2 1 2 0 0 1 4 3 1 1 102 11 4.3666666667
4  1 2 2 2 1 0 2 1 4 0 0 102 13 3.6333333333
5  1 1 1 2 1 0 0 3 2 1 0 103 11 4
6  2 2 2 2 0 1 0 2 1 1 0 103 14 3.8333333333
7  2 1 1 2 2 0 1 3 3 0 0 104 11 4.2333333333
8  2 2 2 2 1 1 1 4 2 0 0 104 12 3.7333333333
9  3 1 1 2 0 0 0 1 1 1 1 105 11 6.75
10 3 2 2 2 1 1 1 2 4 0 0 105 15 5.3
11 4 1 1 2 0 0 0 3 2 1 0 106 11 12.9
12 5 2 2 2 1 1 1 4 3 1 1 106 16 11
13 6 1 1 2 0 0 0 3 1 0 0 107 11 13.8
14 6 2 2 2 1 0 1 2 2 0 0 107 17 11.4
15 5 1 1 2 1 1 0 1 4 1 1 108 11 12.2
16 4 2 2 2 0 0 1 4 3 0 0 108 18 10.8
17 3 1 1 2 1 0 1 3 1 0 0 109 11 6.3
18 3 2 2 2 0 1 1 2 2 1 1 109 19 5.55
;
run;

/*binary processing_violence(dg)*/
data vio_1; set kyrbs_12_22;

/*violence prevalence*/
if violence=0 then vio_dg=0;
else if violence=1 then vio_dg=1;

if violence=1 and sex=1 then vio_male=1;
else if violence=0 and sex=1 then vio_male=0;
if violence=1 and sex=2 then vio_female=1;
else if violence=0 and sex=2 then vio_female=0;

if violence=1 and e_ses=1 then vio_econ1=1;
else if violence=0 and e_ses=1 then vio_econ1=0;
if violence=1 and e_ses=2 then vio_econ2=1;
else if violence=0 and e_ses=2 then vio_econ2=0;

if violence=1 and smoking=0 then vio_smk0=1;
else if violence=0 and smoking=0 then vio_smk0=0;
if violence=1 and smoking=1 then vio_smk1=1;
else if violence=0 and smoking=1 then vio_smk1=0;

if violence=1 and depression=0 then vio_sad0=1;
else if violence=0 and depression=0 then vio_sad0=0;
if violence=1 and depression=1 then vio_sad1=1;
else if violence=0 and depression=1 then vio_sad1=0;
run;

proc surveyfreq data=vio_1 nomcar;
strata strata;
cluster cluster;
weight weight;
by period;
table
vio_male
vio_female
vio_smk0
vio_smk1
vio_sad0
vio_sad1
vio_dg
/cl row column;
run;

data before_pan19 during_pan19;
set vio_1;
if period in (1 2 3) then output before_pan19;
if period in (3 4 5 6) then output during_pan19;
run;

/*overall B value*/
ods graphics off;
ods select ParameterEstimates; PROC SURVEYREG DATA=before_pan19 NOMCAR;   STRATA STRATA;   CLUSTER CLUSTER;   WEIGHT WEIGHT;   MODEL vio_dg=period / stb clparm   ;  RUN;
ods select ParameterEstimates; PROC SURVEYREG DATA=during_pan19 NOMCAR;   STRATA STRATA;   CLUSTER CLUSTER;   WEIGHT WEIGHT;   MODEL vio_dg=period / stb clparm   ;  RUN;

/*before pan B value*/
%macro beta_b(var_name);
ods graphics off;
ods select ParameterEstimates;
PROC SURVEYREG DATA=before_pan19 NOMCAR;
	STRATA strata;
	CLUSTER cluster;
	WEIGHT WEIGHT;
	MODEL &var_name = period / stb clparm;  RUN;
%mend;

/*before pandemic each var (subset of the repo's ~29-column call list)*/
%beta_b(vio_male);
%beta_b(vio_female);
%beta_b(vio_smk0);
%beta_b(vio_smk1);
%beta_b(vio_sad0);
%beta_b(vio_sad1);
%beta_b(vio_dg);
