#! /usr/bin/env bash 
# --------------------------------------------------------------------------------------------------
# Title:        sadm_backup.sh
# Author:       Jacques Duplessis
# Date:         2015-08-28 
# Updated:      2021-03-29 
# Tag:          man sadm_backup 
# Category:     backup 
#
# Description:  
# Backup files and directories specified in the file ${SADMIN}/cfg/backup_list.txt.
# Exclude files & directories specified in the exclude list ${SADMIN}/cfg/backup_exclude.txt.
# Backup is compress by default, unless you specify not to (-n).
#
# Destination of the backup (NFS Server & Directory) is specified within the SADMIN configuration
# file (sadmin.cfg) with the fields 'SADM_BACKUP_NFS_SERVER' and 'SADM_BACKUP_NFS_MOUNT_POINT'.
# Only the number of copies specified in the backup section of SADMIN configuration
# file ($SADMIN/cfg/sadmin.cfg) will be kept, old backup are deleted at the end of each backup.
# Should be run Daily (Recommended).
#
# --------------------------------------------------------------------------------------------------
#    2016 Jacques Duplessis <sadmlinux@gmail.com>
#
#   The SADMIN Tool is free software; you can redistribute it and/or modify it under the terms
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
# 2017_01_02 backup V1.2 Exclude *.iso added to tar command
# 2017_10_02 backup V2.1 Added /wsadmin in the backup
# 2017_12_27 backup V2.2 Adapt to new Library and Take NFS Server From SADMIN Config file Now
# 2018_01_02 backup V2.3 Small Corrections and added comments
# 2018_02_09 backup V2.4 Begin Testing new version with daily,weekly,monthly and yearly backup
# 2018_02_09 backup V2.5 First Production Version
# 2018_02_10 backup V2.6 Switch to bash instead of sh (Problem with Dash and array)
# 2018_02_10 backup V2.7 Create Backup Link in the latest directory
# 2018_02_10 backup V2.8 Add Exclude File Variable
# 2018_02_11 backup V2.9 Fix Bug Creating Unnecessary Server Directory on local mount point
# 2018_02_14 backup V3.0 Removal of old backup according to policy are now working
# 2018_02_16 backup V3.1 Minor Esthetics corrections
# 2018_02_18 backup V3.2 If tar exit with error 1, consider that it's not an error (nmon,log,rch,...).
# 2018_05_15 backup V3.3 Added LOG_HEADER, LOG_FOOTER, USE_RCH Variable to add flexibility to log control
# 2018_05_25 backup V3.4 Fix Problem with Archive Directory Name
# 2018_05_28 backup V3.5 Group Backup by Date in each server directories - Easier to Search and Manage.
# 2018_05_28 backup V3.6 Backup Parameters now come from sadmin.cfg, no need to modify script anymore.
# 2018_05_31 backup V3.7 List of files and directories to backup and to exclude.
# 2018_06_02 backup V3.8 Add -v switch to display script version & Some minor corrections
# 2018_06_18 backup v3.9 Backup compression is ON by default now (-n if don't want compression)
# 2018_09_16 backup v3.10 Insert Alert Group Default
# 2018_10_02 backup v3.11 Advise User & Trap Error when mounting NFS Mount point.
# 2019_01_10 backup v3.12 Changed: Name of Backup List and Exclude file can be change.
# 2019_01_11 backup v3.13 Fix C/R problem after using the Web UI to change backup & exclude list.
# 2019_02_01 backup v3.14 Reduce Output when no debug is activated.
# 2019_07_18 backup v3.15 Modified to backup MacOS system onto a NFS drive.
# 2020_04_01 backup v3.16 Replace function sadm_writelog() with N/L incl. by sadm_write() No N/L Incl.
# 2020_04_06 backup v3.17 Don't show anymore directories that are skip because they don't exist.
# 2020_04_08 backup v3.18 Fix 'chown' error.
# 2020_04_09 backup v3.19 Minor logging adjustment.
# 2020_04_10 backup v3.20 If backup_list.txt contains $ at beginning of line, it Var. is resolved
# 2020_04_11 backup v3.21 Log output changes.
# 2020_05_18 backup v3.22 Backup Dir. Structure changed, now group by System instead of backup type
# 2020_05_24 backup v3.23 Automatically move backup from old dir. structure to the new.
# 2020_07_13 backup v3.24 New System Main Backup Directory was not created with right permission.
# 2020_09_23 backup v3.25 Modification to log recording.
# 2020_10_26 backup v3.26 Suppress 'chmod' error message on backup directory.
# 2021_01_05 backup v3.27 List backup directory content at the end of backup.
# 2021_03_29 backup v3.28 Exclude list is shown before each backup (tar) begin.
# 2021_03_29 backup v3.29 Log of each backup (tar) recorded and place in backup directory.
# 2021_05_24 backup v3.30 Optimize code & update command line options [-v] & [-h]. 
# 2021_06_04 backup v3.31 Fix sporadic problem with exclude list. 
# 2021_06_05 backup v3.32 Include backup & system information in each backup log.
# 2021_05_14 backup v3.33 Now the log include the size of each day of backup.
# 2022_08_14 backup v3.34 Error message written to log and also to error log.
# 2022_08_17 backup v3.35 Include new SADMIN section 1.52
# 2022_09_04 backup v3.36 False error message was written to error log.
# 2022_09_23 backup v3.37 Fix problem mounting NFS on newer version of MacOS.
# 2022_10_30 backup v3.38 After each backup show, the backup size in the log.
# 2022_11_11 backup v3.39 Add size of current & previous backup at end of log.
# 2022_11_16 backup v3.40 Depreciate use of environment variable in backup or exclude list.
# 2023_01_06 backup v3.41 Add cmdline '-w' to suppress warning (dir. not exist) on output.
# 2023_01_06 backup v3.42 Fix problem with format of 'stat' command on MacOS.
# 2023_03_26 backup v3.43 Write current, previous and host total backup size in log for reference.
# 2023_04_10 backup v3.44 Fix backup calculating total size occupied by host.
# 2023_04_11 backup v3.45 Previous & Total backup size wasn't always right & added more info in log.
# 2023_09_13 backup v3.46 Record backup size, more info in log & apply cleaning to all backup type.
# 2024_01_02 backup v3.47 Fix initial backup directory setup.
#@2024_04_02 backup v3.48 Small enhancements
#@2025_02_01 backup v3.49 Fix 'mount.nfs: Cannot allocate memory' on Raspi O/S
#@2025_02_22 backup v3.50 Fix problem with 'mount.nfs: Cannot allocate memory' on Raspbian.
#@2025_07_09 backup v3.51 Correct typo error, when unmount NFS drive.
#@2026_02_13 backup v3.52 Change message when NFS mount failed & retry after clearing the cache.
#@2026_02_13 backup v3.53 Add argument '-X' when we want to delete PID file prior to execute script.
#@2026_03_27 backup v3.54 If NFS mount failed, retry after dropping the cache (low memory systems).
#@2026_10_28 backup v3.55 Backup file size over 250MB, now list 5 biggest files part of the backup.
#@2026_11_08 backup v3.60 Restructure for better performance, readability and maintainability.
#@2026_11_11 backup v3.61 New var. SADM_BACKUP_FILE_CHANGE_ERROR (Y/N) Error file change during backup
#@2026_11_11 backup v3.61 New var. SADM_BACKUP_TOP10_MIN_SIZE, Min. size in MB for 10 biggest files.


#===================================================================================================
trap 'sadm_stop 1; exit 1' 2                                            # INTERCEPT The Control-C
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

export SADM_VER='3.61'                                     # Script version number
export SADM_DESC="Backup files and directories specified in the backup list file."
export SADM_ROOT_ONLY="Y"                                  # Run only by root ? [Y] or [N]
export SADM_SERVER_ONLY="N"                                # Run only on SADMIN server? [Y] or [N]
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
# You Can Overridde them On A Per Program Basis (If Needed).
#export SADM_ALERT_TYPE=1                                   # 0=NoAlert 1=OnError 2=OnOK 3=Always
#export SADM_ALERT_GROUP="default"                          # Error Group Define  (alert_group.cfg)
#export SADM_WARNING_GROUP="default"                        # Warning Alert Group (alert_group.cfg)   
#export SADM_INFO_GROUP="default"                           # Info Alert Group    (alert_group.cfg)
#export SADM_ALERT_TTL=86400                                # Alert ignored after 86400 Sec = 24hrs
#export SADM_MAIL_ADDR="your_email@domain.com"              # Default is in $SADMIN/cfg/sadmin.cfg
export SADM_MAX_LOGLINE=0                                 # Nb of Lines to trim (0=NoTrim)
#export SADM_MAX_RCHLINE=35                                 # Nb of Lines to trim (0=NoTrim)
# -------------------  E N D   O F   S A D M I N   C O D E    S E C T I O N  -----------------------





# --------------------------------------------------------------------------------------------------
#                               Script environment variables
# --------------------------------------------------------------------------------------------------
export TOTAL_ERROR=0                                                    # Total Backup Error
export CUR_DAY_NUM=$(date +"%u")                                        # Current Day in Week 1=Mon
export CUR_DATE_NUM=$(date +"%d")                                       # Current Date Nb. in Month
export CUR_MTH_NUM=$(date +"%m")                                        # Current Month Number
export CUR_DATE=$(date "+%C%y_%m_%d")                                   # Date Format 2018_05_27
export LOCAL_MOUNT="/mnt/backup"                                        # NFS Mount Point for Linux
if [ "$SADM_OS_TYPE" = "DARWIN" ] ;then LOCAL_MOUNT="/tmp/nfs1" ;fi     # MacOSNFS Mount Point 
export TODAY_ROOT_DIR=""                                                # Will be filled by Script
export BACKUP_DIR=""                                                    # Will be Final Backup Dir.
export CUR_PWD=$(pwd)                                                   # At end script to this dir.

# Days and month name used to display inform to user before beginning the backup
WEEKDAY=("index0" "Monday" "Tuesday" "Wednesday" "Thursday" "Friday" "Saturday" "Sunday")
MTH_NAME=("index0" "January" "February" "March" "April" "May" "June" "July" "August" "September"
        "October" "November" "December")


#
# --------------------------------------------------------------------------------------------------
# Show Script command line option
# --------------------------------------------------------------------------------------------------
show_usage()
{
    printf "\nUsage: %s%s%s [options]" "${BOLD}${CYAN}" $(basename "$0") "${NORMAL}"
    printf "\n\t${BOLD}${YELLOW}-d${NORMAL} Set Debug (verbose) Level [0-9]"
    printf "\n\t${BOLD}${YELLOW}-h${NORMAL} Display this help message"
    printf "\n\t${BOLD}${YELLOW}-n${NORMAL} Backup with NO compression (default compress)"
    printf "\n\t${BOLD}${YELLOW}-v${NORMAL} Show script version info"
    printf "\n\t${BOLD}${YELLOW}-X${NORMAL} Remove the PID file & run script"
    printf "\n\n" 
}


#===================================================================================================
# Check id Backup Directories structure exist, if not create them.
# Remove Previous backup link in the latest directory
# Make sure we have everything needed to start and succeed the backup
#===================================================================================================
backup_setup()
{
    sadm_write_log "Setup Backup Environment ..."                       # Advise User were Starting

    mount_nfs                                                           # Mount NFS Dir.
    if [ $? -ne 0 ] ; then umount_nfs "$LOCAL_MOUNT" ; sadm_stop 1 ; exit 1 ; fi  

    # Backup Directories for current backup
    export DAILY_DIR="${LOCAL_MOUNT}/${SADM_HOSTNAME}/daily"            # Dir. For Daily Backup
    export WEEKLY_DIR="${LOCAL_MOUNT}/${SADM_HOSTNAME}/weekly"          # Dir. For Weekly Backup
    export MONTHLY_DIR="${LOCAL_MOUNT}/${SADM_HOSTNAME}/monthly"        # Dir. For Monthly Backup
    export YEARLY_DIR="${LOCAL_MOUNT}/${SADM_HOSTNAME}/yearly"          # Dir. For Yearly Backup
    export LATEST_DIR="${LOCAL_MOUNT}/${SADM_HOSTNAME}/latest"          # Latest Backup Directory

    # Do Daily Backup Directory Exist
    if [ ! -d "${DAILY_DIR}" ]                                          # Daily Backup Dir. Exist ?
        then sadm_write_log "Making Daily backup directory ${DAILY_DIR}"  # Show user what were doing
             mkdir -p ${DAILY_DIR}                                      # Create Directory
             if [ $? -ne 0 ] ; then sadm_write_err "[ ERROR ] mkdir ${DAILY_DIR}" ; return 1 ; fi
             chmod 775 ${DAILY_DIR}                                     # Read/Write to SADM Usr/Grp
             if [ $? -ne 0 ] ; then sadm_write_err "[ ERROR ] chmod 775 ${DAILY_DIR} " ; return 1 ;fi
    fi

    # Do Weekly Backup Directory Exist
    if [ ! -d "${WEEKLY_DIR}" ]                                         # Daily Backup Dir. Exist ?
        then sadm_write_log "Making weekly backup directory ${WEEKLY_DIR}" # Show what were doing
             mkdir -p ${WEEKLY_DIR}                                       # Create Directory
             if [ $? -ne 0 ] ; then sadm_write_err "[ ERROR ] mkdir ${WEEKLY_DIR}" ; return 1 ; fi
             chmod 775 ${WEEKLY_DIR}                                      # Read/Write to SADM Usr/Grp
             if [ $? -ne 0 ] ; then sadm_write_err "[ ERROR ] chmod 775 ${WEEKLY_DIR}" ; return 1 ;fi
    fi

    # Do Monthly Backup Directory Exist
    if [ ! -d "${MONTHLY_DIR}" ]                                        # Monthly Backup Dir. Exist?
        then sadm_write_log "Making Monthly backup directory ${MONTHLY_DIR}" # Show what were doing
             mkdir -p ${MONTHLY_DIR}                                      # Create Directory
             if [ $? -ne 0 ] ; then sadm_write_err "[ ERROR ] mkdir ${MONTHLY_DIR}" ; return 1 ; fi
             chmod 775 ${MONTHLY_DIR}                                     # Read/Write to SADM Usr/Grp
             if [ $? -ne 0 ] ; then sadm_write_err "[ ERROR ] chmod 775 ${MONTHLY_DIR} " ; return 1 ;fi
    fi

    # Do Yearly Backup Directory Exist
    if [ ! -d "${YEARLY_DIR}" ]                                         # Yearly Backup Dir. Exist?
        then sadm_write_log "Making Yearly backup directory $YEARLY_DIR" # Show user what were doing
             mkdir -p $YEARLY_DIR                                       # Create Directory
             if [ $? -ne 0 ] ; then sadm_write_err "[ ERROR ] mkdir $YEARLY_DIR" ; return 1 ; fi
             chmod 775 $YEARLY_DIR                                      # Read/Write to SADM Usr/Grp
             if [ $? -ne 0 ] ; then sadm_write_err "[ ERROR ] chmod 775 $YEARLY_DIR" ; return 1 ;fi
    fi

    # Do Latest Backup Directory Exist
    if [ ! -d "${LATEST_DIR}" ]                                         # Latest Backup Dir Exist?
        then sadm_write_log "Making latest backup directory $LATEST_DIR" # Show what were doing
             mkdir -p $LATEST_DIR                                       # Create Directory
             if [ $? -ne 0 ] ; then sadm_write_err "[ ERROR ] mkdir $LATEST_DIR" ; return 1 ; fi
             chmod 775 $LATEST_DIR                                      # R/W to SADM Usr/Grp
             if [ $? -ne 0 ] ; then sadm_write_err "[ ERROR ] chmod 775 $LATEST_DIR" ; return 1 ;fi
    fi

    # Remove previous backup link in the latest directory
    rm -f ${LATEST_DIR}/20* > /dev/null 2>&1
    sadm_write_log "  - Removed previous backup links in '$(basename $LATEST_DIR)' directory."

    # Determine the root backup for today (Daily,Weekly,Monthly or Yearly) 
    TODAY_ROOT_DIR="${DAILY_DIR}"                                       # Default goes in Daily Dir.
    BACKUP_TYPE="D"                                                     # Default is a [D]ay Backup
    LINK_DIR="../daily/${CUR_DATE}"                                     # Latest Backup Link Dir.
    if [ "${CUR_DAY_NUM}" -eq "$SADM_WEEKLY_BACKUP_DAY" ]               # It's the Weekly Backup Day
        then TODAY_ROOT_DIR="${WEEKLY_DIR}"                             # Will be Weekly Backup Dir.
             LINK_DIR="../../weekly/${CUR_DATE}"                        # Latest Backup Link Dir.
             BACKUP_TYPE="W"                                            # It is a [W]eekly Backup
    fi
    if [ "$CUR_DATE_NUM" -eq "$SADM_MONTHLY_BACKUP_DATE" ]              # It's Monthly Backup Date ?
        then TODAY_ROOT_DIR="${MONTHLY_DIR}"                            # Will be Monthly Backup Dir
             LINK_DIR="../monthly/${CUR_DATE}"                          # Latest Backup Link Dir.
             BACKUP_TYPE="M"                                            # It is a [M]onthly Backup
    fi
    if [ "$CUR_DATE_NUM" -eq "$SADM_YEARLY_BACKUP_DATE" ]               # It's Year Backup Date ?
        then if [ "$CUR_MTH_NUM" -eq "$SADM_YEARLY_BACKUP_MONTH" ]      # And It's Year Backup Mth ?
                then TODAY_ROOT_DIR="${YEARLY_DIR}"                     # Will be Yearly Backup Dir
                     LINK_DIR="../yearly/${CUR_DATE}"                   # Latest Backup Link Dir.
                     BACKUP_TYPE="Y"                                    # It is a [Y]early Backup

             fi
    fi

    # Make sure the Server Backup Directory With Today's Date exist on NFS Drive -------------------
    BACKUP_DIR="${TODAY_ROOT_DIR}/${CUR_DATE}"                          # Set Today Backup Directory
    if [ ! -d ${BACKUP_DIR} ]                                           # Check if Server Dir Exist
        then sadm_write_log "  - Creating today backup directory $BACKUP_DIR"
             mkdir ${BACKUP_DIR}                                        # If Not Create it
             if [ $? -ne 0 ]                                            # If Error trying to mount
                then sadm_write_err "[ ERROR ] Creating directory ${BACKUP_DIR}"
                     sadm_write_err "On the NFS server ${SADM_BACKUP_NFS_SERVER}"
                     return 1                                           # End Function with error
             fi
             chmod 775 ${BACKUP_DIR}                                    # Assign Protection
    fi

    # Make Sure backup file list exist.
    if [ ! -f "$SADM_BACKUP_LIST" ]
        then if [ -f "$SADM_BACKUP_LIST_INIT" ]                         # If Def. Backup List Exist
                then sadm_write_log "Backup File List ($SADM_BACKUP_LIST) doesn't exist."
                     sadm_write_log "Using Default Backup List ($SADM_BACKUP_LIST_INIT) file."
                     cp $SADM_BACKUP_LIST_INIT $SADM_BACKUP_LIST >>$SADM_LOG 2>&1
                else sadm_write_log "No Backup List File ($SADM_BACKUP_LIST) or Default ($SADM_BACKUP_LIST_INIT)."
                     sadm_write_log "Aborting Backup"
                     sadm_write_log "Put Dir & files to backup in $SADM_BACKUP_LIST and retry"
                     return 1                                           # Return Error to Caller
             fi
    fi

    # Make Sure backup exclude list file exist.
    if [ ! -f "$SADM_BACKUP_EXCLUDE" ]
        then if [ -f "$SADM_BACKUP_EXCLUDE_INIT" ]                      # If Def. Backup List Exist
                then sadm_write_log "Backup Exclude List File ($SADM_BACKUP_EXCLUDE) doesn't exist."
                     sadm_write_log "Using Default Backup Exclude List ($SADM_BACKUP_EXCLUDE_INIT) file."
                     cp $SADM_BACKUP_EXCLUDE_INIT $SADM_BACKUP_EXCLUDE >>$SADM_LOG 2>&1
                else sadm_write_log "No Backup exclude list ($SADM_BACKUP_EXCLUDE) or default ($SADM_BACKUP_EXCLUDE_INIT)."
                     sadm_write_log "Aborting Backup"
                     sadm_write_log "Put Dir & files to exclude in $SADM_BACKUP_EXCLUDE and retry."
                     return 1                                           # Return Error to Caller
             fi
    fi

    # Show Backup Preferences
    #sadm_write_log " "
    case $BACKUP_TYPE in
        D) sadm_write_log "[ INFO ] Today we are starting a ${BOLD}${YELLOW}[Daily]${NORMAL} backup." 
           ;;
        W) sadm_write_log "[ INFO ] Today we are starting a ${BOLD}${YELLOW}[Weekly]${NORMAL} backup."
           ;;
        M) sadm_write_log "[ INFO ] Today we are starting a ${BOLD}${YELLOW}[Monthly]${NORMAL} backup."
           ;;
        Y) sadm_write_log "[ INFO ] Today we are starting a ${BOLD}${YELLOW}[Yearly]${NORMAL} backup."
           ;;
    esac 

    sadm_write_log " " 
    sadm_write_log "$(printf %10s |tr ' ' '=')"                         # Line of 10 Dash in Log
    #sadm_write_log " "
    sadm_write_log "[ INFO ] You have chosen from the SADMIN configuration file to :"
    sadm_write_log "  - Keep $SADM_DAILY_BACKUP_TO_KEEP daily backups"
    weekly_day=$(sadm_capitalize ${WEEKDAY[$SADM_WEEKLY_BACKUP_DAY]})
    sadm_write_log "  - Keep $SADM_WEEKLY_BACKUP_TO_KEEP weekly backups, done each ${weekly_day}."
    sadm_write_log "  - Keep $SADM_MONTHLY_BACKUP_TO_KEEP monthly backups, done on day $SADM_MONTHLY_BACKUP_DATE of each month."
    sadm_write_log "  - Keep $SADM_YEARLY_BACKUP_TO_KEEP yearly backups, done on the $SADM_YEARLY_BACKUP_DATE of ${MTH_NAME[$SADM_YEARLY_BACKUP_MONTH]} every year."
    return 0
}




# Functionn called by create_backup() to backup one file received as argument. 
# It will create a log file for each backup and place it in the backup directory.
# --------------------------------------------------------------------------------------------------
backup_file()
{
    backup_file=$1                                                      # File name to backup
    sadm_write_log " "
    sadm_write_log "$(printf %10s |tr ' ' '=')"                         # Line of 10 Dash in Log
    sadm_write_log "Backup of file [${backup_file}]"                    # Show Backup filename                 
    BACK_LOG="${BACKUP_DIR}/${TIME_STAMP}_${BASE_NAME}.log"             # Backup log on NAS filename

    MSG="# $SADM_PN v$SADM_VER, $SADM_HOSTNAME, $(sadm_capitalize $SADM_OS_NAME) v$SADM_OS_VERSION"
    echo "$MSG" >$BACK_LOG 2>&1                                         # First line in log file
    MSG="# Backup of '${backup_file}' started at $(date)"               # Header in log file
    echo "$MSG" >>$BACK_LOG 2>&1                                        # Second line in log
    echo "#"    >>$BACK_LOG 2>&1

    cd /                                                                # Make sure we are on /
    MSG="Initiating backup from '$(pwd)'."                              # Print Current Working Dir.
    echo "$MSG" >>$BACK_LOG 2>&1                                        # MSG in Backup Log
    sadm_write_log "$MSG"                                               # Print Current Working Dir.
    
    if [ "$COMPRESS" == "ON" ]                                          # If compression ON
        then BACK_FILE="${TIME_STAMP}_${BASE_NAME}.tgz"                 # Final tgz Backup file name
             MSG="Creating a compress backup of [${backup_file}]."
             echo "$MSG" >>$BACK_LOG 2>&1       ; sadm_write_log "$MSG"
             CMD="tar -cvzf '${BACKUP_DIR}/${BACK_FILE}' "
             CMD+="--exclude-from='$SADM_BACKUP_EXCLUDE' .$backup_dir"
             echo "$CMD" >>$BACK_LOG 2>&1   ; sadm_write_log "  - $CMD"
             eval "$CMD" >>$BACK_LOG 2>&1
             RC=$?   
        
        else BACK_FILE="${TIME_STAMP}_${BASE_NAME}.tar"                 # Final tar Backup file name
             MSG="Creating an uncompress backup of [${backup_file}]."
             echo "$MSG" >>$BACK_LOG 2>&1       ; sadm_write_log "$MSG"
             CMD="tar -cvf ${BACKUP_DIR}/${BACK_FILE} .$backup_file"
             echo "$CMD" >>$BACK_LOG 2>&1       ; sadm_write_log "  - $CMD"
             tar -cvf ${BACKUP_DIR}/${BACK_FILE} .$backup_file >>$BACK_LOG 2>&1
             RC=$?                                                      # Save Return Code
    fi

    MSG="  - Backup ended at $(date) with an exit code of $RC"
    echo "$MSG" >>$BACK_LOG 2>&1
    sadm_write_log "$MSG"

    case "$RC" in  
       0 ) MSG="[ SUCCESS ] Backup of [${backup_file}] completed successfully."
           echo "$MSG" >>$BACK_LOG 2>&1
           sadm_write_log "$MSG"
           ;;             
       1 ) MSG="[ WARNING ] Some files were changed while being backup, not consider as an error."
           echo "$MSG" >>$BACK_LOG 2>&1                        # Message in Backup Log
           sadm_write_log "$MSG"                               # Message in SADMIN Log
           MSG="[ SUCCESS ] Backup of [${backup_file}] completed successfully."
           echo "$MSG" >>$BACK_LOG 2>&1
           sadm_write_log "$MSG"           
           RC=0                                                # Reset error code to 0
           ;;             
       * ) MSG="MSG="[ ERROR #$RC ] Backup of [${backup_file}] failed."
           echo "$MSG" >>$BACK_LOG 2>&1
           sadm_write_log "$MSG"
           ;;             
    esac
    return $RC
}




# Functionn called by create_backup() to backup one directory received as argument. 
# It will create a log file for the backup and place it in the backup directory.
# --------------------------------------------------------------------------------------------------
backup_dir()
{
    backup_dir=$1                                                       # Directory name to backup
    sadm_write_log " " ; sadm_write_log " "
    sadm_write_log "$(printf %10s |tr ' ' '=')"                         # Line of 10 Dash in Log
    sadm_write_log "Backup of directory [$backup_dir]."                 # Show Backup filename                 
    BACK_LOG="${BACKUP_DIR}/${TIME_STAMP}_${BASE_NAME}.log"             # Backup log on NAS filename

    MSG="# $SADM_PN v$SADM_VER, $SADM_HOSTNAME, $(sadm_capitalize $SADM_OS_NAME) v$SADM_OS_VERSION"
    echo "$MSG" >$BACK_LOG 2>&1                                         # First line in log file
    MSG="# Backup of directory [$backup_dir] started at $(date)"        # Header in log file
    echo "$MSG" >>$BACK_LOG 2>&1                                        # Second line in log
    echo "#"  >>$BACK_LOG 2>&1

    cd /                                                                # Make sure we are on /

    # Add sockets files to Exclude list (tar don't backup socket file & give error if not excluded)
    sadm_write_log "  - Add socket files in [${backup_line}] to exclude list (they are fundamentally temporary file)."
    find .${backup_line} -type s -print >/tmp/exclude  2>/dev/null       # Sockets in exclude
    while read excl_line                                                # Loop Until EOF Excl. File
        do
        # Skip if line is empty or starts with # (allowing leading whitespace)
        [[ -z "excl_line" || "$excl_line" == [[:blank:]]#* ]] && continue
        echo "$excl_line" >> /tmp/exclude                               # Add Line to Exclude List
        done < $SADM_BACKUP_EXCLUDE                                     # Read Backup Exclude File
    
    # Show Updated exclude list  (with socket files) 
    if [[ "$DEBUG" ]] 
        then sadm_write_log " " 
             sadm_write_log "$(printf %5s |tr ' ' '=')"
             MSG="Content of the exclude backup list file '$SADM_BACKUP_EXCLUDE'."
             sadm_write_log "$MSG"
             sadm_write_log " " 
             cat $SADM_BACKUP_EXCLUDE | while read ln ; do sadm_write_log "${ln}" ;done 
             sadm_write_log " "
             echo " "         >>$BACK_LOG 2>&1
             echo "# $MSG"    >>$BACK_LOG 2>&1
             cat $SADM_BACKUP_EXCLUDE >>$BACK_LOG 2>&1
             echo " "         >>$BACK_LOG 2>&1
    fi 

    if [[ "$COMPRESS" == "ON" ]]                                        # If compression ON
        then BACK_FILE="${TIME_STAMP}_${BASE_NAME}.tgz"                 # Final tgz Backup file name
             MSG="  - Creating a compress backup of '$backup_dir' directory."
             echo "$MSG" >>$BACK_LOG 2>&1   ; sadm_write_log "$MSG"
             CMD="tar -cvzf '${BACKUP_DIR}/${BACK_FILE}' "
             CMD+="--exclude-from='$SADM_BACKUP_EXCLUDE' .$backup_dir"
             echo "$CMD" >>$BACK_LOG 2>&1   ; sadm_write_log "  - $CMD"
             eval "$CMD" >>$BACK_LOG 2>&1
             RC=$?                                                      # Save Return Code
        
        else BACK_FILE="${TIME_STAMP}_${BASE_NAME}.tar"                 # Final tar Backup file name
             MSG="  - Creating an uncompress backup of directory [$backup_dir]."
             echo "$MSG" >>$BACK_LOG 2>&1   ; sadm_write_log "$MSG"
             CMD="tar -cvf '${BACKUP_DIR}/${BACK_FILE}' "
             CMD+="--exclude-from='$SADM_BACKUP_EXCLUDE' .$backup_dir"
             echo "$CMD" >>$BACK_LOG 2>&1   ; sadm_write_log "  - $CMD"
             eval "$CMD" >>$BACK_LOG 2>&1
             RC=$?                                                      # Save Return Code
    fi

    MSG="  - Backup ended at $(date) with an exit code of $RC"
    echo "$MSG" >>$BACK_LOG 2>&1
    sadm_write_log "$MSG"

    # Create link to backup in the server latest directory
    if [[ "$RC" -eq 0 ]] 
        then cd ${LATEST_DIR}
             ln -s ${LINK_DIR}/${BACK_FILE} ${BACK_FILE}  >>$SADM_LOG 2>&1   # Run Soft Link Command
             if [ $? -ne 0 ]                                                 # If Error trying to link
                then sadm_write_err "ln -s ${LINK_DIR}/${BACK_FILE} ${BACK_FILE}"
                     sadm_write_err "[ ERROR ] Creating link from [${backup_line}] in latest directory [${LATEST_DIR}]."
                     RC=1
                else sadm_write_log "  - Symbolic Link created to the latest [${backup_line}] backup created in [${LATEST_DIR}]."
             fi
    fi   


    case $RC in  
       0) 
            MSG="  - Backup of directory [${backup_dir}] completed successfully."
            echo "$MSG" >>$BACK_LOG 2>&1
            sadm_write_log "$MSG"
            ;;
            
            
            # If some files change during backup, the backup (tar) command return an error code of 1.
            # - After investigation, if you want to consider this as an error,
            #    - Set "$SADM_BACKUP_FILE_CHANGE_ERROR" to 'Y' 
            # - If you don't want to consider this as an error and you are ok with that.
            #    - Set "$SADM_BACKUP_FILE_CHANGE_ERROR" to 'N'            
       1)   if [[ "$SADM_BACKUP_FILE_CHANGE_ERROR" == "Y" ]]            # Want to report as an error
               then MSG="[ ERROR ] Some files were changed in [${backup_dir}] during backup."
               else MSG="[ WARNING ] Some files were changed in [${backup_dir}] during backup, not consider as an error."
                    RC=0                                                # Don't report an an error
            fi 
            echo "$MSG" >>$BACK_LOG 2>&1                                # Message in Backup Log
            sadm_write_err "$MSG"                                       # Message in SADMIN Log
            if [[ "$SADM_BACKUP_FILE_CHANGE_ERROR" == "Y" ]]            # File change during backup
                then MSG="  - Backup of [${backup_dir}] failed."
                else MSG="  - Backup of [${backup_dir}] completed successfully."
            fi                 
            echo "$MSG" >>$BACK_LOG 2>&1
            sadm_write_log "$MSG"           
            RC=0                                                        # Reset error code to 0
            ;;             

       * )  MSG="[ ERROR #$RC ] Backup of directory [${backup_dir}] failed."
            echo "$MSG" >>$BACK_LOG 2>&1
            sadm_write_err "$MSG"
            RC=1
            ;;             
    esac
    return $RC
}




# --------------------------------------------------------------------------------------------------
#   Create Backup Files Main Function - Loop for each file specified in the backup_list.txt file
# --------------------------------------------------------------------------------------------------
create_backup()
{
    CUR_PWD=$(pwd)                                                      # Save Current Working Dir.

    # Show Backup list content
    sadm_write_log " " 
    sadm_write_log "$(printf %10s |tr ' ' '=')"
    sadm_write_log "[ INFO ] Content of the include backup list file '$(basename $SADM_BACKUP_LIST)':" 
    sadm_write_log " " 
    grep -ivE "^#|^$" $SADM_BACKUP_LIST | while read ln ; do sadm_write_log "${ln}" ;done 

    # Show Backup exclude list 
    sadm_write_log " " 
    sadm_write_log "$(printf %10s |tr ' ' '=')"
    sadm_write_log "[ INFO ] Content of the exclude backup list file '$(basename $SADM_BACKUP_EXCLUDE)':" 
    sadm_write_log " " 
    grep -ivE "^#|^$" $SADM_BACKUP_EXCLUDE | while read ln ; do sadm_write_log "${ln}" ;done 
    sadm_write_log " "

    # Start of backup process
    sadm_write_log " "
    sadm_write_log "$(printf %10s |tr ' ' '-')"
    sadm_write_log "Starting backup of files & directories specified in '$(basename $SADM_BACKUP_LIST)'."
    sadm_write_log "$(printf %10s |tr ' ' '-')"
    TOTAL_ERROR=0                                                       # Make Sure Variable is at 0

    # Read one by one the line of the backup include file
    while read backup_line                                              # Loop Until EOF Backup List
        do
        backup_line=$(echo "$backup_line" | sed 's/#.*//')              # Remove comment from line
        backup_line=$(echo $backup_line | tr -d '\r')                   # Remove EndOfLine CR if any 
        backup_line=$(echo $backup_line | sed 's/[[:blank:]]*$//')      # Remove Blank & Tab if any 
        backup_line=$(echo $backup_line | sed 's/#.*//; s/[[:space:]]*$//') 

        # Remove comment from line and ignore blank lines
        if [[ -z "$backup_line" ]] || [[ "$backup_line" == [[:blank:]]#* ]] 
            then #sadm_write_log "Line is empty or commented, skip it and go to next line in backup list."
                 continue                                               # Go Read Nxt Line to backup
        fi

        # Current line is not a file or directory, skip it and go to next line in backup list
        if [[ ! -d "${backup_line}" ]] && [[ ! -f "$backup_line" ]] 
            then sadm_write_err " "
                 sadm_write_err "$(printf %10s |tr ' ' '=')" 
                 MESS="[ WARNING ] Backup line [$backup_line] doesn't exist, backup skipped."
                 sadm_write_err "$MESS" 
                 #sadm_write_err " "
                 continue                                               # Go Read Nxt Line to backup
        fi

        BASE_NAME=$(echo "$backup_line" | sed -e 's/^\///'| sed -e 's#/$##'| tr -s '/' '_' )
        TIME_STAMP=$(date "+%C%y_%m_%d-%H_%M_%S")                       # Current Date & Time


        # If the backup line is a File
        if [[ -f "$backup_line" ]] && [[ -r "$backup_line" ]] 
            then backup_file "$backup_line"                             # Go backup the file
                 RC=$?                                                  # Save Return Code
                 if [[ "$RC" -ne 0 ]] && [[ "$RC" -ne 1 ]]   
                    then sadm_write_err "[ ERROR #$RC ] Backup Failed."
                         echo "[ ERROR #$RC ] Backup Failed." >>$BACK_LOG 2>&1
                         ((TOTAL_ERROR++))
                    else echo "[ SUCCESS ] Success of Backup - Exit code of $RC" >>$BACK_LOG 2>&1
                 fi  
        fi 



        # If the backup line is a Directory
        if [[ -d "$backup_line" ]]                                        # Dir to Backup Exist ?
            then backup_dir "$backup_line"                                # Go backup the directory 
                 RC=$?                                                    # Save Return Code
                 if [[ "$RC" -ne 0 ]] && [[ "$RC" -ne 1 ]]   
                    then MSG="[ ERROR #$RC ] Directory Backup Failed."
                         sadm_write_err "$MSG"
                         echo "$MSG" >>$BACK_LOG 2>&1
                         ((TOTAL_ERROR++))
                    else MSG="[ SUCCESS ] Success of Backup - Exit code of $RC"
                         echo "$MSG" >>$BACK_LOG 2>&1
                 fi  
        fi 

        # Show backup tgz file size
        if [[ "$SADM_OS_TYPE" == "DARWIN" ]] 
            then BSIZE=$(stat -f%z ${BACKUP_DIR}/${BACK_FILE})
            else BSIZE=$(stat --format=%s ${BACKUP_DIR}/${BACK_FILE})
        fi 

        TOTAL_ERROR=$(($TOTAL_ERROR+$RC))                               # Total = Cumulate RC Value
        rm -f /tmp/exclude >/dev/null 2>&1                              # Del Excl. file with socket

        # Show Backup Size in MB
        BTOTAL=$(echo "$BSIZE /1024/1024" | bc)                             
        sadm_write_log "Backup size is $(numfmt --grouping $BTOTAL) MB."

        # List 5 biggest files include in the tgz file , if size of backup is greater 250 MB
        if [[ "$BTOTAL" -gt "$SADM_BACKUP_TOP10_MIN_SIZE" ]] 
            then sadm_write_log " "
                 sadm_write_log "When backup size is greater than ${SADM_BACKUP_TOP10_MIN_SIZE}MB, list 5 biggest files of your backup file."
                 sadm_write_log "Building a list of the 5 biggest files included in your backup file."
                 tar -tzvf ${BACKUP_DIR}/${BACK_FILE} | sort -k3 -rn | nl | head -n 5 | tee -a $SADM_LOG 2>&1
        fi 
        done < $SADM_BACKUP_LIST 

   
    # End of Backup
    cd "$CUR_PWD"                                                       # Back to initial Directory
    sadm_write_log " "                                                  # Insert Blank Line
    sadm_write_log "$(printf %10s |tr ' ' '=')"                                   # Line of 10 Dash in Log
    sadm_write_log "Total error(s) while creating backup: ${TOTAL_ERROR}."
    sadm_write_log "$(printf %10s |tr ' ' '=')"                                   # Line of 10 Dash in Log

    # List Backup Directory
    #sadm_write_log " "
    #sadm_write_log "Content of today backup directory (${BACKUP_DIR}):"
    #ls -l ${BACKUP_DIR} | while read wline ; do write_log "$wline"; done
    #sadm_write_log " "

    return "$TOTAL_ERROR"                                               # Return Total of Error
}




# --------------------------------------------------------------------------------------------------
#               Keep only the number of backup copies specified in $SADM_DAILY_BACKUP_TO_KEEP
# --------------------------------------------------------------------------------------------------
clean_backup_dir()
{
    TOTAL_ERROR=0                                                       # Reset Total of error
    sadm_write_log ""
    CUR_PWD=$(pwd)                                                      # Save Current Working Dir.

    BTYPE="SADM_DAILY_BACKUP_TO_KEEP"
    BID="Daily"
    BDIR="$DAILY_DIR"
    BKEEP="$SADM_DAILY_BACKUP_TO_KEEP"
    purge_dir "$BTYPE" "$BID" "$BDIR" "$BKEEP" 

    BTYPE="SADM_WEEKLY_BACKUP_TO_KEEP"
    BID="Weekly"
    BDIR="$WEEKLY_DIR"
    BKEEP="$SADM_WEEKLY_BACKUP_TO_KEEP"
    purge_dir "$BTYPE" "$BID" "$BDIR" "$BKEEP" 

    BTYPE="SADM_MONTHLY_BACKUP_TO_KEEP"
    BID="Monthly"
    BDIR="$MONTHLY_DIR"
    BKEEP="$SADM_MONTHLY_BACKUP_TO_KEEP"
    purge_dir "$BTYPE" "$BID" "$BDIR" "$BKEEP" 
    
    BTYPE="SADM_YEARLY_BACKUP_TO_KEEP"
    BID="Yearly"
    BDIR="$YEARLY_DIR"
    BKEEP="$SADM_YEARLY_BACKUP_TO_KEEP"
    purge_dir "$BTYPE" "$BID" "$BDIR" "$BKEEP" 
    
    # Create a list of all directories that begin with "20*" in system backup directory
    # We end up with a file with line like this "16G	./daily/2023_04_09"  (Size and dir. name)
    sadm_write_log " "
    sadm_write_log "${SADM_TEN_DASH}"                                   
    cd "${LOCAL_MOUNT}/${SADM_HOSTNAME}"
    sadm_write_log "List of all backup directories for $SADM_HOSTNAME in ${LOCAL_MOUNT}/${SADM_HOSTNAME}"
    find . -type d -name "20*" 2>/dev/null -exec du -h {} \; |nl| while read wline ; do sadm_write_log "$wline"; done
   
    # Get the last two backup date and size
    find . -type d -name "20*" 2>/dev/null -exec du -h {} \; > $SADM_TMP_FILE1
    last2date=$(find . -type d -name "20*" 2>/dev/null -exec du -h {} \; |awk -F'/' '{print $3}' |sort |tail -2)
    last_date=$(echo $last2date | awk '{ print $2 }')
    last_size=$(grep "$last_date" $SADM_TMP_FILE1 | awk '{print $1}')
    prev_date=$(echo $last2date | awk '{ print $1 }')
    prev_size=$(grep "$prev_date" $SADM_TMP_FILE1 | awk '{print $1}')

    # Create Line that is used by 'Daily Backup Status' web page to show size of last 2 backup.
    sadm_write_log " "
    sadm_write_log "$(printf %10s |tr ' ' '=')"
    total_size=$(du -hs . | awk '{print $1}')
    sadm_write_log "current backup size = $last_size"
    sadm_write_log "previous backup size = $prev_size"
    sadm_write_log "Total backup size = $total_size"
    sadm_write_log " "
    sadm_write_log "$(printf %10s |tr ' ' '=')"

    cd "$CUR_PWD"
    umount_nfs "$LOCAL_MOUNT"                                           # Unmount NFS Drive
    return 0
} 





# --------------------------------------------------------------------------------------------------
# Keep only the number of backup copies specified in $SADM_DAILY_BACKUP_TO_KEEP
#    BTYPE="SADM_YEARLY_BACKUP_TO_KEEP"
#    BID="Yearly "
#    BDIR="$YEARLY_DIR"
#    BKEEP=$SADM_YEARLY_BACKUP_TO_KEEP
#    purge_dir "$BTYPE" "$BID" "$BDIR" "BKEEP" 
# --------------------------------------------------------------------------------------------------
purge_dir()
{
    BTYPE="$1"                                                          # Nb Copy var. in sadmin.cfg
    BID="$2"                                                            # Daily,Weekly,Monthly,Yearly
    BDIR="$3"                                                           # Directory where backup are
    BKEEP="$4"                                                          # Nb copies a preserver
  
    cd "$BDIR"                                                          # Go in Backup Directory
    if [ $? -ne 0 ] ; then sadm_write_err "Can't change to directory $BDIR - No purge" ;return 1 ;fi
    
    sadm_write_log " " 
    sadm_write_log "$(printf %10s |tr ' ' '=')"
    sadm_write_log "[$BID] backup currently on disk:"
    du -h | grep -Ev "@eaDir|\.$" | nl | while read ln ;do sadm_write_log "  - ${ln}" ;done
    sadm_write_log "  - For [$BID] backup, you wish to keep '$BKEEP' copies." 
    sadm_write_log "  - Modify this value, by changing the value of '$BTYPE' in \$SADMIN/cfg/sadmin.cfg."

    backup_count=$(ls -1| grep -v '@eaDir' | awk -F'-' '{ print $1 }' |sort -r |uniq |wc -l)
    b2del=$(($backup_count - $BKEEP))                                     # Calc. Nb. Days to remove
    #sadm_write_log " "
    sadm_write_log "  - You currently have $backup_count copies of [$BID] backup(s)."

    # If current number of backup days on disk is greater than nb. of backup to keep, then cleanup.
    if [ "$backup_count" -gt "$BKEEP" ]
        then sadm_write_log "  - So we need to delete $b2del copy of '[$BID]' backup."
             ls -1|awk -F'-' '{ print $1 }' |sort -r |uniq |tail -$b2del > $SADM_TMP_FILE3
             cat $SADM_TMP_FILE3 |while read ln ;do sadm_write_log "Deleting ${ln}" ;rm -fr ${ln}* ;done
             sadm_write_log " "
             sadm_write_log "  - [$BID] backup currently on disk after cleanup."
             du -h . | grep -v '@eaDir' | while read ln ;do sadm_write_log "${ln}" ;done
        else sadm_write_log "  - No clean up needed"
    fi
    return 0                                                            # Return to caller
}


# ==================================================================================================
#                Mount the NFS Directory where all the backup files will be stored
# ==================================================================================================
mount_nfs()
{
    # Make sur the Local Mount Point Exist ---------------------------------------------------------
    if [ ! -d ${LOCAL_MOUNT} ]                                          # Mount Point doesn't exist
        then sadm_write_log "  - Create local mount point ${LOCAL_MOUNT}"   # Advise user we create Dir.
             mkdir ${LOCAL_MOUNT}                                       # Create if not exist
             if [ $? -ne 0 ]                                            # If Error trying to mount
                then sadm_write_err "[ ERROR ] Failed to create directory ${LOCAL_MOUNT}, process aborted."
                return 1                                                # End Function with error
             fi
             chmod 775 ${LOCAL_MOUNT}                                   # Change Protection
    fi


    # UnMount the mount point in case it's actually mounted, 
    REM_MOUNT="${SADM_BACKUP_NFS_SERVER}:${SADM_BACKUP_NFS_MOUNT_POINT}"
    umount ${LOCAL_MOUNT} > /dev/null 2>&1                              # Make sure not mounted
    sadm_write_log "  - Mounting NFS Drive on ${SADM_BACKUP_NFS_SERVER}."   # Show NFS Server Name

    # Mount the NFS mount point where the backup will reside
    if [ "$SADM_OS_TYPE" = "DARWIN" ]                                   # If on MacOS
        then sadm_write_log "mount -t nfs -o resvport,rw ${REM_MOUNT} ${LOCAL_MOUNT}"
             mount -t nfs -o resvport,rw ${REM_MOUNT} ${LOCAL_MOUNT} 1>>$SADM_LOG 2>>$SADM_ELOG
             RC=$?
        else NFS_OPT="-t nfs -o vers=$SADM_BACKUP_NFS_SERVER_VER "      # If on Linux 
             sadm_write_log "  - mount $NFS_OPT ${REM_MOUNT} ${LOCAL_MOUNT}" 
             mount $NFS_OPT ${REM_MOUNT} ${LOCAL_MOUNT} 1>>$SADM_LOG 2>>$SADM_ELOG
             RC=$?
             if [ $RC -ne 0 ]                                           # Err Cannot allocate memory  
                then sadm_write_log "  - Dropping the cache to free some memory."
                     sadm_write_log "  - sync; sync; echo 3 > /proc/sys/vm/drop_caches"
                     sync; sync; echo 3 > /proc/sys/vm/drop_caches      # Free memory dropping cache
                     mount $NFS_OPT ${REM_MOUNT} ${LOCAL_MOUNT} 1>>$SADM_LOG 2>>$SADM_ELOG
                     RC=$?
             fi
    fi
    if [ $RC -ne 0 ]                                                    # If Error trying to mount
        then sadm_write_err "[ ERROR ] ($RC) Mount NFS failed - backup aborted."
             sadm_write_err "  - Check if NFS server (${SADM_BACKUP_NFS_SERVER}) is still available." 
             sadm_write_err "  - Check if the network connection is working."
             return 1                                                   # End Function with error
        else sadm_write_log "  - NFS mount succeeded."                  # NFS Mount Succeeded Msg
    fi


    # Create the Hostname Main Backup Directory
    F="${LOCAL_MOUNT}/${SADM_HOSTNAME}"
    if [ ! -d "$F" ]                                                    # Check if Server Dir Exist
        then mkdir "$F"  1>>$SADM_LOG 2>>$SADM_ELOG                     # If Not Create it
             if [ $? -ne 0 ]                                            # If Error trying to mount
                then sadm_write_err "[ ERROR ] Could not create today backup directory '$F'."
                     return 1                                           # End Function with error
                else sadm_write_log "[ OK ] Main backup directory created '$F'."
             fi
    fi
    chmod 775 "$F" >/dev/null 2>&1                                      # Assign Permission
    return 0
}


# ==================================================================================================
#                                Unmount NFS Backup Directory
# ==================================================================================================
umount_nfs()
{
    #sadm_write_log " "
    LOCAL_MOUNT="$1" 

    cd /tmp                                                             # Go to /tmp to unmount   
    sadm_write_log "  - Unmounting NFS mount directory [$LOCAL_MOUNT]"
    umount "$LOCAL_MOUNT" >>$SADM_LOG 2>&1                              # Umount Just to make sure
    if [ $? -ne 0 ]                                                     # If Error trying to mount
        then sadm_write_err "[ ERROR ] Unmounting NFS Directory [$LOCAL_MOUNT]" 
             sadm_write_err "  - Please check if the NFS server may be still available."
             return 1                                                   # End Function with error
        else sadm_write_log "  - NFS Directory [$LOCAL_MOUNT] unmounted successfully." 
    fi
    return 0
}




# --------------------------------------------------------------------------------------------------
# Command line Options functions
# Evaluate Command Line Switch Options Upfront
# By Default (-h) Show Help Usage, (-v) Show Script Version,(-d0-9] Set Debug Level 
# -d[0-9] Set Debug Level  
# -h) Show Help Usage, 
# -n) Do not compress backup.
# -v) Show Script Version,  
# -w) Get a warning if the file or directory in the backup list doesn't exist. 
# -X) Delete the script PID file before running the script.
# --------------------------------------------------------------------------------------------------
function cmd_options()
{
    COMPRESS="ON"                                                       # Backup Compression Default
    SHOW_WARNING="N"                                                    # Don't show warning
    while getopts "d:hnvwX" opt ; do                                    # Loop to process Switch
        case $opt in
            d) SADM_DEBUG=$OPTARG                                       # Get Debug Level Specified
               num=$(echo "$SADM_DEBUG" | grep -E ^\-?[0-9]?\.?[0-9]+$)  # Valid is Level is Numeric
               if [ "$num" = "" ]                                       # No it's not numeric 
                  then printf "\nDebug Level specified is invalid.\n"   # Inform User Debug Invalid
                       show_usage                                       # Display Help Usage
                       exit 1                                           # Exit Script with Error
               fi
               printf "Debug Level set to ${SADM_DEBUG}.\n"             # Display Debug Level
               ;;                                                       
            h) show_usage                                               # Show Help Usage
               exit 0                                                   # Back to shell
               ;;
            v) sadm_show_version                                        # Show Script Version Info
               exit 0                                                   # Back to shell
               ;;
            n) COMPRESS="OFF"                                           # No Compress backup
               ;;               
            X) /usr/bin/rm -f "${SADMIN}/tmp/${SADM_INST}.pid" >/dev/null 2>&1
               printf "\n${BOLD}${BLINK}${YELLOW}The PID File ("${SADMIN}/tmp/${SADM_INST}.pid") is now removed.${NORMAL}\n" 
               ;;
            w) SHOW_WARNING="Y"                                         # Show warning 
               ;;               
           \?) printf "\nInvalid option: -${OPTARG}.\n"                 # Invalid Option Message
               show_usage                                               # Display Help Usage
               exit 1                                                   # Exit with Error
               ;;
        esac                                                            # End of case
    done                                                                # End of while
    return 
}


#===================================================================================================
# MAIN CODE START HERE
#===================================================================================================

    cmd_options "$@"                                                    # Check command-line Options    
    sadm_start                                                          # Create Dir.,PID,log,rch
    backup_setup                                                        # Create Necessary Dir.
    if [ $? -ne 0 ] ; then umount_nfs "$LOCAL_MOUNT" ; sadm_stop 1 ; exit 1 ; fi  
    create_backup                                                       # Create TGZ of Selected Dir
    SADM_EXIT_CODE=$?                                                   # Save Backup Result Code
    clean_backup_dir                                                    # Delete Old Backup
    sadm_stop $SADM_EXIT_CODE                                           # Close & Trim rch,log,pid
    exit $SADM_EXIT_CODE                                                # Exit With Global Err (0/1)
