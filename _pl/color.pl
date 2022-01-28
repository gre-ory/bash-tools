#!/usr/bin/perl

use strict;

my $usage = "usage: cat <file> | color.pl [<filter>]";

#
# Some useful color codes, see end of file for more.
#
# ANSI Color Codes in brief:
#          0        to restore default color
#          1        for brighter colors
#          4        for underlined text
#          5        for flashing text
#         30        for black foreground
#         31        for red foreground
#         32        for green foreground
#         33        for yellow (or brown) foreground
#         34        for blue foreground
#         35        for purple foreground
#         36        for cyan foreground
#         37        for white (or gray) foreground
#         40        for black background
#         41        for red background
#         42        for green background
#         43        for yellow (or brown) background
#         44        for blue background
#         45        for purple background
#         46        for cyan background
#         47        for white (or gray) background
# you use the above codes together with an escape sequence 
# like this (replace the '#' with the colour code of your choice) : \e[#m
# Once you've used an escape all subsequent text will be affected 
# until you use the reset escape \e[0m

my $col_ltgray =       "\e[37m";
my $col_purple =       "\e[35m";
my $col_red =          "\e[31m";
my $col_green =        "\e[32m";
my $col_cyan =         "\e[36m";
my $col_blue =         "\e[34m";
my $col_brown =        "\e[33m";
my $col_norm =	       "\e[00m";
my $col_background =   "\e[07m";
my $col_brighten =     "\e[01m";
my $col_underline =    "\e[04m";
my $col_blink =        "\e[05m";
my $col_yellow =       "\033[33m";

my $col_date   = "$col_norm$col_blue";
my $col_time   = "$col_norm$col_cyan";
my $col_host   = "$col_norm$col_blue";
my $col_lvl    = "$col_norm$col_cyan";
my $col_app    = "$col_norm$col_cyan";
my $col_grp    = "$col_norm$col_cyan";

my $col_dbg    = "$col_norm$col_ltgray";
my $col_sta    = "$col_brighten$col_ltgray";
my $col_inf    = "$col_norm$col_ltgray";
my $col_not    = "$col_norm$col_ltgray";
my $col_log    = "$col_norm$col_ltgray";
my $col_wrn    = "$col_brighten$col_yellow";
my $col_err    = "$col_brighten$col_red";

# help #####

if ( defined $ARGV[0] && $ARGV[0] eq "--help" ) {
    print "$usage \n";
    exit;
}

# arguments #####

my $filter = "";

foreach my $arg(@ARGV) {
    if ( $arg ne "" ) {
        if ( $arg eq "--help" ) {
            print "$usage \n";
            exit;
        } else {
            if ( $filter ne "" && $filter ne $arg ) {
                die "error: filter already set!";
            } else {
                $filter = $arg;
            }
        }
    }
}

# pattern #####

# 2019/10/15 12:51:36.263516 hcr-cde-services-deployment-19-qz00f CDE_AHP#0-514 APP ERROR <com.amadeus.hotel.cde.service.EventLoggerService#0 TID#232> 
my $ojf_date   = "([0-9]{4}\/[0-9]{2}\/[0-9]{2})"; # >>> 1
my $ojf_time   = "([0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{3})[0-9]{3}"; # >>> 2
my $ojf_host   = "([a-zA-Z0-9]+\-)*([a-zA-Z0-9]+)"; # >>> 3 & 4
my $ojf_be     = "[a-zA-Z0-9\_\#\-]*";
my $ojf_app    = "[A-Z_]*";
my $ojf_lvl    = "[A-Z]*";
my $ojf_file   = "<([^\.]+\.)+([^#]+)#[0-9]+ (TID#[0-9]+)>";

# back-end
# 2019/11/25 10:08:01.012797 internal-pricing-deployment-22-t9jvl SHP_Prc#2-1 MDW INFO <MetricsTimerSuscriber.cpp#42 TID#13> Sending metrics of BE [BETM733N2QK1E5] - triggered by Timer [4]]
# SI
# 2019/11/15 20:07:00.885856 esb-3-q274l SRVM-1 Trace name: MSG

my $trc_log   = "[a-zA-Z0-9\_\.\-]*\:";
my $trc_date  = "([0-9]{4}\/[0-9]{2}\/[0-9]{2})"; # >>> 1
my $trc_time  = "([0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{3})[0-9]{3}"; # >>> 2
my $trc_host  = "[a-z0-9]*";
my $trc_be    = "[a-zA-Z0-9\_\#\-]*";
my $trc_group = "[A-Z]{2,4}";
my $trc_lvl   = "[A-Z]*";
my $trc_app   = "[A-Z_]*";
my $trc_file  = "";
my $trc_pfx   = "\[[a-zA-Z0-9]*\: [a-zA-Z0-9]*\]";

# level #####

my $lvl_dbg = "DBG|DEBUG|TST";
my $lvl_sta = "STAT";
my $lvl_inf = "INFO";
my $lvl_not = "NOT";
my $lvl_wrn = "WARN|WARNING";
my $lvl_err = "FATAL|CRIT|ERROR|SEVERE";

my $tab = "                    ";

my $skip = 0;
my $col_last   = "";
my $lvl_last   = "";

# read from stdin

while ( my $line = <STDIN> ) {
    
    if ( $line =~ /^ *$/ ) {
        
        # empty line
        # print $line;
        
    } else {
    
        if ( $line =~ /$trc_date $trc_time / ) {
            if ( $filter ne "" ) {
                if ( $line =~ /$filter/ ) {
                    # match the filter
                    $skip = 0;
                } else {
                    # unmatch the filter
                    $skip = 1;
                }
            } else {
                # display all line by default
                $skip = 0;
            }
        } else {
            # multi line log >>> keep $skip value
            $line = "$col_last$tab$line"; 
        }

        if ( $skip eq 1 ) {  
            
            # skip line
            
        } else {
            
            # pre clean
            
            $line =~ s/\[[0-9]*\/\] //;
                    
            # header

            #$line =~ s/^($trc_date) ($trc_time) ($trc_host )?($trc_group )?($trc_lvl )?($trc_app )?(<[a-zA-Z0-9]*\.[a-zA-Z0-9]*#?[0-9]* ?[a-zA-Z0-9]*#?[0-9]*> )?(\[[a-zA-Z0-9]*\: [a-zA-Z0-9]*\] )?/${col_time} ${3}     ${6}${9}${8}/;
            
            # level

            # $col_last = $col_log;
            
            if ( $line =~ / (${lvl_err}) / ) {
                $col_last = $col_err;
                $lvl_last = "ERR";
            }
            elsif ( $line =~ / (${lvl_wrn}) / ) {
                $col_last = $col_wrn;
                $lvl_last = "WRN";
            }
            elsif ( $line =~ / (${lvl_inf}) / ) {
                $col_last = $col_inf;
                $lvl_last = "INF";
            }
            elsif ( $line =~ / (${lvl_sta}) / ) {
                $col_last = $col_sta;
                $lvl_last = "STA";
            }
            elsif ( $line =~ / (${lvl_dbg}) / ) {
                $col_last = $col_dbg;
                $lvl_last = "DBG";
            }
            elsif ( $line =~ / (${lvl_not}) / ) {
                $col_last = $col_not;
                $lvl_last = "NOT";
            }
            elsif ( $line =~ /$trc_date $trc_time / ) {
                $col_last = $col_log;
                $lvl_last = "---";
            }
            
            # header

            if ( $line =~ /hcr-cde-services/ ) {          
              # strange >>> ${5}${6}                                              
              $line =~ s/^.*$ojf_date $ojf_time $ojf_host $ojf_be $ojf_app $ojf_lvl $ojf_file (.*)?/ ${col_date}${1} ${col_host}${4} ${7} ${col_time}${2} ${col_lvl}${lvl_last}${col_last} <${5}${6}> ${8}/;
            } else {
              # $line =~ s/^($trc_log)?($trc_date) ($trc_time) ($trc_host )?($trc_be)?($trc_group )?($trc_lvl )?($trc_app )?(<[a-zA-Z0-9_]*\.[a-zA-Z0-9]*#?[0-9]* ?[a-zA-Z0-9]*#?[0-9]*> )?(\[[a-zA-Z0-9]*\: [a-zA-Z0-9]*\] )?/${col_time} ${3} ${lvl_last}${col_last} ${9}${8}/;
              # $line =~ s/^(.*) ($trc_time) ($trc_host )?($trc_be )?($trc_group )?($trc_lvl )?($trc_app )?(<[a-zA-Z0-9_]*\.[a-zA-Z0-9]*#?[0-9]* ?[a-zA-Z0-9]*#?[0-9]*> )?(\[[a-zA-Z0-9]*\: [a-zA-Z0-9]*\] )?/${col_time} ${2} ${lvl_last}${col_last} ${8}/;
              $line =~ s/^.*$trc_date $trc_time $trc_host $trc_be $trc_group $trc_lvl $trc_app (<[a-zA-Z0-9_]*\.[a-zA-Z0-9]*#?[0-9]* ?[a-zA-Z0-9]*#?[0-9]*> )?(\[[a-zA-Z0-9]*\: [a-zA-Z0-9]*\] )?/${col_time} ${2} ${lvl_last}${col_last} ${8}/;
            }
            
            
             
            
        
            # highlight the filter
            
            if ( $filter ne "" ) {
               $line =~ s/($filter)/${col_brighten}$1${col_last}/;
            }
            
            # post clean
            
            $line =~ s/ \[PFX\: / [/;
            # $line =~ s/ TID#[0-9]+>/>/;
            $line =~ s/> DBG /> /;
            $line =~ s/\[[0-9A-Z\:\-\$\#]*\] //;

            print $line;
            
        }
        
    }
    
}

print $col_norm;

# UNUSED:
#
#%colors = (
#    'black'     => "\e[30m",
#    'red'       => "\e[31m",
#    'green'     => "\e[32m",
#    'yellow'    => "\e[33m",
#    'blue'      => "\e[34m",
#    'magenta'   => "\e[35m",
#    'purple'    => "\e[35m",
#    'cyan'      => "\e[36m",
#    'white'     => "\e[37m",
#    'darkgray'  => "\e[30m");

