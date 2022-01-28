BEGIN {
  # print "count by group of " n;
  threshold = n - 1;
  count = 0;
  
}
function time2int( t ) {
  return substr(t, 1, 2)*3600+substr(t, 4, 2)*60+substr(t, 7, 2);
}
function int2time( i ) {
  h = int( i / 3600 )
  m = int( ( i - h * 3600 ) / 60 )
  s = i - ( h * 3600 ) - ( m * 60 ) 
  return sprintf("%02d", h) ":" sprintf("%02d", m) ":" sprintf("%02d", s)
}
{
  time = $1;
  second = time2int( time );
}
NR == 1 {
  threshold = ( ( ( ( second - ( second % n ) ) / n ) + 1 ) * n ) - 1;
  # print "threshold: " threshold;
}
{
  while ( second > threshold ) {
    print int2time(threshold-n+1) "-" int2time(threshold) " " count " " uniq " " ( count - uniq );
    threshold += n;
    count = 0;
    delete values;
    uniq = 0;    
  }
  count += 1;
  if ( $2 in values ) {
    values[$2] += 1;
  } else {
    values[$2] = 1;
    uniq += 1;
  }
}
END {
  print int2time(threshold-n+1) "-" int2time(threshold) " " count " " uniq " " ( count - uniq );
}