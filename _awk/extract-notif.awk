BEGIN {}

{ v=""; u=""; m=""; b=""; }

match( $0, /\+(hotel\/[^:]*):([^\+]*)\+/,  group ) { u=group[1]; v=group[2] }
match( $0, /HTTP\:([^']*)'/,               group ) { m=group[1] }
match( $0, /BLB\+[^{]*({.*})'/,            group ) { b=group[1] }

{ 
  if ( m != "" && u != "" && v != "" && b != "" ) {
    print m " " v "/" u " - " b;
  }
}

END {}