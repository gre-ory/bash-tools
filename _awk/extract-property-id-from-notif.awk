BEGIN {}

{ c=""; p=""; }

match( $0, /"chainCode"[^"]*"([^"]*)"/,    group ) { c=group[1] }
match( $0, /"propertyCode"[^"]*"([^"]*)"/, group ) { p=group[1] }

{ 
  if ( c != "" && p != "" ) {
    print c "-" p;
  }
}

END {}