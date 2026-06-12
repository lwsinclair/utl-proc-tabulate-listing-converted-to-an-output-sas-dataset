/* PROC TABULATE demo from utl-proc-tabulate-listing-converted-to-an-output-sas-dataset
   Source: rogerjdeangelis/utl-proc-tabulate-listing-converted-to-an-output-sas-dataset
   Shows PROC TABULATE with mother/infant weight statistics by marital status.
   sashelp.bweight substituted with inline mock data of the same schema.
*/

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

options FORMCHAR='|----|+|---+=|-/\<>*';

proc tabulate data=bweight;
  title "|Married|stats|Girl_momWgt|Girl_babyWgt|Boy_momWgt|Boy_babyWgt|";
  class Married MomEdLevel Boy;
  var MomWtGain Weight;
  table Married  * (min p10 mean p90 max) , Boy * (MomWtGain Weight);
run;
