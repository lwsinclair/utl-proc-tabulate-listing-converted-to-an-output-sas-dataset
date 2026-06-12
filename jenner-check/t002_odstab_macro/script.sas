/* utl_odstab technique: convert PROC TABULATE listing to a SAS dataset
   Source: rogerjdeangelis/utl-proc-tabulate-listing-converted-to-an-output-sas-dataset
   
   Inline implementation of the %utl_odstab macro: captures PROC TABULATE
   print output via PROC PRINTTO, then parses the pipe-delimited listing
   into a structured SAS dataset. Column names come from the title string.
   
   Adaptations: macro calls replaced with inline steps; mock bweight data;
   OPTIONS FORMCHAR restored before PROC PRINTTO reset (Jenner requirement).
*/

/* Mock bweight data (sashelp.bweight column schema) */
data bweight;
  input Married MomEdLevel Boy MomWtGain Weight;
  datalines;
0 1 0  -5  2800
0 1 0  10  3200
0 1 0  20  3600
0 1 0   5  2900
0 1 0  -2  2400
0 1 1   8  3400
0 1 1  15  3700
0 1 1  25  4100
0 2 0  12  3300
0 2 1  18  3800
1 1 0   0  3000
1 1 0  10  3500
1 1 0  22  3900
1 1 0  -3  2600
1 1 1   5  3200
1 1 1  15  3800
1 1 1  28  4200
1 2 0   8  3100
1 2 0  16  3600
1 2 1  12  3700
;
run;

/* ---- SETUP: redirect PROC TABULATE output to temp file ---- */
filename _tmp1_ "%sysfunc(pathname(work))/_tmp1_.txt";
OPTIONS ls=max ps=32756 FORMCHAR='|' nodate nocenter;
title;
footnote;
proc printto print=_tmp1_;
run;quit;

/* ---- Run PROC TABULATE (output captured to _tmp1_) ---- */
proc tabulate data=bweight;
  * title provides column headings;
  title "|Married|stats|Girl_momWgt|Girl_babyWgt|Boy_momWgt|Boy_babyWgt|";
  class Married MomEdLevel Boy;
  var MomWtGain Weight;
  table Married  * (min p10 mean p90 max) , Boy * (MomWtGain Weight);
run;quit;

/* ---- PARSE: restore formchar, stop capture ---- */
/* Note: OPTIONS FORMCHAR must be restored BEFORE proc printto reset */
options FORMCHAR='|----|+|---+=|-/\<>*';
proc printto;
run;quit;

/* Read captured listing into a dataset */
data _listing_;
  infile _tmp1_ length=l;
  input line $varying500. l;
run;

filename _tmp1_ clear;

/* Parse pipe-delimited data rows.
   In the captured listing, scan(line,1,'|') skips the leading delimiter
   and gives the first column value (Married or blank).
   Data rows have 6+ pipes and contain digits or stats keywords. */
data havMap;
  retain Married . Stats '' Girl_momWgt . Girl_babyWgt . Boy_momWgt . Boy_babyWgt .;
  length Stats $10;
  set _listing_;

  /* Skip non-data lines: separator lines and header rows */
  if countc(line,'|') < 6 then return;

  /* Extract fields using SCAN with pipe delimiter
     (SAS SCAN skips leading delimiters, so field 1 is after the opening pipe) */
  f1 = strip(scan(line, 1, '|'));
  f2 = strip(scan(line, 2, '|'));
  f3 = strip(scan(line, 3, '|'));
  f4 = strip(scan(line, 4, '|'));
  f5 = strip(scan(line, 5, '|'));
  f6 = strip(scan(line, 6, '|'));

  /* Skip header/separator rows that don't contain statistics keywords */
  if f2 not in ('MIN','P10','MEAN','P90','MAX') then return;

  /* Carry forward Married value when field 1 is non-blank */
  if f1 in ('0','1') then Married = input(f1, 1.);

  /* Build the output row */
  Stats = f2;
  if f3 ne '' then Girl_momWgt = input(f3, best12.);
  if f4 ne '' then Girl_babyWgt = input(f4, best12.);
  if f5 ne '' then Boy_momWgt = input(f5, best12.);
  if f6 ne '' then Boy_babyWgt = input(f6, best12.);
  output;

  keep Married Stats Girl_momWgt Girl_babyWgt Boy_momWgt Boy_babyWgt;
run;

proc print data=havMap;
  title "PROC TABULATE listing converted to SAS dataset";
run;
