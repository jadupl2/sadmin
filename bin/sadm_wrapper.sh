#! /usr/bin/env bash
# ==================================================================================================
# Title         :  sadm_wrapper.sh
# Version       :  1.6
# Author        :  Jacques Duplessis
# Date          :  2018_01_10
# Requires      :  sh and SADMIN Library
# Description   :  If you want to use SADM Tools but don't want to modify your script, then this
#                  script is for you.
#                  You will need to run this script and pass as a parameter the fully qualify path
#                    name of your script.
#
#                  Example : 
#                  Let's say you are on host 'server1' and you want to run a script name 'test.sh' 
#                  located in $SADMIN/bin you would run it like this:
#
#                       # $SADMIN/bin/sadm_wrapper.sh "$SADMIN/usr/bin/sadm_test.sh"
#
#                   After execution of your script you could check the log generated :
#
#                       # cat $SADMIN/log/${ServerName}_sadm_test.log
#
#                   Also you could see if your script succeeded and see starting, ending 
#                     and execution time 
#
#                       # cat $SADMIN/dat/rch/${ServerName}_sadm_test.rch
#                           server1 2018.01.07 22:30:03 .......... ........ ........ test 2
#                           server1 2018.01.07 22:30:03 2018.01.07 22:39:03 00:09:00 test 0
#       
#                       Every time you run a script with the SADM Tools two lines are written the
#                       'rch' (Return Code History) file. One line when the script is started and
#                       one line when it terminate. The Status code at the end of the line indicate
#                       that :
#                           0 = You Script as terminated with success.
#                           1 = Your Script as terminated with Error
#                           2 = Your Script is running.
#                      
#                       By looking at the last line of the 'rch' file we can see that the script
#                       ran on 'server1', started on the 7th January 2018 at 22:30:03, finished 
#                       on the 7th January 2018 at 22:39:03, total execution time is 9 seconds,
#                       the script name is 'test' and that it terminate with success (Return an
#                       exit code of 0 to sadm_wrapper.sh).
#
# ==================================================================================================
# Changelog
# 2018_01_09 lib v1.5 New Version - Script Restructure, Usage Instructions & Work with new Library
# 2018_09_19 lib v1.6 Update for Alert Group and new LIbrary
# 2020_04_02 lib v1.7 Replace function sadm_writelog() with N/L incl. by sadm_write() No N/L Incl.
# 2023_07_14 lib v1.7 Update with latest SADMIN section(v1.56).
#@2026_12_09 lib v1.8 Update with latest SADMIN section(v1.62).
# ==================================================================================================
#
trap 'sadm_stop 0; exit 0' 2                                            # INTERCEPT The Control-C
#set -x




                                                                                          
# ---------   S T A R T   O F   S A D M I N   R E Q U I R E D   C O D E   S E C T I O N  -----------
# v1.62 - Setup Global Variables and load the SADMIN standard library $SADMIN/lib/sadmlib_std.sh.
#       - To use SADMIN scripting tools, this section MUST be present near the top of your code.    
#
# Make sure environment variable 'SADMIN' is defined, if it's not, exit with error message.
if [ -r /etc/environment ] && [ -z "$SADMIN" ] ; then source /etc/environment ; fi 
if [ -z "$SADMIN" ]                                        # Advise user, SADMIN Env. Var. is a MUST
   then printf "\n[ ERROR ] Set 'SADMIN' environment variable to the install directory." 
        printf "\n  - Add a line similar to 'SADMIN=/opt/sadmin' in /etc/environment." 
        exit 1 
fi 
if [ ! -r "$SADMIN/lib/sadmlib_std.sh" ]                   # If SADMIN shell library doesn't exist 
   then printf "\n[ ERROR ] SADMIN library '$SADMIN/lib/sadmlib_std.sh' can't be found.\n" ; exit 1 
fi 

# SADMIN Section of your program that is shared with SADMIN Bash Library.
export SADM_HOSTNAME=$(hostname -s)                        # Host name without Domain Name
export SADM_OS_TYPE=$(uname -s|tr '[:lower:]' '[:upper:]') # Return LINUX,AIX,DARWIN,SUNOS 
export SADM_USERNAME=$(id -un)                             # Current user name.
export SADM_DEBUG=0                                        # Debug Level(0-9), 0 = NoDebug
export SADM_EXIT_CODE=0                                    # Pgm. Default Exit Code
export SADM_PN=$(basename "$0")                            # Script name(with extension)
export SADM_INST="${SADM_PN%.*}"                           # Script name(without extension)
export SADM_TPID="$$"                                      # Script Process ID.

export SADM_VER='1.8'                                      # Script version number
export SADM_DESC="Want to use SADM Tools but don't want to modify your script, this is for you."
export SADM_ROOT_ONLY="N"                                  # Pgm. run only by root ? [Y] or [N]
export SADM_SERVER_ONLY="N"                                # Pgm. run only on SADMIN server? [Y]/[N]
export SADM_GROUP_ONLY='N'                                 # Pgm. run only if usr part of SADMIN Grp
export SADM_MULTIPLE_EXEC="N"                              # Can Run Simultaneous copy of script Y/N
export SADM_QUIET="N"                                      # Y=HideMsg & Error#  N=Show Msg & Error#
export SADM_LOG_TYPE="B"                                   # Write log to [S]creen, [L]og, [B]oth
export SADM_LOG_APPEND="N"                                 # Append log ? Y=AppendLog,N=CreateNewLog
export SADM_LOG_HEADER="Y"                                 # Y = ProduceLogHeader, N = NoLogHeader
export SADM_LOG_FOOTER="Y"                                 # Y = ProduceLogFooter, N = NoLogFooter
export SADM_USE_RCH="Y"                                    # Update the RCH History File (Y/N)
export SADM_ERRMSG=""                                      # Error Message returned by Library 
export SADM_ERRNO=0                                        # Error number (0=OK) returned by Library
export SADM_PID_TIMEOUT=7200                               # Sec. before PID file is remove,7200=2hr
export SADM_LOCK_TIMEOUT=3600                              # Sec. before System LockFile is Del, 1hr
export SADM_DB_USED="N"                                    # Use or Not, Got to be on SADMIN server
export SADM_DB_NAME="sadmin"                               # Database Name SADM_DBNAME in sadmin.cfg
export SADM_TMP_FILE1=$(mktemp -q "$SADMIN/tmp/sadm_tmp1_XXX") # Make tmpfile1, rm in sadm_stop()
export SADM_TMP_FILE2=$(mktemp -q "$SADMIN/tmp/sadm_tmp2_XXX") # Make tmpfile2, rm in sadm_stop()
export SADM_TMP_FILE3=$(mktemp -q "$SADMIN/tmp/sadm_tmp3_XXX") # Make tmpfile3, rm in sadm_stop()

# Load SADMIN Bash Shell Library, ready to  be used.
. "${SADMIN}/lib/sadmlib_std.sh"                           # Init SADMIN tools, load cfg files

# Example of some functions and variable you can use.
export SADM_OS_NAME=$(sadm_get_osname)                     # REDHAT,ROCKY,ALMA,CENTOS,DEBIAN,UBUNTU.
export SADM_OS_VERSION=$(sadm_get_osversion)               # O/S Full Ver.No. (ex: 9.5)
export SADM_OS_MAJORVER=$(sadm_get_osmajorversion)         # O/S Major Ver. No. (ex: 9)
export SADM_SSH_CMD="${SADM_SSH} -qnp ${SADM_SSH_PORT} "   # SSH CMD to Access clients Systems

# Variables Below Are Taken From SADMIN Configuration File (sadmin.cfg) when the Library is loaded.
# You Can Overridde them for this script (If Needed).
#export SADM_ALERT_TYPE=1                                   # 0=NoAlert 1=OnError 2=OnOK 3=Always
#export SADM_ALERT_GROUP="default"                          # Error Group Define  (alert_group.json
#export SADM_ALERT_GROUP_TYPE=""                            # [M]ail, [N]tfy, [T]Texto/SMS, [S]lack
#export SADM_ALERT_GROUP_MEMBERS=()                         # Array, Member(s) of $SADM_ALERT_GROUP
#export SADM_WARNING_GROUP="default"                        # Warning Alert Group (alert_group.json)   
#export SADM_INFO_GROUP="default"                           # Info Alert Group    (alert_group.json)
#export SADM_ALERT_TTL=86400                                # Alert ignored after 86400 Sec = 24hrs
#export SADM_MAIL_ADDR="your_email@domain.com"              # Default is in $SADMIN/cfg/sadmin.cfg
#export SADM_MAX_LOGLINE=0                                  # Nb of Lines to trim (0=NoTrim)
#export SADM_MAX_RCHLINE=35                                 # Nb of Lines to trim (0=NoTrim)
#export SADM_OSUPDATE_FLATPAK="N"                           # Flatpak Update by sadm_osupdate (Y/N)
#export SADM_OSUPDATE_SNAP="N"                              # Snap Update by sadm_osupdate (Y/N)
# -------------------  E N D   O F   S A D M I N   C O D E    S E C T I O N  -----------------------




#===================================================================================================
# Scripts Variables 
#===================================================================================================





# Show Script Command Line Options
# --------------------------------------------------------------------------------------------------
show_usage()
{
    byellow="${BOLD}${YELLOW}" ; bcyan="${BOLD}${CYAN}"; bgreen="${BOLD}${GREEN}"; reset="${NORMAL}"
    printf "\n${byellow}${SADM_PN} v${SADM_VER} - Hostname '${SADM_HOSTNAME}'"
    printf "\n${byellow}${SADM_DESC}${reset}\n"
    printf "\nUsage: %s%s%s%s [options]" "$bcyan" "$(basename "$0")" "${reset}"
    printf "\n\n${bgreen}Options:${reset}"
    printf "\n  ${byellow}[-d 0-9]${reset}\tSet Debug verbose Level."
    printf "\n  ${byellow}[-h]${reset}\t\tShow this help message."
    printf "\n  ${byellow}[-v]${reset}\t\tShow script version and information."
    printf "\n\n"
}







# --------------------------------------------------------------------------------------------------
#                   Validation function before starting executing the script
# --------------------------------------------------------------------------------------------------
#
check_script()
{
    # The Script Name to run must be specified on the command line
    if [ -z "$SCRIPT" ]
        then    echo "[ERROR] Script to execute must be specified" 
                show_usage 
                echo "Job aborted"
                return 1
    fi

    # The script specified must exist in path specified
    if [ ! -e "$SCRIPT" ]
       then     echo "[ERROR] The script '$SCRIPT' doesn't exist" 
                show_usage 
                echo "Job aborted"
                return 1
    fi

    # The Script Name must executable
    if [ ! -x "$SCRIPT" ]
       then     echo "[ERROR] script '$SCRIPT' is not executable ?" 
                show_usage 
                echo "Job aborted"
                return 1
    fi
    return 0 
}




# ==================================================================================================
#                           P R O G R A M    S T A R T    H E R E
# ==================================================================================================
    if [ $# -eq 0 ]                                                     # If no Parameter received
        then echo "No arguments provided, specify script to run."       # Advise User
             show_usage                                                 # Show Script Usage
             exit 1                                                     # Exit Script with Error
    fi 
    
    export SCRIPT="$1"                                                  # Script uith pathname
    shift                                                               # Keep only argument(if any)    
    SADM_PN=$(basename "$SCRIPT")                                       # Keep Script without Path
    SADM_INST=$(echo "$SADM_PN" |cut -d'.' -f1)                         # Script name without ext.
    . ${SADMIN}/lib/sadmlib_std.sh                                      # Load SADMIN & Init Library
    SADM_ALERT_TYPE=1           ; export SADM_ALERT_TYPE                # 0=No 1=OnErr 2=OnOK  3=All
    SADM_ALERT_GROUP='default'  ; export SADM_ALERT_GROUP               # Alert Group to Alert
    #
    check_script                                                        # Validate param. received
    if [ $? -ne 0 ] ; then exit 1 ;fi                                   # Exit if Problem  
    sadm_start                                                          # Init Env. Dir. & RC/Log
    sadm_write "\nExecuting $SCRIPT $@ \n"                              # Write script name to log
    $SCRIPT "$@" >> $SADM_LOG 2>&1                                      # Run selected user script
    SADM_EXIT_CODE=$?                                                   # Save Nb. Errors in process
    sadm_stop $SADM_EXIT_CODE                                           # Upd. RCH File & Trim Log
    exit $SADM_EXIT_CODE                                                # Exit With Global Err (0/1)                                             # Exit With Global Error code (0/1)
