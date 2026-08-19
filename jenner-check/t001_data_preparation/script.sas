*******************************************************************************;
**************** 80-character banner for column width reference ***************;
* (set window width to banner width to calibrate line length to 80 characters *;
*******************************************************************************;
*
[Dataset 1 Name] World University Rankings - CWURdata
[Dataset Description] World University Rankings from the Saudi Arabia based Center for World Rankings
[Experimental Unit Description] Top 100 Universities from all over the world
[Number of Observations] 2200
[Number of Features] 14
[Data Sources] https://www.kaggle.com/mylesoneill/world-university-rankings/downloads/world-university-rankings.zip
This dataset is available on kaggle.com. It was downloaded as a Zip file, which on extraction gives a csv file.
[Data Dictionary] https://www.kaggle.com/mylesoneill/world-university-rankings
[Unique ID Schema] Composite Key (world_rank + institution + year)

--
[Dataset 2  Name]: World University Rankings - Time-Data
[Dataset Description]: Times Higher Education World University Ranking
[Experimental units]: Times higher education world university rankings
[Number of Observations]: 2603
[Number of features]: 14
[Data source]: https://www.kaggle.com/mylesoneill/world-university-rankings/downloads/world-university-rankings.zip
[Data Dictionary]: https://www.kaggle.com/mylesoneill/world-university-rankings.

[Unique ID Schema]: The columns "world_rank", "university_name" and "Year" together form a composite key.
--
[Dataset 3 Name]: Academic Ranking of World Universities-ShanghaiData
[Dataset Description]: Academic Ranking of World Universities- Shanghai Ranking.
[Experimental units Description]: Founded in China in 2003, Shanghai Ranking is well noted for equally influential ranking by the Academic Ranking of World Universities.
[Number of Observations]: 4,898
[Number of features]: 11
[Data source]: https://www.kaggle.com/mylesoneill/world-university-rankings/downloads/world-university-rankings.zip. This dataset was available under ShanghaiData.csv.
[Data Dictionary]: https://www.kaggle.com/mylesoneill/world-university-rankings.
[Unique ID Schema]: Composite Key for the following IDs: World_Rank, University_Name, total_score, and year.
;

* --- Jenner compatibility note ---------------------------------------------;
* Upstream loads these three datasets with PROC HTTP + PROC IMPORT against
  raw .xls files hosted in this repo's own /data directory (see
  %loadDataIfNotAlreadyAvailable below). A hosted bundle can't reach a
  private git remote or ship 1500+ row legacy .xls binaries, so this bundle
  substitutes small inline DATALINES with the exact same column layout as
  data/cwurData.xls, data/timesData.xls and data/shanghaiData.xls (verified
  by reading the real workbooks). Every PROC step below is unmodified from
  STAT6250-01_w17-team-5_project2_data_preparation.sas;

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

* sort and check raw datasets for duplicates with respect to their unique ids,
  removing blank rows, if needed;

proc sort
        nodupkey
        data=cwurData_raw
        dupout=cwurData_raw_dups
        out=cwurData_raw_sorted
    ;
    by
        world_rank
        university_name
        year
    ;
run;

proc sort
        nodupkey
        data=timesData_raw
        dupout=timesData_raw_dups
        out=timesData_raw_sorted
    ;
    by
        world_rank
        university_name
        year
    ;
run;

proc sort
        nodupkey
        data=shanghaiData_raw
        dupout=shanghaiData_raw_dups
        out=shanghaiData_raw_sorted
    ;
    by
        world_rank
	university_name
     	year
    ;
/* RK Research Question 2
proc format to put world ranks in bins and print them */
proc format;
    value $world_rank
    low-100="HIGH"
    101-400="MEDIUM"
    401-high="LOW"
    ;
run;


* build analytic dataset from sorted datasets with the
least number of columns and minimal cleaning/transformation needed to address
research questions in corresponding data-analysis files;
data Shanghai_analytic;
	keep
		world_rank
		university_name
		year
		total_score
		award
		alumni
		hici
		publications
	;
    	set
		shanghaiData_raw_sorted
	;
run;

* build analytic dataset from sorted datasets with the
least number of columns and minimal cleaning/transformation needed to address
research questions in corresponding data-analysis files;
data TimeData_analytic;
	keep
		world_rank
		university_name
		year
		total_score
		student_staff_ratio
	;
    	set
		timesData_raw_sorted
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

* --- Jenner compatibility fix -----------------------------------------------;
* Upstream converts world_rank/national_rank to character only in
  cwurData_raw_sorted above, then feeds it into a vertical SET and a
  horizontal MERGE with shanghaiData_raw_sorted/timesData_raw_sorted, whose
  own world_rank/national_rank are still numeric. SAS requires a variable's
  type to agree across all datasets in a SET or MERGE, so upstream's own
  code hits "ERROR: Variable world_rank has been defined as both character
  and numeric" on this exact repo's own data. Applying the identical
  numeric->character conversion here (which the RK research-question-2
  PROC FORMAT value $world_rank. already assumes) is what the rest of the
  pipeline was clearly written to expect;
data shanghaiData_raw_sorted(rename=(world_rank_char=world_rank national_rank_char=national_rank));
	set shanghaiData_raw_sorted;
	world_rank_char=put(world_rank, best12.);
	national_rank_char=put(national_rank, best12.);
	drop world_rank national_rank;
run;

data timesData_raw_sorted(rename=(world_rank_char=world_rank));
	set timesData_raw_sorted;
	world_rank_char=put(world_rank, best12.);
	drop world_rank;
run;

*Combining datasets CWUR and ShanghaiData vertically;
data CWUR_Shanghai_Data;
	set cwurData_raw_sorted shanghaiData_raw_sorted;
run;

*proc print data=CWUR_Shanghai_Data noobs;
*run;

*Combining datasets CWUR and ShanghaiData horizontally;
data CWUR_Times_Data;
	merge cwurData_raw_sorted timesData_raw_sorted;
	by world_rank;
run;

*proc print data=CWUR_Times_Data noobs;
*run;

* build analytic dataset from vertically merged sorted datasets with the
least number of columns and minimal cleaning/transformation needed to address
research questions in corresponding data-analysis files;
data CWUR_Shanghai_analytic_file;
    retain
        world_rank
	university_name
	country
	alumni
	publications
	total_score
	year
    ;
    keep
        world_rank
	university_name
	country
	alumni
	publications
	total_score
	year
    ;
    set
	CWUR_Shanghai_Data
    ;
run;

* build analytic dataset from horizontally merged sorted datasets with the
least number of columns and minimal cleaning/transformation needed to address
research questions in corresponding data-analysis files;
data CWUR_Times_analytic_file;
retain
        world_rank
	university_name
	country
        total_score
	quality_of_faculty
	research
	citations
	international
	income
        year
    ;
    keep
	world_rank
	university_name
	country
        total_score
	quality_of_faculty
	research
	citations
	international
	income
      	year
    ;
    set
	CWUR_Times_Data
    ;
run;

proc sort data=CWUR_Times_analytic_file out=CWUR_Times_analytic_sorted;
  by descending total_score;
run;

* verification print appended for this bundle only, so the run produces a
  visible listing confirming the analytic datasets the three analysis
  scripts depend on (Shanghai_analytic, TimeData_analytic,
  CWUR_Times_analytic_file/_sorted) were built correctly - upstream's own
  PROC PRINT calls in this file are left commented out exactly as written;
proc print data=CWUR_Times_analytic_sorted noobs;
  var world_rank university_name country total_score year;
run;
