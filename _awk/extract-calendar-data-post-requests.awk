BEGIN {

	TAB = "  "
	
	COUNT=0;
	OUTPUT = "";
	OUTPUT = OUTPUT "{";
	OUTPUT = OUTPUT "\n  \"transactions\":[";
	SEPARATOR="";
	
	MATCH_URL=0;
	RECORD_BODY=0;
	FLUSH_IN_OUTPUT=0;
	MATCH_RATEPLAN_CODE=0;
	
	URL="";
	PARAMETERS="";
	EVENT_ID="";
	AVAIL_REQUEST="";
	VERSION="";
	BODY="";

	if ( n == "" ) {
		n = 0; // 0 means infinite
	}
}

( n == 0 || COUNT < n ) && match( $0, /\/calendar-data\//, ary ) {
	reset();
}

( n == 0 || COUNT < n ) && match( $0, /POST.*\/calendar-data\/(.*)\?(.*) HTTP/, ary ) {
	#print " ----- debug : url : " $0;
	MATCH_URL=1;
	URL=ary[1];
	PARAMETERS=ary[2];
}

( n == 0 || COUNT < n ) && match( $0, /RPWREQ.*\/calendar-data\/([^:]*):[^:]*:[^:]*:([^\+]*)\+HTTP\:POST/, ary ) {
	#print " ----- ----- debug : url : " $0;
	MATCH_URL=1;	
	URL=ary[1];
	PARAMETERS=ary[2];
}

( MATCH_URL == 1 ) && match( $0, /Ama-Api-Version\:[ ]*([0-9]+(\.[0-9]+)*)/, ary ) {
	#print " ----- debug : version : " $0;
	VERSION=ary[1];
	# print " ----- debug : VERSION : " VERSION;
}

( MATCH_URL == 1 ) && match( $0, /Ama-Change-Event-Id\:[ ]*([a-zA-Z0-9\-]+)/, ary ) {
	#print " ----- debug : event-id : " $0;
	EVENT_ID=ary[1];
	# print " ----- debug : EVENT_ID : " EVENT_ID;
}

( MATCH_URL == 1 ) && match( $0, /returnAvailabilityDetails".*:.*(true|false)/, ary ) {
	#print " ----- debug : parameter : " $0;
	AVAIL_REQUEST=ary[1];
	# print " ----- debug : AVAIL_REQUEST : " AVAIL_REQUEST;
}

( MATCH_URL == 1 ) && /^\}/ && ( RECORD_BODY == 1 ) {
	#print " ----- debug : body end : " $0;
	end_of_body();
}

( MATCH_URL == 1 ) && /\}'UNT/ && ( RECORD_BODY == 1 ) {
	#print " ----- debug : body end : " $0;
	end_of_body();
}

( RECORD_BODY == 1 ) {
	#print " ----- debug : body : " $0;
	BODY="" BODY "\n" TAB TAB TAB $0;
}

( RECORD_BODY == 1 ) && $0 ~ r {
	MATCH_RATEPLAN_CODE=1;
}

( MATCH_URL == 1 ) && /^\{/ {
	#print " ----- debug : body start : " $0;
	start_of_body();
}

( MATCH_URL == 1 ) && /BLB\+[^\+]*\+[^\+]*\+\{/ {
	#print " ----- debug : body start : " $0; 
	start_of_body();
}

function start_of_body() {
	RECORD_BODY=1;
	BODY="{";
}

function end_of_body() {
	
	BODY=BODY "}";

	if ( AVAIL_REQUEST == "" ) {
		if ( PARAMETERS ~ "view=availabilityDetails" ) {
			if ( v == 1 ) {
				print " ----- parameters : AVAIL_REQUEST : " AVAIL_REQUEST " <<< view=availabilityDetails" > "/dev/stderr"	
			}
			AVAIL_REQUEST="true"
		}
		if ( PARAMETERS ~ "view=pricingDetails" ) {
			if ( v == 1 ) {
				print " ----- parameters : AVAIL_REQUEST : " AVAIL_REQUEST " <<< view=pricingDetails" > "/dev/stderr"	
			}
			AVAIL_REQUEST="false"
		}		
	}

	MATCH_E=( e == "" || EVENT_ID ~ e || ( e == "UNDEF" && EVENT_ID == "" ) );
	MATCH_A=( a == "" || a == AVAIL_REQUEST );
	MATCH_R=( r == "" || MATCH_RATEPLAN_CODE == 1 );
	
	if ( v == 1 ) {
		print " ------------------------- " > "/dev/stderr"
		print " ----- body : EVENT_ID : " MATCH_E " - " e " - " EVENT_ID > "/dev/stderr"
		print " ----- body : AVAIL_REQUEST : " MATCH_A " - " a " - " AVAIL_REQUEST > "/dev/stderr"
		print " ----- body : MATCH_R : " MATCH_R " - " r " - " MATCH_RATEPLAN_CODE > "/dev/stderr"
		print " ----- body : URL : " ( URL != "" ) " - " URL > "/dev/stderr"
		print " ----- body : VERSION : " ( VERSION != "" ) " - " VERSION > "/dev/stderr"
		print " ----- body : PARAMETERS : " ( PARAMETERS != "" ) " - " PARAMETERS > "/dev/stderr"
		print " ----- body : BODY : " ( BODY != "" ) " - " $0 > "/dev/stderr"
	}
	
	if ( MATCH_E && MATCH_A && MATCH_R && URL != "" && VERSION != "" && PARAMETERS != "" && BODY != "" ) {

		MATCHING_DATE=1
		if ( d != "" ) {
			MATCHING_DATE=0
			# print "filtering for date " d "..." > "/dev/stderr"
			if ( match( PARAMETERS, /start_date=([0-9][0-9][0-9][0-9]\-[0-9][0-9]\-[0-9][0-9])/, ary ) ) {
				START_DATE=ary[1]
			}
			if ( match( PARAMETERS, /end_date=([0-9][0-9][0-9][0-9]\-[0-9][0-9]\-[0-9][0-9])/, ary ) ) {
				END_DATE=ary[1]
			}
			if ( START_DATE != "" && END_DATE != "" ) {
				# print "comparing date " d " with period " START_DATE " - " END_DATE > "/dev/stderr"
				
				split( START_DATE, s, "-" );
				START_TIME = mktime( sprintf( "%d %d %d 0 0 0 0", s[1], s[2], s[3] ) );
				
				split( d, s, "-" );
				DATE_TIME = mktime( sprintf( "%d %d %d 0 0 0 0", s[1], s[2], s[3] ) );
				
				split( END_DATE, s, "-" );
				END_TIME = mktime( sprintf( "%d %d %d 0 0 0 0", s[1], s[2], s[3] ) );
				
				if ( START_TIME <= DATE_TIME && DATE_TIME <= END_TIME ) {
					# print "matching date " d " with period " START_DATE " - " END_DATE > "/dev/stderr"
					MATCHING_DATE=1
				}
			}
		}

		if ( v == 1 ) {
			print " ----- body : MATCHING_DATE : " MATCHING_DATE " - " d > "/dev/stderr"
		}

		if ( MATCHING_DATE ) {
			COUNT=COUNT+1;
			if ( v == 1 ) {
				print " ----- body : COUNT : " COUNT > "/dev/stderr"
			}

			OUTPUT = "" OUTPUT "" SEPARATOR "{";
			OUTPUT = "" OUTPUT "\n" TAB TAB "\"request\": {";
			OUTPUT = "" OUTPUT "\n" TAB TAB TAB "\"url\":\"" URL "\",";
			OUTPUT = "" OUTPUT "\n" TAB TAB TAB "\"parameters\":\"" PARAMETERS "\",";
			OUTPUT = "" OUTPUT "\n" TAB TAB TAB "\"headers\":{";
			OUTPUT = "" OUTPUT "\n" TAB TAB TAB TAB "\"Ama-Api-Version\":\"" VERSION "\",";
			if ( EVENT_ID == "" ) {
				OUTPUT = "" OUTPUT "\n" TAB TAB TAB TAB "\"Ama-Change-Event-Id\":\"UNDEF\"";
			} else {
				OUTPUT = "" OUTPUT "\n" TAB TAB TAB TAB "\"Ama-Change-Event-Id\":\"" EVENT_ID "\"";
			}
			OUTPUT = "" OUTPUT "\n" TAB TAB TAB "},";
			OUTPUT = "" OUTPUT "\n" TAB TAB TAB "\"body\":" BODY "";
			OUTPUT = "" OUTPUT "\n" TAB TAB "}";
			OUTPUT = "" OUTPUT "\n" TAB "}";

			SEPARATOR=",";
		}
	}
	
	reset();
}

function reset() {

	if ( v == 1 ) {
		print " --------------------------------------------------------------------------- " > "/dev/stderr"
	}
	
	MATCH_URL=0;	
	RECORD_BODY=0;
	MATCH_RATEPLAN_CODE=0;
	
	URL="";
	PARAMETERS="";
	VERSION="";
	EVENT_ID="";
	AVAIL_REQUEST="";
	BODY="";
	
}

END {
	OUTPUT = "" OUTPUT "]"
	OUTPUT = "" OUTPUT "\n}"
	print OUTPUT
}