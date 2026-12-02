#! /usr/bin/env bash
#---------------------------------------------------------------------------------------------------
#   Author      :   Jacques Duplessis
#   Script Name :   sadm_requirements.sh
#   Date        :   2019/03/17
#   Requires    :   sh and SADMIN Shell Library
#   Description :   Check if all SADMIN Tools requirements are met (-i install missing package)
#
# Note : All scripts (Shell,Python,php), configuration file and screen output are formatted to 
#        have and use a 100 characters per line. Comments in script always begin at column 73. 
#        You will have a better experience, if you set screen width to have at least 100 Characters.
# 
# --------------------------------------------------------------------------------------------------
#
#   This code was originally written by Jacques Duplessis <sadmlinux@gmail.com>.
#   Developer Web Site : https://sadmin.ca
#
#   The SADMIN Tool is free software; you can redistribute it and/or modify it under the terms
#   of the GNU General Public License as published by the Free Software Foundation; either
#   version 2 of the License, or (at your option) any later version.
#
#   SADMIN Tools are distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY;
#   without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
#   See the GNU General Public License for more details.
#
#   You should have received a copy of the GNU General Public License along with this program.
#   If not, see <https://www.gnu.org/licenses/>.
# 
# --------------------------------------------------------------------------------------------------
# Version Change Log 
#
# 2019_03_17 install v1.0 Initial Version.
# 2019_03_20 install v1.1 Verify if SADMIN requirement are met and -i to install missing requirement.
# 2019_03_29 install v1.2 Add 'chkconfig' command requirement if running system using SYSV Init.
# 2019_04_07 install v1.3 Use color variables from SADMIN Library.
# 2019_05_16 install v1.4 Don't generate the RCH file & allow running multiple instance of script.
# 2019_10_30 install v1.5 Remove 'facter' requirement.
# 2019_12_02 install v1.6 Fix Mac OS crash.
# 2020_04_01 install v1.7 Replace function sadm_writelog() with N/L incl. by sadm_write() No N/L Incl.
# 2020_04_29 install v1.8 Remove arp-scan from the SADMIN server requirement list.
# 2020_11_20 install v1.9 Added package 'wkhtmltopdf' installation to server requirement.
# 2021_04_02 install v1.10 Fix crash when trying to install missing package.
# 2022_04_10 install v1.11 Depreciated `lsb_release` for AlmaLinux 9, RHEL 9, Rocky 9 CentOS 9.
# 2022_05_10 install v1.12 Using now 'mutt' instead of 'mail'.
# 2022_07_19 install v1.13 Update of the list of commands and package require by SADMIN.
# 2023_04_27 install v1.14 Add 'base64' command to requirement list.
# 2023_12_21 install v1.15 Revision of the list of the packages require.
#@2024_04_21 install v1.16 Replace 'sadm_write' by 'sadm_write_log' and 'sadm_write_err'.
#@2025_02_22 install v1.17 Replace 'command_available()' by the one in library 'sadm_get_command_path()'.
#@2026_06_16 install v1.18 Change the test to verify if we are on the server admin.
#@2026_11_16 install v1.19 Add 'jq' command to requirements, it's a common tool when using JSON files.
#@2026_12_01 install v02.01.00 Almost complete rewrite, more robust, more efficient & user friendly.

# --------------------------------------------------------------------------------------------------
trap 'sadm_stop 1; exit 1' 2                                            # INTERCEPT LE ^C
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
export SADM_HOSTNAME=$(hostname -s)                        # Host name without Domain Name
export SADM_OS_TYPE=$(uname -s|tr '[:lower:]' '[:upper:]') # Return LINUX,AIX,DARWIN,SUNOS 
export SADM_USERNAME=$(id -un)                             # Current user name.
export SADM_DEBUG=0                                        # Debug Level(0-9), 0 = NoDebug
export SADM_EXIT_CODE=0                                    # Pgm. Default Exit Code
export SADM_PN=$(basename "$0")                            # Script name(with extension)
export SADM_INST="${SADM_PN%.*}"                           # Script name(without extension)
export SADM_TPID="$$"                                      # Script Process ID.

export SADM_VER='02.01.00'                                 # Your Current Script Version
export SADM_DESC="Check if all SADMIN Tools requirements are present (-i install missing packages)."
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
#export SADM_MAX_LOGLINE=0                                  # Nb of Lines to trim (0=NoTrim)
#export SADM_MAX_RCHLINE=35                                 # Nb of Lines to trim (0=NoTrim)
# -------------------  E N D   O F   S A D M I N   C O D E    S E C T I O N  -----------------------



# Include the SADMIN Library as a interface tools to the oeperating System.
printf "$(date "+%C%y.%m.%d %H:%M:%S") Loading SADMIN O/S Shell Library\n"
source "${SADMIN}/lib/sadmlib_os.sh"                                    # SADMIN O/S Shell Library


#===================================================================================================
# Scripts Variables 
#===================================================================================================
INSTREQ=0                                   ; export INSTREQ            # 0=DryRun 1=Install Missing
package_type="$(sadm_get_packagetype)"      ; export package_type       # System Pack Type (rpm,deb)
#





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
    printf "\n  ${byellow}[-i]${reset}\t\tInstall missing package(s)."    
    printf "\n  ${byellow}[-v]${reset}\t\tShow script version and information."
    printf "\n  ${byellow}[-X]${reset}\t\tRemove the PID file & run script."
    printf "\n\n"
}


## --------------------------------------------------------------------------------------------------
## On System that are running an O/S that is Part on the Debian Family, with update 'apt' cache.
## --------------------------------------------------------------------------------------------------
#sadm_refresh_apt_cache()
#{
#    sadm_write_log "${YELLOW}${BOLD}Download a fresh list of available software packages${NORMAL}"
#    if [[ "$(sadm_get_packagetype)" == "deb" ]]                         # Only on Debian Family
#        then sadm_write_log "   - Running 'apt update'"
#             apt update >> $SADM_LOG 2>&1                               # Get Package List From Rep
#             RC=$?                                                      # Save Exit Return Code
#             if [[ "$RC" -eq 0 ]]                                       # atp cache was refresh OK
#                 then msg="[ OK ] The 'apt' cache is now updated."      # Show user
#                 else msg="[ ERROR ] When running 'apt update' we got some error(s)."
#             fi
#             sadm_write_log "$msg"
#    fi 
#    return $RC
#}
#




# --------------------------------------------------------------------------------------------------
# THIS FUNCTION IS USED TO INSTALL A MISSING PACKAGE THAT IS REQUIRED BY SADMIN TOOLS
#                       THE PACKAGE TO INSTALL IS RECEIVED AS A PARAMETER
# --------------------------------------------------------------------------------------------------
install_package()
{
    # Check if we received at least 2 parameters.
    if [ $# -ne 2 ]                                                      # Should have rcv 2 Param
        then sadm_write_log "Nb. Parameter received by $FUNCNAME function is incorrect."
             sadm_write_log "Please correct your script - Script Aborted.\n" # Advise User to Correct
             sadm_stop 1                                                 # Prepare exit gracefully
             exit 1                                                      # Terminate the script
    fi

    PACKAGE_RPM="$1"                                                     # RedHat/CentOS/Fedora Pkg
    PACKAGE_DEB="$2"                                                     # Ubuntu/Debian/Raspian Deb
    if [[ "$#" -eq 3 ]] && [[ "$3" != "" ]] ; then epel_activated=1 ; else epel_activated=0 ;fi
    
    case "$package_type"  in

        "rpm")  if [[ "$SADM_QUIET" == 'N' ]] 
                    then sadm_write_log "[ INFO ] Installing the Package '$PACKAGE_RPM'" 
                fi 
                dnf -y install "'$PACKAGE_RPM'" >> $SADM_LOG 2>&1         # Install package
                RC=$?                                                     # Save Return Code
                if [[ "$RC" -eq 0 ]] 
                    then msg="[ OK ] Package now installed, '$PACKAGE_RPM'." 
                    else msg="[ INFO ] Package '$PACKAGE_RPM' couldn't be installed." 
                fi 
                if [[ "$SADM_QUIET" == 'N' ]] ; then sadm_write_log "$msg" ; fi
                ;;

        "deb")  if [[ "$SADM_QUIET" == 'N' ]] 
                    then sadm_write_log "[ INFO ] Installing package '$PACKAGE_DEB'."
                fi 
                apt -y install '$PACKAGE_DEB' >>$SADM_LOG 2>&1
                RC=$?                                                     # Save Return Code
                if [[ "$RC" -eq 0 ]] 
                    then msg="[ OK ] Package now installed, '$PACKAGE_DEB'." 
                    else msg="[ INFO ] Package '$PACKAGE_DEB' couldn't be installed." 
                fi 
                if [[ "$SADM_QUIET" == 'N' ]] ; then sadm_write_log "$msg" ;fi
                ;;
    esac
    return $RC                                                          # 0=Installed 1=Error
}





#---------------------------------------------------------------------------------------------------
#"""
# sadm_is_package_available()
# 
# This function verify if a package name is available on the system.
#   - It Determine the installation package type of current O/S (deb,rpm).
#
# Parameter(s)  : 
#   1) Name of the rpm package to verify (and install if option -i use).
#       The name could be blank if no rpm package to install, but 2nd parameter must be specified.
#   2) The name of the rpm package to verify (and install if option -i use)
#       The name could be blank if no deb package to install, but 1st parameter must be specified.
#   3) Optionnal name of the command that you need.
#
# Return Value : 
#   0 - If the Package exist 
#   1 - If the package doesn't exist
#"""
#---------------------------------------------------------------------------------------------------
sadm_is_package_available() {
    
    # Save rpm packgae name & remove leading & trailing space
    RPM_PACK="$(echo "$1" | xargs)"                                     # rpm Package Name

    # Save deb packgae name & remove leading & trailing space
    DEB_PACK="$(echo "$2" | xargs)"                                     # deb Package Name

    # If Third parameter specified (name of command), save it and get full path of command
    if [[ $# -gt 2 ]]                                                   # if third param specified
        then CMD="$(echo "$3" | xargs)"                                 # Cmd that need the package
             CMD_PATH=$(sadm_get_command_path "$C_CMD")                 # Get CMD fullPath 
        else CMD=""                                                     # No Command received
             CMD_PATH=""                                                # So no path to command
    fi

    case "$package_type"  in
        "rpm" ) if [[ "$RPM_PACK" == "" ]] ; then return 0 ; fi    
                result=$(rpm -q $RPM_PACK)                              # Query rpm DB
                if [ $? -eq 0 ]                                         # Ok Package found
                    then if [[ "$SADM_QUIET" == 'Y' ]] ;then return 0 ;fi # If no action msg require
                         if [[ "$CMD_PATH" == "" ]] 
                            then sadm_write_log "[ OK ] Already installed, Package $RPM_PACK ($result)."
                            else sadm_write_log "[ OK ] Already installed, $CMD_PATH ($result)."
                         fi
                         return 0                                       # Ok Package exist, return 0 
                fi 
                if [[ $SADM_QUIET == 'N' ]] 
                    then sadm_write_log "[ INFO ] Package '$RPM_PACK' is not installed." 
                fi
                if [ $INSTREQ -eq 1 ]                                   # -i option specify=install
                    then install_package "$RPM_PACK" "$DEB_PACK"        # Go Install Package
                    else return 1                                       # Don't want to install RC=1
                fi
                # Check again if package is now installed
                result=$(rpm -q $RPM_PACK)                              # Query rpm DB
                if [ $? -eq 0 ]                                         # Ok Package found
                    then if [[ $SADM_QUIET == 'Y' ]] ;then return 0 ;fi # No msg wanted back2caller
                         sadm_write_log "[ OK ] $CMD_PATH is now installed ($result)." 
                         return 0                                       # Ok Package exist, return 0 
                    else if [[ $SADM_QUIET == 'Y' ]] ;then return 1 ;fi # No msg wanted back2caller
                         sadm_write_log "[ WARNING ] '$RPM_PACK' couldn't be installed, $result." 
                         return 1
                fi 
                return 1                                                # RPM not present on system
                ;;

        "deb" ) if [[ "$DEB_PACK" == "" ]] ; then return 0 ; fi
                result=$(dpkg-query -W "$DEB_PACK" >/dev/null 2>&1)
                if [ $? -eq 0 ]                                         # Ok Package found
                    then if [[ "$SADM_QUIET" == 'Y' ]] ;then return 0 ;fi # If no action msg require
                         result=$(apt policy "$DEB_PACK" 2>/dev/null | grep -i candidate | awk '{ print $2}')
                         if [[ "$CMD_PATH" == "" ]] 
                            then sadm_write_log "[ OK ] Already installed, Package $DEB_PACK ($result)."
                            else sadm_write_log "[ OK ] Already installed, $CMD_PATH ($result)."
                         fi
                         return 0                                       # Ok Package exist, return 0 
                fi 
                if [[ $SADM_QUIET == 'N' ]] 
                    then sadm_write_log "[ INFO ] Package '$DEB_PACK' is not installed." 
                fi
                if [ $INSTREQ -eq 1 ]                                   # -i option specify=install
                    then install_package "$RPM_PACK" "$DEB_PACK"        # Go Install Package
                    else return 1                                       # Don't want to install RC=1
                fi
                # Check again if package is now installed
                result=$(dpkg-query -W $DEB_PACK)                        # Query deb DB
                if [ $? -eq 0 ]                                         # Ok Package found
                    then if [[ $SADM_QUIET == 'Y' ]] ;then return 0 ;fi # No msg wanted back2caller
                         result=$(dpkg-query -W $DEB_PACK | awk '{print $2}') # Get Package version
                         sadm_write_log "[ OK ] Now installed, $CMD_PATH ($result)." 
                         return 0                                       # Ok Package exist, return 0 
                    else if [[ $SADM_QUIET == 'Y' ]] ;then return 1 ;fi # No msg wanted back2caller
                         sadm_write_log "[ WARNING ] '$DEB_PACK' couldn't be installed, $result." 
                         return 1
                fi 
                return 1                                                # RPM not present on system
                ;;
        *)      sadm_write_err "Package type $package_type is not supported yet" 
                return 1
                ;;
    esac
    return 0
}




#---------------------------------------------------------------------------------------------------
#"""
# sadm_check_client_requirements()
# 
# This function verify if a package name is available on the system.
#   - It determine the installation package type of current O/S (deb,rpm).
#
# Parameter(s)  : 
#   None
#
# Return Value : 
#   0  = If all requirements are met.
#  [n] = The 'n' represent the number of packages that are missing.
#"""
#---------------------------------------------------------------------------------------------------
sadm_check_client_requirements() 
{
    sadm_write_log " "
    sadm_write_log "${YELLOW}${BOLD}SADMIN client requirements${NORMAL}"

    # Package requirements for X86_64 SADMIN client.
    # Every elements in the array have 3 columns.
    # Use the one that solve your need.
    #
    #   - Column 1) Command you want to install (if known")
    #   - Column 2) RPM Package Name
    #   - Column 3) DEB Package Name    
    #
    #                 Command needed; RPM Package Name    DEB Package Name
    client_array=(    "dmidecode    ; dmidecode         ; dmidecode          "
                      "jq           ; jq                ; jq                 "
                      "rear         ; rear              ; rear               "
                      "syslinux     ; syslinux          ;                    "
                      "libwww-perl  ; perl-libwww-perl  ; libwww-perl        "
                      "lshw         ; lshw              ; lshw               "
                      "lsb-release  ; lsb_release       ; lsb-release        "
                      "crontab      ; cronie            ; cron               "
                      "             ; coreutils         ; coreutils          "
                      "nmon         ; nmon              ; nmon               "
                      "dig          ; bind-utils        ; bind9-dnsutils     "
                      "ethtool      ; ethtool           ; ethtool            "
                      "sudo         ; sudo              ; sudo               "
#                      "chkconfig    ; chkconfig         ; chkconfig          "
                      "base64       ; coreutils         ; coreutils          " 
                      "ifconfig     ; net-tools         ; net-tools          "
                      "sar          ; sysstat           ; sysstat            "
                      "parted       ; parted            ; parted             "
                      "perl         ; perl              ; perl-base          "
                      "mutt         ; mutt              ; mutt               "
                      "curl         ; curl              ; curl               "
                      "lscpu        ; util-linux        ; util-linux         "
                      "ssh          ; openssh-clients   ; openssh-client     "
                      "genisoimage  ;                   ; genisoimage        "
                      "rsync        ; rsync             ; rsync              "
                      "hwinfo       ; hwinfo            ; hwinfo             "
                      "bc           ; bc                ; bc                 "
                      "inxi         ; inxi              ; inxi               "
                      "             ; python3-setuptools; python3-setuptools "
                      "pip3         ; python3-pip       ; python3-pip        "
                      "             ; nfs-utils         ; nfs-common         "
                      "             ;                   ; apt-file           "
            )

    for wline in "${client_array[@]}"
        do
        C_CMD=$(echo $wline |awk -F\; '{print $1}' |awk '{$1=$1;print}') 
        C_RPM=$(echo $wline |awk -F\; '{print $2}' |awk '{$1=$1;print}') 
        C_DEB=$(echo $wline |awk -F\; '{print $3}' |awk '{$1=$1;print}') 
        if [[ "$C_CMD" == "rear" ]] && [[ "$(sadm_server_arch)" != "x86_64" ]] ; then continue ; fi 
        if [[ "$SADM_DEBUG" -gt 1 ]] ;then sadm_write_log "C_RPM='$C_RPM' C_DEB='$C_DEB' C_CMD='$C_CMD'" ;fi 
        sadm_is_package_available "$C_RPM" "$C_DEB" "$C_CMD"
        done 
    return 0 
}





#---------------------------------------------------------------------------------------------------
#"""
# sadm_check_server_requirements()
# 
# This function verify if a package 'name' is installed on the system.
#   - It take consideration, the O/S family '.deb' and '.rpm' file format.
#   - The command to execute the action, will be 'apt' or 'dnf' depending on the O/S.
#
# Parameter(s)  : 
#   None
#
# Return Value : 
#    0  - If all requiremnents are met.
#   [n] - 'n' Represent the number of packages that are missing.
#   
#"""
# --------------------------------------------------------------------------------------------------
sadm_check_server_requirements()
{
    sadm_write_log " "
    sadm_write_log "${YELLOW}${BOLD}SADMIN server requirements${NORMAL}"

    # Package requirements on the SADMIN server.
    # Every elements in the array have 3 columns.
    # Use the one that solve your need.
    #
    #   - Column 1) Command you want to be install (if known")
    #   - Column 2) RPM Package Name
    #   - Column 3) DEB Package Name
    server_array=(   
        "rrdtool  ; rrdtool                  ; rrdtool"
        "fping    ; fping                    ; fping"
        "php      ; php                      ; php"
        "         ; php-common               ; php-common"
        "         ; php-cli                  ; php-cli"
        "         ; php-mysqlnd              ; php-mysql "
        "         ; php-mbstring             ; "
        "httpd    ; httpd                    ; "
        "         ; httpd-tools              ; "
        "apache2  ;                          ; apache2"
        "         ;                          ; apache2-utils"
        "         ;                          ; libapache2-mod-php"
        "mariadb  ; mariadb-server           ; mariadb-server"
        "         ;                          ; mariadb-client"
        "openssl  ; openssl                  ; openssl"
        "         ; mod_ssl                  ; "
    )

    for wline in "${server_array[@]}"
        do
        C_CMD=$(echo $wline |awk -F\; '{print $1}' |awk '{$1=$1;print}') 
        C_RPM=$(echo $wline |awk -F\; '{print $2}' |awk '{$1=$1;print}') 
        C_DEB=$(echo $wline |awk -F\; '{print $3}' |awk '{$1=$1;print}') 
        if [[ "$SADM_DEBUG" -gt 1 ]] ;then sadm_write_log "C_RPM='$C_RPM' C_DEB='$C_DEB' C_CMD='$C_CMD'" ;fi 
        sadm_is_package_available "$C_RPM" "$C_DEB" "$C_CMD"
        done 

    return 0
}



#---------------------------------------------------------------------------------------------------
#"""
# main_process()
# 
# Execute every functions needed to perform verification and installation on the current O/S.
#
#   - It take consideration, the O/S family '.deb' and '.rpm' file format.
#   - The command to execute the action, will be 'apt' or 'dnf' depending on the O/S.
#
# Parameter(s)  : 
#   None
#
# Return Value : 
#    0 = Success
#    1 = Error occurred.
#   
#"""
# --------------------------------------------------------------------------------------------------
main_process() 
{

    # If script is run from command line, ask user if want to continue (To avoid causing problem).
    # System is a Server=N or Client
    check_server='Y'                                                  
    if [ $INSTREQ -eq 1 ]                                               # -i option specify=install
        then sadm_write_log "${YELLOW}${BOLD}Installation of missing requirements for SADMIN client.${NORMAL}"
             sadm_ask "Do you want to also install the SADMIN server requirements"
             if [ $? -eq 0 ] ; then check_server ='N'  ; else check_server ='Y' ;  fi 
    fi
    
    # On Debian Family, update the apt cache once here
    if [[ "$(sadm_get_packagetype)" == "deb" ]] ; then sadm_refresh_apt_cache ; fi 

    # For SADMIN client : Show and install (if use -i option) the SADMIN CLIENT requirements 
    sadm_check_client_requirements
    C_RC=$?                                                             # Save ReturnCode 0=OK 1=ERR

    # For SADMIN server : Show and install (if use -i option) the SADMIN SERVER requirements 
    if [[ "$check_server" == 'Y' ]] ; then sadm_check_server_requirements ; else S_RC=0 ; fi
    S_RC=$?                                                             # Save ReturnCode 0=OK 1=ERR

    RC=$((C_RC + S_RC))                                                 # Number of error counter
    return $RC
}





# Command line Options functions
# Evaluate Command Line Switch Options Upfront
# By Default (-h) Show Help Usage, (-v) Show Script Version,(-d0-9] Set Debug Level 
# --------------------------------------------------------------------------------------------------
function cmd_options()
{
    while getopts "hivd:" opt ; do                                      # Loop to process Switch
        case $opt in
            d) SADM_DEBUG=$OPTARG                                       # Get Debug Level Specified
               num=`echo "$SADM_DEBUG" | grep -E ^\-?[0-9]?\.?[0-9]+$`  # Valid is Level is Numeric
               if [ "$num" = "" ]                                       # No it's not numeric 
                  then printf "\nDebug Level specified is invalid.\n"   # Inform User Debug Invalid
                       show_usage                                       # Display Help Usage
                       exit 1                                           # Exit Script with Error
               fi
               printf "Debug Level set to ${SADM_DEBUG}."               # Display Debug Level
               ;;                                                       
            h) show_usage                                               # Show Help Usage
               exit 0                                                   # Back to shell
               ;;
            i) INSTREQ=1                                                # Install missing package
               ;;                                                       # No stop after each page
            v) sadm_show_version                                        # Show Script Version Info
               exit 0                                                   # Back to shell
               ;;
           \?) printf "\nInvalid option: -$OPTARG"                      # Invalid Option Message
               show_usage                                               # Display Help Usage
               exit 1                                                   # Exit with Error
               ;;
        esac                                                            # End of case
    done                                                                # End of while
    return 
}




# Script Start HERE
# --------------------------------------------------------------------------------------------------
    cmd_options "$@"                                                    # Check command-line Options    
    sadm_start                                                          # Create Dir.,PID,log,rch
    main_process                                                        # Main Process
    SADM_EXIT_CODE=$?                                                   # Save Process Return Code 
    sadm_stop $SADM_EXIT_CODE                                           # Close/Trim Log & Del PID
    exit $SADM_EXIT_CODE                                                # Exit With Global Err (0/1)
