/* Adapted from "Table1.sas" (westzeroo/trend_thesis_violence).
   Original reads the already-derived `b.kyrbs_12_22` (a KYRBS survey extract with
   period/region/bmi_g/etc. already coded, written earlier in the pipeline via a
   hardcoded `libname b`) and runs PROC SURVEYFREQ / PROC MEANS / PROC SORT against
   it. Here the LIBNAME dataset is replaced by an inline mock dataset shaped exactly
   like the pipeline's derived output (same design variables: strata, cluster,
   weight; same coded categorical columns). Every PROC step, its options, and its
   TABLE/VAR statements are copied verbatim from the source. */

data kyrbs_12_22;
  input obs period region sex bmi_g alcohol_freq smoking PARENTS_EDU e_ses e_s_rcrd depression violence age strata cluster weight;
  datalines;
1  1 1 1 2 0 0 1 3 2 1 0 15 101 11 4.1333333333
2  1 2 2 2 1 1 1 2 1 0 0 16 101 12 3.9333333333
3  1 2 1 2 0 0 1 4 3 1 1 14 102 11 4.3666666667
4  1 2 2 2 1 0 2 1 4 0 0 17 102 13 3.6333333333
5  1 1 1 2 1 0 0 3 2 1 0 15 103 11 4
6  2 2 2 2 0 1 0 2 1 1 0 16 103 14 3.8333333333
7  2 1 1 2 2 0 1 3 3 0 0 17 104 11 4.2333333333
8  2 2 2 2 1 1 1 4 2 0 0 15 104 12 3.7333333333
9  3 1 1 2 0 0 0 1 1 1 1 16 105 11 6.75
10 3 2 2 2 1 1 1 2 4 0 0 17 105 15 5.3
11 4 1 1 2 0 0 0 3 2 1 0 14 106 11 12.9
12 5 2 2 2 1 1 1 4 3 1 1 15 106 16 11
13 6 1 1 2 0 0 0 3 1 0 0 18 107 11 13.8
14 6 2 2 2 1 0 1 2 2 0 0 16 107 17 11.4
15 5 1 1 2 1 1 0 1 4 1 1 17 108 11 12.2
16 4 2 2 2 0 0 1 4 3 0 0 15 108 18 10.8
17 3 1 1 2 1 0 1 3 1 0 0 16 109 11 6.3
18 3 2 2 2 0 1 1 2 2 1 1 17 109 19 5.55
;
run;

/*detail crude(supple)*/
proc surveyfreq data=kyrbs_12_22 nomcar;
table region*period sex*period bmi_g*period alcohol_freq*period smoking*period PARENTS_EDU*period
e_ses*period e_s_rcrd*period depression*period violence*period /cl row column; run;

/*total crude(supple)*/
proc surveyfreq data=kyrbs_12_22 nomcar;
table region sex bmi_g alcohol_freq smoking PARENTS_EDU
e_ses e_s_rcrd depression violence /cl row column; run;

/*about age*/
proc means data=kyrbs_12_22 mean std; var age ; run;
proc means data=kyrbs_12_22 mean std; var age ; class period; run;
proc sort data=kyrbs_12_22; by period; run;

/*weighted total*/
proc surveyfreq data=kyrbs_12_22 nomcar;
strata strata;
cluster cluster;
weight weight;
table
sex
region
parents_edu
smoking
alcohol_freq
bmi_g
e_s_rcrd
e_ses
depression
violence
/cl row column;
 run;
