
match( $0, /\[*([0-9][0-9][0-9][0-9])\/([0-9][0-9])\/([0-9][0-9]) ([0-9][0-9]\:[0-9][0-9]\:[0-9][0-9])\..*Inbound Message/, ary ) {
    NOTIF_DATE=ary[1]"-"ary[2]"-"ary[3]
    NOTIF_TIME=ary[4]
    if ( v == 1 ) {
		print " ----- NOTIF_DATE : " NOTIF_DATE > "/dev/stderr"
		print " ----- NOTIF_TIME : " NOTIF_TIME > "/dev/stderr"
	}
}

match( $0, /Address\: .*\/changes\/notifications\/([a-zA-Z0-9]*)/, ary ) {
    NOTIF_CLIENT=ary[1]
    if ( v == 1 ) {
		print " ----- NOTIF_CLIENT : " NOTIF_CLIENT > "/dev/stderr"
	}
}


{
    if ( match( $0, /Payload: {"data":({.*)}}/, ary ) ) {
        NOTIF_JSON=ary[1]
        if ( v == 1 ) {
            print " ----- NOTIF_JSON : " NOTIF_JSON > "/dev/stderr"
        }
    } else if ( match( $0, /Payload: ({.*)}/, ary ) ) {
        NOTIF_JSON=ary[1]
        if ( v == 1 ) {
            print " ----- NOTIF_JSON : " NOTIF_JSON > "/dev/stderr"
        }
    }

    if ( NOTIF_JSON != "" ) {
        print NOTIF_JSON",\"client\":\""NOTIF_CLIENT"\",\"date\":\""NOTIF_DATE"\",\"time\":\""NOTIF_TIME"\"}"
        if ( v == 1 ) {
            print " ------------------------- " > "/dev/stderr"
        }
        NOTIF_JSON=""
        NOTIF_CLIENT=""
        NOTIF_DATE=""
        NOTIF_TIME=""
    }
}

