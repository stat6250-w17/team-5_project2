/* cap input rows for the captured run */
options obs=100;

/* --- Jenner compatibility setup --------------------------------------------
   Upstream's BP research-question file %includes
   STAT6250-01_w17-team-5_project2_data_preparation.sas over a host-dependent
   path (~/team-5_project2/... on Linux/Unix, a relative include on Windows)
   to build the Shanghai_analytic and TimeData_analytic datasets this file's
   PROC CORR / PROC SGSCATTER calls read. A hosted bundle has no such path
   and can't reach the private git remote the prep file's PROC HTTP call
   depends on, so this autoexec inlines the same construction using small
   DATALINES with the exact column layout of data/shanghaiData.xls and
   data/timesData.xls (verified against the real workbooks with xlrd) in
   place of the PROC HTTP + PROC IMPORT fetch. Every DATA/PROC step that
   builds Shanghai_analytic / TimeData_analytic is copied unmodified from
   the data-preparation file. script.sas itself is untouched from
   STAT6250-01_w17-team-5_project2_data_analysis_by_BP.sas. */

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

data shanghaiData_raw;
	length university_name $60;
	input world_rank university_name $ national_rank total_score
	      alumni award hici ns publications pcp year;
	datalines;
1 Harvard_University 1 100.0 100.0 100.0 100.0 100.0 100.0 72.4 2012
2 University_of_Cambridge 1 73.6 99.8 93.4 53.3 56.6 70.9 66.9 2012
3 Stanford_University 2 73.4 41.1 72.2 88.5 70.9 72.3 65.0 2012
4 Massachusetts_Institute_of_Technology 3 71.9 79.0 88.7 65.1 63.5 69.6 76.6 2012
1 Harvard_University 1 100.0 100.0 100.0 100.0 100.0 100.0 72.9 2015
2 Stanford_University 2 74.6 41.6 73.9 89.9 71.5 73.2 66.1 2015
3 Massachusetts_Institute_of_Technology 3 72.4 79.9 89.6 66.5 64.1 70.5 77.1 2015
4 University_of_Cambridge 1 73.9 99.9 94.0 54.0 57.0 71.2 67.3 2015
;
run;

proc sort
        nodupkey
        data=timesData_raw
        dupout=timesData_raw_dups
        out=timesData_raw_sorted
    ;
    by world_rank university_name year;
run;

proc sort
        nodupkey
        data=shanghaiData_raw
        dupout=shanghaiData_raw_dups
        out=shanghaiData_raw_sorted
    ;
    by world_rank university_name year;
run;

data Shanghai_analytic;
	keep world_rank university_name year total_score award alumni hici publications;
    	set shanghaiData_raw_sorted;
run;

data TimeData_analytic;
	keep world_rank university_name year total_score student_staff_ratio;
    	set timesData_raw_sorted;
run;
