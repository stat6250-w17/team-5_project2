/* cap input rows for the captured run */
options obs=100;

/* --- Jenner compatibility setup --------------------------------------------
   Upstream's MF research-question file %includes
   STAT6250-01_w17-team-5_project2_data_preparation.sas over a host-dependent
   path to build CWUR_Times_analytic_file / CWUR_Times_analytic_sorted, which
   this file's PROC PRINT / PROC MEANS / PROC SUMMARY calls read. This
   autoexec inlines the same construction (small DATALINES matching the real
   data/cwurData.xls and data/timesData.xls column layout, verified with
   xlrd, in place of upstream's PROC HTTP + PROC IMPORT fetch) and keeps
   every DATA/PROC step from the data-preparation file unmodified, with one
   fix: upstream converts world_rank/national_rank from numeric to character
   only in cwurData_raw_sorted, then MERGEs it (by world_rank) against
   timesData_raw_sorted, whose world_rank is still numeric -- this throws
   "ERROR: Variable world_rank has been defined as both character and
   numeric" on upstream's own data, before CWUR_Times_analytic_file is even
   built. Applying the same conversion to timesData_raw_sorted (which the
   downstream $world_rank. character format was clearly written to expect)
   is the minimal fix that lets the rest of the pipeline, as written, run.
   script.sas itself is untouched from
   STAT6250-01_w17-team-5_project2_data_analysis_by_MF.sas. */

data cwurData_raw;
	length university_name $60 country $30;
	input world_rank university_name $ country $ national_rank
	      quality_of_education alumni quality_of_faculty publications
	      influence citations broad_impact patents total_score year;
	datalines;
1 Harvard_University USA 1 7 9 1 1 1 1 1 5 100.0 2012
2 Massachusetts_Institute_of_Technology USA 2 9 17 3 12 4 4 1 1 91.67 2012
3 Stanford_University USA 3 17 11 5 4 2 2 15 1 89.5 2012
4 University_of_Cambridge United_Kingdom 1 10 24 4 16 16 11 50 1 86.17 2012
5 California_Institute_of_Technology USA 4 2 29 7 37 22 22 18 1 85.21 2012
1 Harvard_University USA 1 6 9 1 1 1 1 1 5 100.0 2015
2 Stanford_University USA 3 14 11 5 4 2 2 15 1 90.45 2015
3 Massachusetts_Institute_of_Technology USA 2 8 17 3 12 4 4 1 1 89.53 2015
4 California_Institute_of_Technology USA 4 2 29 7 37 22 22 18 1 85.21 2015
1 Harvard_University USA 1 6 9 1 1 1 1 1 5 100.0 2016
2 California_Institute_of_Technology USA 4 2 29 7 37 22 22 18 1 95.2 2016
3 Massachusetts_Institute_of_Technology USA 2 8 17 3 12 4 4 1 1 90.13 2016
4 Stanford_University USA 3 14 11 5 4 2 2 15 1 89.98 2016
;
run;

data timesData_raw;
	length university_name $60 country $30 international_students $8;
	input world_rank university_name $ country $ quality_of_faculty
	      international research citations income total_score num_students
	      student_staff_ratio international_students $ female_male_ratio year;
	datalines;
1 Harvard_University United_States_of_America 99.7 72.4 98.7 98.8 34.5 96.1 20152 8.9 25:75 0.25 2016
2 California_Institute_of_Technology United_States_of_America 97.7 54.6 98.0 99.9 83.7 96.0 2243 6.9 33:67 0.27 2016
3 Massachusetts_Institute_of_Technology United_States_of_America 97.8 82.3 91.4 99.9 87.5 95.6 11074 9.0 37:63 0.33 2016
4 Stanford_University United_States_of_America 96.0 62.1 97.5 97.4 76.2 94.9 15878 7.8 42:58 0.30 2016
5 University_of_Cambridge United_Kingdom 95.6 90.4 88.2 90.1 40.2 92.8 18978 11.8 35:65 0.46 2016
1 Harvard_University United_States_of_America 99.5 70.1 98.0 98.5 35.0 95.8 20100 8.8 25:75 0.24 2012
2 Stanford_University United_States_of_America 95.5 60.0 96.8 96.9 74.9 94.2 15700 7.6 41:59 0.29 2012
3 California_Institute_of_Technology United_States_of_America 97.0 53.0 97.4 99.5 82.0 95.4 2200 6.8 32:68 0.26 2012
;
run;

proc sort
        nodupkey
        data=cwurData_raw
        dupout=cwurData_raw_dups
        out=cwurData_raw_sorted
    ;
    by world_rank university_name year;
run;

proc sort
        nodupkey
        data=timesData_raw
        dupout=timesData_raw_dups
        out=timesData_raw_sorted
    ;
    by world_rank university_name year;
run;

proc format;
    value $world_rank
    low-100="HIGH"
    101-400="MEDIUM"
    401-high="LOW"
    ;
run;

*Converting world_rank variable type from numeric to character;
data cwurData_raw_sorted(rename=(world_rank_char=world_rank));
	set cwurData_raw_sorted;
	world_rank_char=put(world_rank, best12.);
	drop world_rank;
run;

*Converting national_rank variable type from numeric to character;
data cwurData_raw_sorted(rename=(national_rank_char=national_rank));
	set cwurData_raw_sorted;
	national_rank_char=put(national_rank, best12.);
	drop national_rank;
run;

data timesData_raw_sorted(rename=(world_rank_char=world_rank));
	set timesData_raw_sorted;
	world_rank_char=put(world_rank, best12.);
	drop world_rank;
run;

*Combining datasets CWUR and ShanghaiData horizontally;
data CWUR_Times_Data;
	merge cwurData_raw_sorted timesData_raw_sorted;
	by world_rank;
run;

data CWUR_Times_analytic_file;
retain
        world_rank university_name country total_score quality_of_faculty
	research citations international income year
    ;
    keep
	world_rank university_name country total_score quality_of_faculty
	research citations international income year
    ;
    set CWUR_Times_Data;
run;

proc sort data=CWUR_Times_analytic_file out=CWUR_Times_analytic_sorted;
  by descending total_score;
run;
