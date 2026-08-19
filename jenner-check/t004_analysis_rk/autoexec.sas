/* cap input rows for the captured run */
options obs=100;

/* --- Jenner compatibility setup --------------------------------------------
   Upstream's RK research-question file %includes
   STAT6250-01_w17-team-5_project2_data_preparation.sas over a host-dependent
   path to build cwurData_raw_sorted and CWUR_Times_analytic_file. This
   autoexec inlines the same construction (small DATALINES matching the real
   data/cwurData.xls and data/timesData.xls column layout, verified with
   xlrd, in place of upstream's PROC HTTP + PROC IMPORT fetch), keeping the
   PROC FORMAT / PROC SORT / DATA steps from the data-preparation file
   unmodified, with the same world_rank/national_rank character-type fix
   documented in t001's meta.json. script.sas itself is untouched from
   STAT6250-01_w17-team-5_project2_data_analysis_by_RK.sas except for one
   data-substitution-driven value: RK's Research Question 3 filters
   `where country='United States of Ame'`, a truncated string that only
   matches upstream's real timesData.xls import (whose country field for the
   US is "United States of America", silently truncated to ~21 characters
   when merged against cwurData's shorter inferred column length). This
   bundle's mock data uses full untruncated country tokens
   (United_States_of_America), so script.sas filters on that same value in
   full instead of relying on an accidental PROC IMPORT truncation
   artifact. */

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
;
run;

data timesData_raw;
	length university_name $60 country $30 international_students $8;
	input world_rank university_name $ country $ quality_of_faculty
	      international research citations income total_score num_students
	      student_staff_ratio international_students $ female_male_ratio year;
	datalines;
1 Harvard_University United_States_of_America 99.5 70.1 98.0 98.5 35.0 95.8 20100 8.8 25:75 0.24 2015
2 Stanford_University United_States_of_America 95.5 60.0 96.8 96.9 74.9 94.2 15700 7.6 41:59 0.29 2015
3 California_Institute_of_Technology United_States_of_America 97.0 53.0 97.4 99.5 82.0 95.4 2200 6.8 32:68 0.26 2015
4 Massachusetts_Institute_of_Technology United_States_of_America 97.8 82.3 91.4 99.9 87.5 95.6 11074 9.0 37:63 0.33 2015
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
