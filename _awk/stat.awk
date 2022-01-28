BEGIN {
  nb = 0;
}

{
  if ( $1 != "null" ) {
    nb = nb + 1;                  
    if ( nb == 1 ) {
      # print " line "NR" >>> "$1
      all[NR]=$0
      tot=$1
      min=$1
      max=$1
    } else {
      # print " line "NR" >>> "$1
      all[NR]=$0
      tot=tot+$1
      if ( $1 > max ) {
        max=$1
      }
      if ( $1 < min ) {
        min=$1
      }
    }
  } else {
    # print " line "NR" >>> "$1
  }
}

END {
  if ( nb > 0 ) {
    avg = int( tot / nb );
  }
  
  asort( all, sorted )
  
  percentile_01=1;
  percentile_05=1;
  percentile_10=1;
  percentile_25=1;
  percentile_50=1;
  percentile_75=1;
  percentile_90=1;
  percentile_95=1;
  percentile_99=1;
  
  if ( nb >= ( 0.5 / 0.01 ) ) {
    percentile_01=int( ( 0.01 * nb ) - 0.5 ) + 1
  }
  if ( nb >= ( 0.5 / 0.05 ) ) {
    percentile_05=int( ( 0.05 * nb ) - 0.5 ) + 1
  } 
  if ( nb >= ( 0.5 / 0.10 ) ) {
    percentile_10=int( ( 0.10 * nb ) - 0.5 ) + 1
  } 
  if ( nb >= ( 0.5 / 0.25 ) ) {
    percentile_25=int( ( 0.25 * nb ) - 0.5 ) + 1
  } 
  if ( nb >= ( 0.5 / 0.50 ) ) {
    percentile_50=int( ( 0.50 * nb ) - 0.5 ) + 1
  } 
  if ( nb >= ( 0.5 / 0.75 ) ) {
    percentile_75=int( ( 0.75 * nb ) - 0.5 ) + 1
  } 
  if ( nb >= ( 0.5 / 0.90 ) ) {
    percentile_90=int( ( 0.90 * nb ) - 0.5 ) + 1
  } 
  if ( nb >= ( 0.5 / 0.95 ) ) {
    percentile_95=int( ( 0.95 * nb ) - 0.5 ) + 1
  } 
  if ( nb >= ( 0.5 / 0.99 ) ) {
    percentile_99=int( ( 0.99 * nb ) - 0.5 ) + 1
  } 
  
  # print "percentile_01 = sorted["percentile_01"] = "sorted[percentile_01]
  # print "percentile_05 = sorted["percentile_05"] = "sorted[percentile_05]
  # print "percentile_10 = sorted["percentile_10"] = "sorted[percentile_10]
  # print "percentile_25 = sorted["percentile_25"] = "sorted[percentile_25]
  # print "percentile_50 = sorted["percentile_50"] = "sorted[percentile_50]
  # print "percentile_75 = sorted["percentile_75"] = "sorted[percentile_75]
  # print "percentile_90 = sorted["percentile_90"] = "sorted[percentile_90]
  # print "percentile_95 = sorted["percentile_95"] = "sorted[percentile_95]
  # print "percentile_99 = sorted["percentile_99"] = "sorted[percentile_99]
  
  print "{"
  print "    \"nb\" : "nb","
  print "    \"tot\" : "tot","
  print "    \"min\" : "min","
  print "    \"avg\" : "avg","
  print "    \"max\" : "max","
  print "    \"percentile\" : {"
  print "        \"01\" : "sorted[percentile_01]","
  print "        \"05\" : "sorted[percentile_05]","
  print "        \"10\" : "sorted[percentile_10]","
  print "        \"25\" : "sorted[percentile_25]","
  print "        \"50\" : "sorted[percentile_50]","
  print "        \"75\" : "sorted[percentile_75]","
  print "        \"90\" : "sorted[percentile_90]","
  print "        \"95\" : "sorted[percentile_95]","
  print "        \"99\" : "sorted[percentile_99]
  print "    }"
  print "}"
}