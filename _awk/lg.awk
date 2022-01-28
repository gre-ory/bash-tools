BEGIN {
  if ( color ) {
    DATE_COLOR="\033[1m\033[34m"
    TIME_COLOR="\033[1m\033[36m"
    ERROR_COLOR="\033[1m\033[31m"
    WARN_COLOR="\033[1m\033[33m"
    NOT_COLOR="\033[1m\033[35m"
    STAT_COLOR="\033[1m\033[38;5;243m"
    RESET_COLOR="\033[0m"    
  } else {
    DATE_COLOR=""
    TIME_COLOR=""
    ERROR_COLOR=""
    WARNING_COLOR=""
    NOT_COLOR=""
    STAT_COLOR="" 
    RESET_COLOR=""   
  }
}

function print_line( line, simplify ) {

    # clean

    line = gensub( /-deployment/, "", "g", line );
    line = gensub( / hcr-/, " ", "g", line );

    # color

    line = gensub( / (WARN ) /, " "WARN_COLOR"\\1", "g", line );
    line = gensub( / (ERROR ) /, " "ERROR_COLOR"\\1", "g", line );
    line = gensub( / (NOT [^ ]* <)/, " "NOT_COLOR"\\1", "g", line );
    line = gensub( / (STAT ) /, " "STAT_COLOR"\\1", "g", line );

    # simplify if requested

    if ( simplify ) {

      # simplify date
      line = gensub( /[0-9][0-9][0-9][0-9]\/([0-9][0-9]\/[0-9][0-9])/, "\\1", "", line );

      # remove before file
      line = gensub( /([0-9][0-9]:[0-9][0-9]:[0-9][0-9]\.[0-9][0-9][0-9][^ ]*) [^<]*</, "\\1 <", "", line );

      # remove TID
      line = gensub( / TID#[0-9]*/, "", "", line );    

    }

    print line
}

{
  if ( $0 ~ /^\[?([0-9][0-9][0-9][0-9]\/[0-9][0-9]\/[0-9][0-9])/ ) {

    # clean
    $0 = gensub( /^\[(.*)\]/, "\\1", "g", $0 );
  
    # otf pattern
    $0 = gensub( /^\[?([0-9][0-9][0-9][0-9]\/[0-9][0-9]\/[0-9][0-9]) ([0-9][0-9]:[0-9][0-9]:[0-9][0-9].[0-9][0-9][0-9])[0-9][0-9][0-9] [a-zA-Z0-9:/-]*\/(.*)-[a-zA-Z0-9]*-([a-zA-Z0-9]*) ([^#]*)#[^# ]* [A-Z]* ([A-Z]*) [^<]*<([^# >\.]*\.[^# >\.]*#[0-9]*) TID#([0-9]*)>/, " "DATE_COLOR"\\1 \\3 \\4 TID.\\8"RESET_COLOR" "TIME_COLOR"\\2"RESET_COLOR" \\6 \\5 <\\7>", "g", $0 );
    
    # ojf pattern
    $0 = gensub( /^\[?([0-9][0-9][0-9][0-9]\/[0-9][0-9]\/[0-9][0-9]) ([0-9][0-9]:[0-9][0-9]:[0-9][0-9].[0-9][0-9][0-9])[0-9][0-9][0-9] [a-zA-Z0-9:/-]*\/(.*)-[a-zA-Z0-9]*-([a-zA-Z0-9]*) ([^#]*)#[^# ]* [A-Z]* ([A-Z]*) <[a-zA-Z0-9\.]*\.([a-zA-Z0-9]*)#[0-9]* TID#([0-9]*)>( \[PFX:[^\]]*\])*/, " "DATE_COLOR"\\1 \\3 \\4 TID.\\8"RESET_COLOR" "TIME_COLOR"\\2"RESET_COLOR" \\6 \\5 <\\7>", "g", $0 );

    # generic pattern
    $0 = gensub( /^\[?([0-9][0-9][0-9][0-9]\/[0-9][0-9]\/[0-9][0-9]) ([0-9][0-9]:[0-9][0-9]:[0-9][0-9].[0-9][0-9][0-9])[0-9][0-9][0-9] [a-zA-Z0-9:/-]*\/(.*)-[a-zA-Z0-9]*-([a-zA-Z0-9]*) ([^#]*)#[^# ]* [A-Z]* ([A-Z]*)/, " "GEN DATE_COLOR"\\1 \\3 \\4"RESET_COLOR" "TIME_COLOR"\\2"RESET_COLOR" \\6 \\5", "g", $0 );
    $0 = gensub( /^\[?([0-9][0-9][0-9][0-9]\/[0-9][0-9]\/[0-9][0-9]) ([0-9][0-9]:[0-9][0-9]:[0-9][0-9].[0-9][0-9][0-9])[0-9][0-9][0-9] [a-zA-Z0-9:/-]*\/(.*)-[a-zA-Z0-9]*-([a-zA-Z0-9]*) /, " "GEN DATE_COLOR"\\1 \\3"RESET_COLOR" "TIME_COLOR"\\2"RESET_COLOR" ", "g", $0 );

    # time pattern
    $0 = gensub( /^\[?([0-9][0-9][0-9][0-9]\/[0-9][0-9]\/[0-9][0-9]) ([0-9][0-9]:[0-9][0-9]:[0-9][0-9].[0-9][0-9][0-9])[0-9][0-9][0-9] /, " "DATE_COLOR"\\1"RESET_COLOR" "TIME_COLOR"\\2"RESET_COLOR" ", "g", $0 );

    print_line( $0, simplify );
    
  } else if ( $0 ~ /^\]/ ) {
    
    # discard
    
  } else if ( $0 ~ /^\{/ ) {
    
    # json pattern
    $0 = gensub( /^.*"kIndexKey_TimeStamp":"([0-9][0-9][0-9][0-9]\/[0-9][0-9]\/[0-9][0-9]) ([0-9][0-9]:[0-9][0-9]:[0-9][0-9].[0-9][0-9][0-9])[0-9][0-9][0-9]", "kIndexKey_HostName":"[a-zA-Z0-9:/-]*\/(.*)-[a-zA-Z0-9]*-([a-zA-Z0-9]*)", "kIndexKey_AppID":"([^"]*)#[0-9]*", "kIndexKey_TrcGroup": "[^"]*", "kIndexKey_TrcLevel": "([^"]*)", "discrim": "[^"]*", "kIndexKey_SrcFile": "([^"]*)", "kIndexKey_ThreadID": "([^"]*)" }, "content": (\{.*\}) \}/, " "DATE_COLOR"\\1 \\3 \\4 TID.\\8"RESET_COLOR" "TIME_COLOR"\\2"RESET_COLOR" \\6 \\5 <\\7> \\9", "g", $0 );
    
    print_line( $0, simplify );

  } else {
  
    print "            " $0
    
  }
}
