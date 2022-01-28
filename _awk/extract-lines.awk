BEGIN {
  in_between = 0;
  end_matched = 0;
}
{
  if ( $0 ~ from ) {
    in_between = 1;
  }
  if ( $0 ~ to ) {
    end_matched = 1;  
  } else if ( end_matched ) {
    in_between = 0;  
  }
  if ( in_between ) {
    print $0;
  } 
}