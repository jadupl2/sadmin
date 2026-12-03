#! /usr/bin/env bash
#---------------------------------------------------------------------------------------------------
#   Author        : Your Name 
#   Script Name   : XXXXXXXX.sh
#   Creation Date : 2026/MM/DD
#   Requires      : sh and SADMIN Shell Library
#   Description   : Template for starting a new shell script
#
# Note : All scripts (Shell,Python,Perl,PHP), configuration files and screen output are formatted to 
#        have and use a 100 characters per line. Comments in all scripts always begin at column 73. 
#        You will have a better experience, if you set screen width to have at least 100 Characters.
# 
# --------------------------------------------------------------------------------------------------
#   The SADMIN tools are free software; you can redistribute it and/or modify it under the terms
#   of the GNU General Public License as published by the Free Software Foundation; either
#   version 2 of the License, or (at your option) any later version.
#   SADMIN Tools are distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY;
#   without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
#   See the GNU General Public License for more details.
#
#   You should have received a copy of the GNU General Public License along with this program.
#   If not, see <https://www.gnu.org/licenses/>.
# --------------------------------------------------------------------------------------------------
#
# ---CHANGE LOG---
# GROUPS are :
#  - "Web"     Web Interface related            - "install"   Install,Uninstall & Update scripts
#  - "cmdline" Command line tools               - "template"  Script Templates, Libraries demo.
#  - "mon"     SADMIN System Monitor            - "backup"    Backup related scripts.
#  - "config"  SADMIN Configuration files       - "server"    SADMIN Server related.
#  - "client"  Client/Server scripts            - "osupdate"  Operating System Update script.
#  - "lib"     Shell & Python Libraries         - "doc"       SADMIN Documentation
#  - "sys"     Startup and shutdown scripts     - "nolog"     Minor change,not included in rel. note
#  - "doc"     SADMIN documentation             - "testenv"   Script to test environment
#  - "vmtools" Scripts for managing VirtualBox  - "sysadmin"  Script used for management of systems.
#  - "test"    Scripts used for testing purpose
#
# YYYY-MM- DD GROUPS   vXX.XX.XX ------------------ 69 Characters to describe change ----------------
#@2026_08_02 template v00.01.00 Initial development version.
#@2026_10_01 template v00.02.00 Replace variable 'SADM_ALERT_REPEAT' in sadmin.cfg by 'SADM_ALERT_TTL'.
#@2026_10_02 template v00.03.00 Add 'SADM_ALERT_GROUP_TYPE' = [M]ail, [N]tfy, [T]Texto/SMS, [S]lack.
#@2026_10_02 template v00.03.00 Add 'SADM_ALERT_GROUP_MEMBERS' array,Member(s) of $SADM_ALERT_GROUP.
#@2026_12_03 template v00.04.00 Add 'SADM_OSUPDATE_FLATPAK' and 'SADM_OSUPDATE_SNAP' variables.
#---------------------------------------------------------------------------------------------------
# Add trap to catch ^C and stop script gracefully.
trap 'sadm_stop 1; exit 1' 2                                        
#set -x                                                                  # Turn on debugging trace
     



                                                                                          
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

export SADM_VER='00.04.00'                                 # Pgm. Version Number
export SADM_DESC="Describe what your program is doing."    # Short Desc. of your script.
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






# Script Global Variables Definitions
# --------------------------------------------------------------------------------------------------

export SADM_OS_NAME=$(sadm_get_osname)                     # REDHAT,ROCKY,ALMA,CENTOS,DEBIAN,UBUNTU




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
    printf "\n  ${byellow}[-X]${reset}\t\tRemove the PID file & run script."
    printf "\n\n"
}




# Produce a list of active systems and process systems one at a time.
# --------------------------------------------------------------------------------------------------
process_systems()
{
    sadm_write_log "Starting Process Systems ..."                       # Starting processing Mess.

    # If run from command line, ask user if want to continue (To avoid accidental execution).
    # Will not ask the question, if not run from a terminal.
    if [ -t 0 ]                                                         # Running from cmdline
        then sadm_write_log "$SADM_PN v${SADM_VER}"                     # Script name & version
             sadm_write_log "$SADM_DESC"                               # Script description
             sadm_ask "Continue"                                        # Ask Continue (y/n) ? 
             if [ $? -eq 0 ] ; then sadm_stop 0 ; exit 0 ; fi           # 0 = Don't want to continue
#        else sadm_write_log "Script not executed on the command line." 
    fi

    # Build SQL to Select Actives Servers (Except SADMIN Server) & output result in $SADM_TMP_FILE.
    SQL="SELECT srv_name,srv_ostype,srv_domain,srv_monitor,srv_sporadic,srv_sadmin_dir,srv_ssh_port"
    SQL="${SQL} from server"
    if [ "$SYNC_CLIENT" != "" ]                                         # Only one client specified 
        then SQL="${SQL} where srv_active = True and srv_name = '$SYNC_CLIENT' "
        else SQL="${SQL} where srv_active = True and srv_name <> '$SADM_HOSTNAME' "
    fi 
    SQL="${SQL} order by srv_name; "                                    # Order Output by ServerName
    if [ $SADM_DEBUG -gt 5 ] ; then sadm_write_log " " ; sadm_write_log "SQL = ${SQL}" ; fi
    

    # Setup Database Authentication
    WAUTH="-u $SADM_RO_DBUSER  -p$SADM_RO_DBPWD "                       # Set Authentication String 
    CMDLINE="$SADM_MYSQL $WAUTH "                                       # Join MySQL with Authen.
    CMDLINE="$CMDLINE -h $SADM_DBHOST $SADM_DBNAME -N -e '$SQL' | tr '/\t/' '/;/'" # Build CmdLine
    if [ $SADM_DEBUG -gt 5 ] ; then sadm_write_log "${CMDLINE}" ; fi    # Debug = Write command Line


    # Execute Sql To Select Active Servers Data
    $SADM_MYSQL $WAUTH -h $SADM_DBHOST $SADM_DBNAME -N -e "$SQL" | tr '/\t/' '/;/' >$SADM_TMP_FILE1
    if [ $SADM_DEBUG -gt 5 ]                                            # Debug at greater than 5
        then sadm_write_log " "                             
             sadm_write_log "List of actives servers to process."       # List content of Tmp file
             cat $SADM_TMP_FILE1 | while read wline ; do sadm_write_log "${wline}"; done
             sadm_write_log " "
    fi      


    # If Sql Result File Has A Zero Length, Return To Caller, Nothing To Process
        if [ ! -s "$SADM_TMP_FILE1" ]                                   # File has a zero length?
        then sadm_write_err "[ WARNING] No server to process ..."       # Nothing to process
             sadm_write_err "${SADM_TEN_DASH}"                          # Terminate dash line
             sadm_write_err " " 
             return 1                                                   # Return to caller RC=1
    fi

    # Process Each Active System
    xcount=0; ERROR_COUNT=0;                                            # Set Server & Error Counter
    while read wline                                                    # Read Tmp file Line by Line
        do
        ((xcount++))                                                    # Increase Server Counter                      
        server_name=$(      echo "$wline"|awk -F\; '{print $1}')        # Extract Server Name
        server_os=$(        echo "$wline"|awk -F\; '{print $2}')        # O/S (linux/aix/darwin)
        server_domain=$(    echo "$wline"|awk -F\; '{print $3}')        # Extract Domain of Server
        server_monitor=$(   echo "$wline"|awk -F\; '{print $4}')        # Monitor  1=True 0=False
        server_sporadic=$(  echo "$wline"|awk -F\; '{print $5}')        # Sporadic 1=True 0=False
        server_dir=$(       echo "$wline"|awk -F\; '{ print $6 }')      # Client SADMIN Install Dir.
        server_ssh_port=$(  echo "$wline"|awk -F\; '{ print $7 }')      # Client SSH port to use
        server_fqdn="$server_name.$server_domain"                       # Create FQN Server Name
        sadm_write_log " "                                              # Blank Line
        sadm_write_log "${SADM_TEN_DASH} "
        sadm_write_log "Processing ($xcount) $server_fqdn "             # Show ServerName Processing


        # If Can't Resolve System Name (Get Ip Of Server), Signal Error And Proceed With Next Server
        if ! host $server_fqdn >/dev/null 2>&1                          # Can't Resolve server name
           then SMSG="[ ERROR ] Can't process '$server_fqdn', hostname can't be resolved."
                sadm_write_err "${SMSG}"                                # Advise user
                ((ERROR_COUNT++))                                       # Consider Error -Incr Cntr
                sadm_write_err "Total Error(s) now at ${ERROR_COUNT}"   # Show Error count
                sadm_write_err " " 
                continue                                                # Go Process next system
        fi

        # Check If System Is Locked.
        sadm_lock_status "$server_name"                                 # System is lock ?
        if [ $? -ne 0 ]                                                 # Yes system is lock
            then sadm_write_err "[ WARNING ] System ${server_fqdn} is currently lock."
                 ((WARNING_COUNT++))                                    # Increase Warning Counter
                 sadm_write_err "[ WARNING ] at ${WARNING_COUNT} - [ ERROR ] at ${ERROR_COUNT} - $server_name"
                 sadm_write_err " " 
                 continue                                               # Go process next server
        fi


        # Test Ssh To System, If It's A Sporadic System = Warning & Next Server To System
        ${SADM_SSH} -qnp $server_ssh_port $server_fqdn date >/dev/null 2>&1 # SSH test to system
        RC=$?                                                           # Save Error Number
        if [ $RC -ne 0 ] &&  [ "$server_sporadic" == "1" ]              # SSH don't work & Sporadic
            then sadm_write_err "[ WARNING ] Can't SSH to sporadic system '$server_fqdn'."
                 ((WARNING_COUNT++))                                     # Increase Warning Counter
                 sadm_write_err "[ WARNING ] at $WARNING_COUNT - [ ERROR ] at $ERROR_COUNT - $server_name"
                 sadm_write_err " " 
                 continue                                                # Go process next server
        fi


        # If First Ssh Failed, Try Again 3 Times To Prevent False Error
        if [[ $RC -ne 0 ]]                                              # If SSH Failed fiurst time
            then RETRY=0                                                # Set Retry counter to zero
                 while [ $RETRY -lt 3 ]                                 # Retry rsync 3 times
                    do
                    RETRY=$((RETRY+1))                                  # Incr Retry counter
                    sadm_write_log "Retry no.$RETRY to ssh to $server_fqdn on port $server_ssh_port"
                    $SADM_SSH -qnp "$server_ssh_port" "$server_fqdn" date >/dev/null 2>&1
                    RC=$?                                               # Save Error Number
                    if [ $RC -ne 0 ]                                    # If Error doing ssh
                        then continue
                        else sadm_writelog "[ OK ] $SADM_SSH -qnp $server_ssh_port $server_fqdn date "
                             break                                      # Break out of loop RC=0
                    fi
                    done
                 if [ "$RC" -ne 0 ] 
                    then SMSG="[ ERROR ] All retries failed - Can't SSH to server '${server_fqdn}'"
                         sadm_write_err "${SMSG}"                       # Display Error Msg
                         ((ERROR_COUNT++))                              # Consider Error -Incr Cntr
                         sadm_write_err "[ WARNING ] at ${WARNING_COUNT} - [ ERROR ] at ${ERROR_COUNT} - $server_name"
                         continue                                       # Continue with next server
                 fi
        fi
        sadm_writelog "[ OK ] SSH to $server_fqdn"                      # Good SSH Work

        # Show Cumulative Warning and Error
        if [ "$ERROR_COUNT" -ne 0 ] || [ "$WARNING_COUNT" -ne 0 ]
           then sadm_write_err "$SADM_WARNING at ${WARNING_COUNT} - [ ERROR ] at ${ERROR_COUNT} - $server_name"
                sadm_write_err " " 
           else sadm_write_log "[ OK ] No error or warning for $server_name" 
                sadm_write_log " "
        fi
        done < $SADM_TMP_FILE1

# Show Total Error Count After Processing Each Server
    sadm_write_log " "
    sadm_write_log "${SADM_TEN_DASH}"
    sadm_write_log "Total Error(s) count   : ${ERROR_COUNT}"
    sadm_write_log "Total Warning(s) count : ${WARNING_COUNT}"
    sadm_write_log "${SADM_TEN_DASH}"
    sadm_write_log " "
    return "$ERROR_COUNT"
}





# Main Processing Function
# --------------------------------------------------------------------------------------------------
main_process()
{
    # If script is run from command line, ask user if want to continue (To avoid causing problem).
    if [ -t 0 ]                                                         # Running from cmdline
        then sadm_write_log "$SADM_PN v${SADM_VER}"                     # Script name & version
             sadm_write_log "$SADM_DESC"                               # Script description
             sadm_ask "Continue"                                        # Ask Continue (y/n) ? 
             if [ $? -eq 0 ] ; then sadm_stop 0 ; exit 0 ; fi           # 0 = Don't want to continue
    fi
    

    # PROCESSING CAN BE PUT HERE
    sadm_write_log "Starting Main Process ..."                          # Starting processing Mess.
    sadm_sleep 6 2                                                      # Sleep 6Sec, 2sec increment





    # If Error occurred, set SADM_EXIT_CODE to 1 before returning to caller, else return 0 (default)
    sadm_write_log " "
    return "$SADM_EXIT_CODE"                                            # Return ErrorCode to Caller
}



# Command line Options functions, Evaluate Command Line Switch Options Upfront.
# -h) Show Help Usage, -v) Show Script Version,  -d[0-9] Set Debug Level,  -X=Delete PID file.
# --------------------------------------------------------------------------------------------------
function cmd_options()
{
    while getopts "d:hvX" opt ; do                                      # Loop to process Switch
        case $opt in
            d) SADM_DEBUG=$OPTARG                                       # Get Debug Level Specified
               num=$(echo "$SADM_DEBUG" |grep -E "^\-?[0-9]?\.?[0-9]+$") # Is debug level Numeric ?
               if [ "$num" = "" ]                            
                  then printf "\nValid debug level value are 0 to 9.\n" # Inform User Debug Invalid
                       show_usage                                       # Display Help Usage
                       exit 1                                           # Exit Script with Error
               fi
               printf "Debug level set to ${SADM_DEBUG}.\n"             # Display Debug Level
               ;;                                                       
            h) show_usage                                               # Show Help Usage
               exit 0                                                   # Back to shell
               ;;
            v) sadm_show_version                                        # Show Script Version Info
               exit 0                                                   # Back to shell
               ;;
            X) /usr/bin/rm -f "$SADM_PID_FILE" >/dev/null 2>&1          # Remove script pid file
               printf "\nPID File '$SADM_PID_FILE' is now removed.\n"   # Advise user
               ;;
           \?) printf "\nInvalid option: ${OPTARG}.\n"                  # Invalid Option Message
               show_usage                                               # Display Help Usage
               exit 1                                                   # Exit with Error
               ;;
        esac                                                            # End of case
    done                                                                # End of while
    return 
}





# Main Code Start Here
# --------------------------------------------------------------------------------------------------
    cmd_options "$@"                                                    # Check command-line Options
    sadm_start                                                          # Won't come back if error

    # When you need to do something based on system in Database.
    #process_systems                                                     # Using SADMIN Database
    #SADM_EXIT_CODE=$?                                                   # Save Process Return Code 

    # When you don't need the Database and you need to do some other stuff.
    main_process                                                        # Not using SADMIN Database
    SADM_EXIT_CODE=$?                                                   # Save Process Return Code 

    sadm_stop $SADM_EXIT_CODE                                           # Close/Trim Log & Del PID
    exit $SADM_EXIT_CODE                                                # Exit With Global Err (0/1)
