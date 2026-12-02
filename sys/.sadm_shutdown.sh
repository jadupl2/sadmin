#! /usr/bin/env bash
# --------------------------------------------------------------------------------------------------
#   Author:     Jacques Duplessis
#   Title:      sadm_shutdown.sh
#   Date:       25 October 2015
#   Synopsis:   This script is run when the sadmin.service is shutdown when server goes down.
#               Called by /etc/systemd/system/sadmin.service (systemd) or /etc/init.d/sadmin (SysV)
# --------------------------------------------------------------------------------------------------
# 2015_01_09 startup/shutdown v02.02.00 Log Enhancement
# 2015_02_09 startup/shutdown v02.03.00 Restructure to use the SADM Library and Send email on execution.
# 2015_04_09 startup/shutdown v02.04.00 Add sleep of 5 sec. at the end, to allow completion shutdown
# 2015_04_09 startup/shutdown v02.05.00 Added code to run shutdown command based on Hostname
# 2017_08_05 startup/shutdown V02.06.00 Send email only on Execution Error
# 2018_01_31 startup/shutdown V02.07.00 Added execution of /etc/profile.d/sadmin.sh to have SADMIN Var. 
# 2018_09_19 startup/shutdown V02.08.00 Added Alert Group Utilization
# 2018_10_18 startup/shutdown v02.09.00 Remove execution of /etc/profile.d/sadmin.sh(Don't need anymore)
# 2019_03_29 startup/shutdown v02.10.00 Get SADMIN Directory Location from /etc/environment
# 2020_05_27 startup/shutdown v02.11.00 Force using bash instead of dash & problem setting SADMIN var.
# 2020_11_04 startup/shutdown v02.12.00 Update SADMIN section & use env cmd to use proper bash shell.
# 2022_09_15 startup/shutdown v02.13.00 Update SADMIN section 1.52 & minor changes.
# 2023_07_17 startup/shutdown v02.14.00 Update with latest SADMIN section(v1.56).
#@2024_05_02 startup/shutdown v02.15.00 Send shutdown email if 'SADM_EMAIL_SHUTDOWN' = "Y" in sadmin.cfg.
#@2025_03_25 startup/shutdown v02.16.00 Change format of shutdown email sent to sysadmin.
#@2026_03_10 startup/shutdown v02.17.00 Not appending the log 'SADM_LOG_APPEND="N"' (Create a new one).
#@2026_07_08 startup/shutdown v02.17.01 Create Email Body text file to use sendmail 
#@2026_07_09 startup/shutdown v02.17.02 Add 'uptime' and 'who-u' in the email sent to SADMIN admin.
#@2026_07_10 startup/shutdown v02.17.03 Add more info in Email sent to SADMIN admin.
#@2026_07_22 startup/shutdown v02.17.04 Reduce info in Email sent to SADMIN admin.
#@2026_09_04 startup/shutdown v02.17.05 Small improvements and code revision.
#@2026_09_14 startup/shutdown v02.17.06 Add msg to disable email at shutdown 'SADM_EMAIL_SHUTDOWN=N'.
#@2026_10_10 startup/shutdown v02.17.07 Change format of shutdown email sent to sysadmin.
#@2026_10_12 startup/shutdown v02.17.08 Log sent by email was not complete & change sendmail code.
#@2026_10_21 startup/shutdown V02.17.09 Prevent shutdown email when "$SADM_SYS_SHUTDOWN_NOEMAIL" file is present.
#@2026_11_01 startup/shutdown V02.17.10 Consider "$SADM_EMAIL_SHUTDOWN" parameter in sadmin.cfg to email at shutdown.
#@2026_11_18 startup/shutdown V02.18.01 Restructure information in the startup email.
# --------------------------------------------------------------------------------------------------
trap 'sadm_stop 0; exit 0' 2                                            # INTERCEPT ^C
#set -x

                                                                                         
# ---------   S T A R T   O F   S A D M I N   R E Q U I R E D   C O D E   S E C T I O N  -----------
# v1.61 - Setup Global Variables and load the SADMIN standard library $SADMIN/lib/sadmlib_std.sh.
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
export SADM_TPID="$$"                                      # Script Process ID.
export SADM_HOSTNAME=$(hostname -s)                        # Host name without Domain Name
export SADM_OS_TYPE=$(uname -s|tr '[:lower:]' '[:upper:]') # Return LINUX,AIX,DARWIN,SUNOS 
export SADM_USERNAME=$(id -un)                             # Current user name.
export SADM_DEBUG=0                                        # Debug Level(0-9), 0 = NoDebug
export SADM_EXIT_CODE=0                                    # Pgm. Default Exit Code
export SADM_PN=$(basename "$0")                            # Script name(with extension)
export SADM_INST="${SADM_PN%.*}"                           # Script name(without extension)

export SADM_VER='02.18.01'                                 # Script version number
export SADM_PDESC="Executed when the system is initiating shutdown by the 'sadmin.service'."
export SADM_ROOT_ONLY="Y"                                  # Pgm. run only by root ? [Y] or [N]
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
export SADM_SSH_CMD="${SADM_SSH} -qnp ${SADM_SSH_PORT} "   # SSH CMD to Access Systems

# Variables Below Are Taken From SADMIN Configuration File (sadmin.cfg) when the Library is loaded.
# You Can Overridde them On A Per Program Basis (If Needed).
#export SADM_ALERT_TYPE=1                                   # 0=NoAlert 1=OnError 2=OnOK 3=Always
#export SADM_ALERT_GROUP="default"                          # Error Group Define in alert_group.cfg
#export SADM_WARNING_GROUP="default"                        # Warning Alert Group (alert_group.cfg)   
#export SADM_INFO_GROUP="default"                           # Info Alert Group (in alert_group.cfg)
#export SADM_ALERT_TTL=86400                                # Alert will be ignored after 86400 Sec
#export SADM_MAIL_ADDR="your_email@domain.com"              # Send email to...default in sadmin.cfg
#export SADM_MAX_LOGLINE=0                                  # Nb of Lines to trim (0=NoTrim)
#export SADM_MAX_RCHLINE=35                                 # Nb of Lines to trim (0=NoTrim)
# -------------------  E N D   O F   S A D M I N   C O D E    S E C T I O N  -----------------------



# Send email when the system goes offline.
# --------------------------------------------------------------------------------------------------
shutdown_mail()
{
    wb="$SADMIN/tmp/body$$$.txt"                                        # Work email body file
    ws="SADM_INFO: Shutdown initiated on system '$SADM_HOSTNAME'."      # Email subject
    we="$SADM_MAIL_ADDR"                                                # Send email to SysAdmin


    # Create the Body of email in a text file 
    echo -e "Greeting,\nOn $(date), system '$SADM_HOSTNAME' has initiated a shutdown."      > $wb

    # System Information
    echo "----------"                                                                       >>$wb
    echo -e "\nUptime               : $(uptime)"                                            >>$wb
    echo "----------"                                                                       >>$wb
    echo -e "\nLast 10 Reboot       :\n$(last -xF reboot shutdown | head -10)"              >>$wb
    echo "----------"                                                                       >>$wb
    echo -e "\nLast 10 Users        :\n$(last -10 | head -10 | nl)"                         >>$wb
    echo "----------"                                                                       >>$wb
    echo -e "\nTop 10 cpu processes :\n$(ps -eo pid,cmd,%mem,%cpu --sort=-%cpu | head)\n"   >>$wb
    echo "----------"                                                                       >>$wb
    echo -e "\nHardware or kernel errors prior to power down :\n$(dmesg -l err)" | nl       >>$wb
    echo "----------"                                                                       >>$wb
    echo -e "\nFilesystems usage    :\n$(df -hPT --total)\n"                                >>$wb    

    # P.S.  
    echo "----------"                                                                       >>$wb
    echo -e "\nThe program '\$SADMIN/sys/${SADM_PN}' is reponsable for sending this email." >>$wb
    echo -e "   - If you wish to stop receiving this email on ALL your systems : "          >>$wb
    echo -e "       - Just set 'SADM_EMAIL_SHUTDOWN' to 'N' in '$SADMIN/cfg/sadmin.cfg'."   >>$wb
    echo -e "   - If you wish to stop receiving this email ONLY on '$SADM_HOSTNAME' :"      >>$wb
    echo -e "       - Create an empty file name 'sadm_shutdown_noemail.txt' in '\$SADMIN/sys' directory." >>$wb
    echo -e "         - 'touch $SADM_SYS_DIR/sadm_shutdown_noemail.txt' "                   >>$wb
    echo "----------"                                                                       >>$wb

    echo -e "\nHave a pleasant day !" >> $wb
    # Send Info Email To Sysadmin
    if [[ -s "$SADM_ELOG" ]]                                            # If Error Log is not empty
        then cat "$wb" | $SADM_MUTT -s "$ws" "$maddr" -a "$SADM_LOG" -a "$SADM_ELOG" -- "$we"
             RC=$? 
        else cat "$wb" | $SADM_MUTT -s "$ws" "$maddr" -a "$SADM_LOG" -- "$we"
             RC=$? 
    fi   

    if [ -f  "$wb" ] ; then rm -f "$wb" ; fi                            # Remove Email body file
    return $RC 
}




# --------------------------------------------------------------------------------------------------
#                                S c r i p t    M a i n     P r o c e s s
# --------------------------------------------------------------------------------------------------
main_process()
{
    sadm_write_log " "
    sadm_write_log "Shutdown procedure for '$SADM_HOSTNAME'."
    error_count=0                                                       # Reset error counter

    case "$SADM_HOSTNAME" in

        "myhost" )  sadm_write_log "Stop MyApp Web Server ..."
                    /myapp/bin/stop_httpd.sh >> $SADM_LOG 2>&1
                    if [ $? -ne 0 ] 
                        then sadm_write_err "  [ ERROR ] Stopping Web Server ..." 
                             (($error_count+1))
                    fi  
                    ;;

                *)  sadm_write_log "  - No special shutdown procedure for '$SADM_HOSTNAME'."
                    ;;
    esac

    # Now that all logs are closed, send email unless one of these conditions is met : 
    #   - The file "$SADMIN/sys/sadm_shutdown_noemail.txt" exist 
    #   - The parameter 'SADM_EMAIL_SHUTDOWN' in sadmin config file is set to 'N'. 
    if [[ ! -f "$SADM_SYS_SHUTDOWN_NOEMAIL" ]] && [[ "$SADM_EMAIL_SHUTDOWN" == "Y" ]]                             # Email file don't exist
        then sadm_write_log "  - Sending 'Shutdown' email to $SADM_MAIL_ADDR." 
    fi 

    return $error_count                                                 # Return Default return code
}



# --------------------------------------------------------------------------------------------------
# 	                          	S T A R T   O F   M A I N    P R O G R A M
# --------------------------------------------------------------------------------------------------
#
    sadm_start                                                          # Won't come back if error
    main_process                                                        # Main Process
    SADM_EXIT_CODE=$?                                                   # Save Process Exit Code
    sadm_stop $SADM_EXIT_CODE                                           # Upd. RCH File & Trim Log

    # Send email unless the file "$SADMIN/sys/sadm_shutdown_noemail.txt" exist 
    if [[ ! -f "$SADM_SYS_SHUTDOWN_NOEMAIL" ]] && [[ "$SADM_EMAIL_SHUTDOWN" == "Y" ]]
        then shutdown_mail                                              # Send notification email
             if [[ $? -ne 0 ]] ; then SADM_EXIT_CODE=1 ; fi             # If problem sending email
    fi 

    exit $SADM_EXIT_CODE 