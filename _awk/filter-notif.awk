BEGIN {
    FS=","
    FIRST=1
    if ( d != "" ) {
        split( d, s, "-" );
        DATE_TIME = mktime( sprintf( "%d %d %d 0 0 0 0", s[1], s[2], s[3] ) );
    }
}

{
    MATCH=1

    NOTIF_DATE=$1
    NOTIF_TIME=$2
    NOTIF_TYPE=$3
    NOTIF_CHAIN=$4
    NOTIF_PROPERTY=$5
    EVENT_TYPE=$6
    EVENT_START=$7
    EVENT_END=$8
    EVENT_RATEPLAN=$9
    EVENT_PRICEGRID=$10
    EVENT_THRESHOLD=$11

    EVENT_HOTEL=NOTIF_CHAIN"-"NOTIF_PROPERTY
    EVENT_PERIOD=""
    EVENT_EXTRA=""

    # filter hotel ( if provided )

    if ( NOTIF_PROPERTY != "" && h != "" && h != NOTIF_PROPERTY ) {
        MATCH=0
    }

    # filter event type ( if provided )

    if ( EVENT_TYPE != "" && t != "" && t != EVENT_TYPE ) {
        MATCH=0
    }

    # event period

    if ( EVENT_START != "" || EVENT_END != "" ) {
        EVENT_PERIOD=EVENT_START" - "EVENT_END

        # filter ( if provided )

        if ( d != "" ) {

            # start date

            if ( EVENT_START != "" ) {
                split( EVENT_START, s, "-" );
                EVENT_START_TIME = mktime( sprintf( "%d %d %d 0 0 0 0", s[1], s[2], s[3] ) );

                # extend by 13 days 

                EXTENDEX_START_TIME = EVENT_START_TIME - ( 13 * 24 * 60 * 60 )

                if ( DATE_TIME < EXTENDEX_START_TIME ) {
                    MATCH=0
                }
            }

            # end date

            if ( EVENT_END != "" ) {
                split( EVENT_END, s, "-" );
                EVENT_END_TIME = mktime( sprintf( "%d %d %d 0 0 0 0", s[1], s[2], s[3] ) );
                if ( EVENT_END_TIME < DATE_TIME ) {
                    MATCH=0
                }
            }
        }
    }

    # filter event rate plan code ( if provided )

    if ( EVENT_RATEPLAN != "" && r != "" && r != EVENT_RATEPLAN ) {
        MATCH=0
    }

    # filter event price grid code ( if provided )

    if ( EVENT_PRICEGRID != "" && p != "" && p != EVENT_PRICEGRID ) {
        MATCH=0
    }

    # event threshold

    if ( EVENT_THRESHOLD != "" ) {
        EVENT_EXTRA="threshold: "EVENT_THRESHOLD
    }

    if ( MATCH == 1 ) {
        NOTIF_HIGHLIGHT="*"
    } else {
        NOTIF_HIGHLIGHT=""
    }

    if ( a == 1 || MATCH == 1 ) {
        if ( FIRST == 1 ) {
            FIRST=0
            printf "| %-1s | %-10s %-8s | %-10s | %-10s | %-20s | %-23s | %-10s | %-10s | \n", " ", "time", "", "notif", "property", "type", "period", "rateplan", "pricegrid"
            print "--------------------------------------------------------------------------------------------------------------------------------" 
        }    
        printf "| %-1s | %-10s %-8s | %-10s | %-10s | %-20s | %-23s | %-10s | %-10s | \n", NOTIF_HIGHLIGHT, NOTIF_DATE, NOTIF_TIME, NOTIF_TYPE, EVENT_HOTEL, EVENT_TYPE, EVENT_PERIOD, EVENT_RATEPLAN, EVENT_PRICEGRID
        if ( EVENT_EXTRA != "" ) {
            printf "| %-1s | %-10s %-8s |  > %-95s | \n", "", "", "", EVENT_EXTRA
        }
    }
}