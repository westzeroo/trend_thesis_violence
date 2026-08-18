/* Adapted from "Table3.sas" (westzeroo/trend_thesis_violence).
   Original reads the pipeline's `b.vio_2` (already carrying vio_dg plus the
   period/region/sex/bmi_g/... design columns), splits it into before/during
   pandemic subsets, then defines the repo's own %risk_factor(ref_value,
   class_variable) macro and calls it once per (reference level, predictor) pair
   to fit a PROC SURVEYLOGISTIC model of vio_dg on that predictor. Here the
   LIBNAME-backed source is replaced by an inline mock dataset shaped like the
   derived extract; the %risk_factor macro body and a representative subset of
   its call list are copied verbatim from the source (trimmed from the full
   ~30-call list, which repeats the same PROC per reference level per predictor). */

data risk_1;
  input obs period region sex bmi_g alcohol_freq smoking PARENTS_EDU e_ses e_s_rcrd depression violence vio_dg strata cluster weight;
  datalines;
1  1 1 1 2 0 0 1 3 2 1 0 0 101 11 4.1333333333
2  1 2 2 2 1 1 1 2 1 0 0 0 101 12 3.9333333333
3  1 2 1 2 0 0 1 4 3 1 1 1 102 11 4.3666666667
4  1 2 2 2 1 0 2 1 4 0 0 0 102 13 3.6333333333
5  1 1 1 2 1 0 0 3 2 1 0 0 103 11 4
6  2 2 2 2 0 1 0 2 1 1 0 0 103 14 3.8333333333
7  2 1 1 2 2 0 1 3 3 0 0 0 104 11 4.2333333333
8  2 2 2 2 1 1 1 4 2 0 0 0 104 12 3.7333333333
9  3 1 1 2 0 0 0 1 1 1 1 1 105 11 6.75
10 3 2 2 2 1 1 1 2 4 0 0 0 105 15 5.3
11 4 1 1 2 0 0 0 3 2 1 0 0 106 11 12.9
12 5 2 2 2 1 1 1 4 3 1 1 1 106 16 11
13 6 1 1 2 0 0 0 3 1 0 0 0 107 11 13.8
14 6 2 2 2 1 0 1 2 2 0 0 0 107 17 11.4
15 5 1 1 2 1 1 0 1 4 1 1 1 108 11 12.2
16 4 2 2 2 0 0 1 4 3 0 0 0 108 18 10.8
17 3 1 1 2 1 0 1 3 1 0 0 0 109 11 6.3
18 3 2 2 2 0 1 1 2 2 1 1 1 109 19 5.55
;
run;

proc freq data=risk_1;
table region sex bmi_g alcohol_freq smoking PARENTS_EDU e_ses e_s_rcrd depression violence;
run;

/*pandamic var*/
data bf_risk dur_risk;
set risk_1;
if period in (1 2 3) then output bf_risk;
if period in (3 4 5 6) then output dur_risk;
run;

/*overall*/
%macro risk_factor(ref_value, class_variable);

PROC SURVEYLOGISTIC data=risk_1 nomcar;
strata strata;
cluster cluster;
weight weight;
class &class_variable (ref=&ref_value) / param=ref;
model vio_dg (event='1')=&class_variable;

run;
%mend;

%risk_factor('1', sex)
%risk_factor('2', sex)
%risk_factor('1', region)
%risk_factor('2', region)
%risk_factor('0', PARENTS_EDU)
%risk_factor('1', PARENTS_EDU)
%risk_factor('2', PARENTS_EDU)
%risk_factor('0', smoking)
%risk_factor('1', smoking)
