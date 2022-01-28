{
  # if new ulf line...
  if ( $0 ~ /^\[[0-9][0-9][0-9][0-9]\/[0-9][0-9]\[0-9][0-9] / ) {
    if ( match ) {
      if ( show_line_number ) {
      } else {
        for ( i=1; i<=length(capture); ++i ) {
          print capture[i]
        }
      }
    }
    delete capture
  }
  if ( $0 ~ match_pattern ) {
    match = 1;
  }
  if ( show_line_number ) {
    line_number=NR
  } else { 
    capture[length(capture)+1] = $0;
  }
  
}
END {
  if ( match ) {
    for ( i=1; i<=length(capture); ++i ) {
      print capture[i]
    }
  }
}