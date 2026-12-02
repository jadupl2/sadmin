#!/usr/bin/env bash
#===================================================================================================
#  Author:    Jacques Duplessis
#  Title      sadmlib_std.sh
#  Date:      August 2015
#  Synopsis:  SADMIN  Shell Script Main Library
#
# --------------------------------------------------------------------------------------------------
# Description
# This file is not a stand-alone shell script; it provides functions to your scripts that source it.
#
# Note : All scripts (Shell,Python,php), configuration file and screen output are formatted to 
#        have and use a 100 characters per line. Comments in script always begin at column 73. 
#        You will have a better experience, if you set screen width to have at least 100 Characters.
# 
# --------------------------------------------------------------------------------------------------
# CHANGE LOG
# 2016_11_05 V2.0 Create log file earlier to prevent error message
# 2016_04_17 V2.1 Added Support for Linux Mint
# 2016_04_19 V2.2 Minor Modifications concerning Trimming the Log File
# 2017_07_03 V2.3 Cosmetic change (Use only 50 Dash line at start & end of script)
# 2017_07_17 V2.4 Split Second line of log header into two lines/ Change Timing Line
# 2017_08_12 V2.5 Print FQDN instead of hostname and SADM Lib Ver. in header of the log
# 2017_08_27 V2.6 If Log not in Append Mode, then no need to Trim - Change Log footer message accordingly
# 2017_09_23 V2.7 Add SQLite3 Dir & Name Plus Correct Typo Error in sadm_stop when testing for log trimming or not
# 2017_09_29 V2.8 Correct chown on ${SADMIN}/dat/net and Test creation and chown on www directories
# 2017_12_18 V2.9 Function were changed to run on MacOS and Some Restructuration was done
# 2017_12_23 V2.10 SSH Command line construction added at the end of script
# 2017_12_30 V2.11 Combine sadmlib_server into  , so one library from then on.
# 2018_01_03 V2.12 Added Check for facter command , if present use it get get hardware info
# 2018_01_05 V2.13 Remove Warning when command can't be found for compatibility
# 2018_01_23 V2.14 Add arc directory in usr/doc,usr/lib,usr/mon,setup and www/tmp/perf creation.
# 2018_06_10 V2.28 SADM_CRONTAB file change name (/etc/cron.d/sadm_osupdate)
# 2018_06_14 V2.29 Added test to make sure that /etc/environment contains "SADMIN=${SADMIN}" line
# 2018_07_07 V2.30 Move .sadm_osupdate crontab work file to $SADMIN/cfg
# 2018_07_16 V2.31 Fix sadm_stop function crash, when no parameter (exit Code) is recv., assume 1
# 2018_07_24 v2.32 Show Kernel version instead of O/S Codename in log header
# 2018_08_16 v2.33 Remove Change Owner & Protection Error Message while not running with root.
# 2018_09_04 v2.34 Load SlackHook and Smon Alert Type from sadmin.cfg, so avail. to all scripts.
# 2018_09_07 v2.35 Alerting System now support using Slack (slack.com).
# 2018_09_16 v2.36 Alert Group added to ReturnCodeHistory file to alert script owner if not default
# 2018_09_18 v2.37 Alert mechanism Update, Enhance Performance, fixes
# 2018_09_20 v2.38 Fix Alerting problem with Slack, Change chown bug and Set default alert group to 'default'
# 2018_09_22 v2.39 Change Alert Message Format
# 2018_09_23 v2.40 Added dir_housekeeping alert_sysadmin function
# 2018_09_25 v2.41 Enhance Email Standard Alert Message
# 2018_09_26 v2.42 Send Alert Include Message Subject now
# 2018_09_27 v2.43 Now Script log can be sent to Slack Alert
# 2018_09_30 v2.44 Some Alert Message was too long (Corrupting history file), have shorten them.
# 2018_10_04 v2.45 Error reported by scripts, issue multiple alert within same day (now once a day)
# 2018_10_15 v2.46 Remove repetitive lines in Slack Message and Email Alert
# 2018_10_20 v2.47 Alert not sent by client anymore,all alert are send by SADMIN Server(Avoid Dedup)
# 2018_10_28 v2.48 Only assign a Reference Number to 'Error' alert (Warning & Info not anymore)
# 2018_10_29 v2.49 Correct Type Error causing occasional crash
# 2018_10_30 v2.50 Use dnsdomainname to get current domain name if host cmd don't return it.
# 2018_11_09 v2.51 Add Link in Slack Message to view script log.
# 2018_11_09 v2.52 Update For Calculate CPU SPeed & for MacOS Mojave.
# 2018_12_08 v2.53 Fix problem determining domainname when DNS is server is down.
# 2018_12_14 v2.54 Fix Error Message when DB pwd file don't exist on server & Get DomainName on MacOS
# 2018_12_18 v2.55 Add ways to get CPU type on MacOS
# 2018_12_23 v2.56 Change way of getting CPU Information on MacOS 
# 2018_12_27 v2.57 If Startup and Shutdown scripts doesn't exist, create them from template.
# 2018_12_29 v2.58 Default logging ([B]oth) is now set to screen and log.
# 2019_01_11 Added: v2.59 Include definitions for backup & exclude list, avail to user.
# 2019_01_29 Change: v2.60 Improve the sadm_get_domainname function.
# 2019_02_05 Fix: v2.61 Correct type error. 
# 2019_02_06 Fix: v2.62 break error when finding system domain name.
# 2019server: v2.33 Minor changes_04_09 Update: v2.69 Fix tput error when running in batch mode and TERM not set.
# 2019_04_25 Update: v2.70 Read and Load 2 news sadmin.cfg variable Alert_Repeat,Textbelt Key & URL
# 2019_05_01 Update: v2.71 Correct problem while writing to alert history log.
# 2019_05_07 Update: v2.72 Function 'sadm_alert_sadmin' is removed, now using 'sadm_send_alert'
# 2019_05_08 Fix4ate: v2.76 Alert History epoch time (1st field) is always epoch the alert is sent.
# 2019_05_12 Feature: v2.77 Alerting System with Mail, Slack and SMS now fullu working.
# 2019_05_13 Update: v2.78 Minor adjustment of message format for history file and log.
# 2019_05_14 Update: v2.79 Alert via mail while now have the script log attach to the email.
# 2019_05_16 Update: v3.00 Only one summary line is now added to RCH file when scripts are executed.
# 2019_05_19 Update: v3.01 SADM_DEBUG_LEVEL change to SADM_DEBUG for consistency with Python Libr.
# 2019_05_20 Update: v3.02 Eliminate `tput` warning when TERM variable was set to 'dumb'.
# 2019_06_07 Update: v3.03 Create/Update the RCH file using the new format (with alarm type).
# 2019_06_11 Update: v3.04 Function send_alert change to add script name as a parameter.
# 2019_06_19 Fixes: v3.05 Fix problem with repeating alert.
# 2019_06_23 Improve: v3.06 Code reviewed and library optimization (300 lines were removed).
# 2019_06_23 nolog: v3.06a Correct Typo error, in email alert.
# 2019_06_23 nolog: v3.06b Correct Typo error, in email alert.
# 2019_06_25 Update: v3.07 Optimize 'send_alert' function.
# 2019_06_27 Nolog: v3.08 Change 'Alert' for 'Notification' in source & email '1 of 0' corrected.
# 2019_07_14 Update: v3.09 Change History file format , correct some alert issues.
# 2019_07_18 Update: v3.10 Repeat SysMon (not Script) Alert once a day if not solve the next day.
# 2019_08_04 Update: v3.11 Minor change to alert message format
# 2019_08_19 Update: v3.12 Added SADM_REAR_EXCLUDE_INIT Global Var. as default Rear Exclude List 
# 2019_08_19 Update: v3.13 Added Global Var. SADM_REAR_NEWCRON and SADM_REAR_CRONTAB file location
# 2019_08_23 Update: v3.14 Create all necessary dir. in ${SADMIN}/www for the git pull to work
# 2019_08_31 Update: v3.15 Change owner of web directories differently if on client or server.
# 2019_09_20 Update: v3.16 Foreground color definition, typo corrections.
# 2019_10_13 Update: v3.17 Added function 'sadm_server_arch' - Return system arch. (x86_64,armv7l,.)
# 2019_10_15 Update: v3.18 Enhance method to get host domain name in function $(sadm_get_domainname)
# 2019_10_30 Update: v3.19 Remove utilization of 'facter' (Depreciated)
# 2019_11_22 Update: v3.20 Change the way domain name is obtain on MacOS $(sadm_get_domainname).
# 2019_11_22 Update: v3.20 Change the way domain name is obtain on MacOS $(sadm_get_domainname).
# 2019_12_02 Update: v3.21 Add Server name in subject of Email Alert,
# 2020_01_12 Update: v3.22 When script run on SADMIN server, copy 'rch' & 'log' in Web Interface Dir.
# 2020_01_20 Update: v3.23 Place Alert Message on top of Alert Message (SMS,SLACK,EMAIL)
# 2020_01_21 Update: v3.24 For texto alert, put alert message on top of texto & don't show if 1 of 1
# 2020_01_21 Update: v3.25 Show the script starting date in the header. 
# 2020_02_01 Fix: v3.26 If on SADM Server & script don't use 'rch', gave error trying to copy 'rch'.
# 2020_02_19 Update: v3.27 Added History Archive File Definition
# 2020_02_25 Update: v3.28 Add 'export SADMIN=$INSTALLDIR' to /etc/environment, if not there.
# 2020_03_15 Update: v3.29 Change the way script info (-v) is shown.
# 2020_03_16 Update: v3.30 If not present, create Alert Group file (alert_group.cfg) from template.
# 2020_04_01 Update: v3.31 Function sadm_writelog() with N/L depreciated, replace by sadm_write().
# 2020_04_01 Update: v3.32 Function sadm_writelog() replaced by sadm_write in Library.
# 2020_04_04 Update: v3.33 New Variable SADM_OK, SADM_WARNING, SADM_ERROR to Show Status in Color.
# 2020_04_05 Update: v3.34 New Variable SADM_SUCCESS, SADM_FAILED to Show Status in Color.
# 2020_04_13 Update: v3.35 Correct Typo Error in SADM_ERROR
# 2020_04_13 Update: v3.36 Add @@LNT (Log No Time) var. to prevent sadm_write to put Date/Time in Log
# 2020_05_12 Fix: v3.37 Fix problem sending attachment file when sending alert by email.
# 2020_05_23 Fix: v3.38 Fix intermittent problem with 'sadm_write' & alert sent multiples times.
# 2020_06_09 Update: v3.39 Don't trim the log file, if $SADM_MAX_LOGLINE=0.
# 2020_06_06 Update: v3.40 When writing to log don't include time when prefix with OK,Warning,Error
# 2020_06_09 Update: v3.41 Don't trim the RCH file (ResultCodeHistory). if $SADM_MAX_RCHLINE=0.
# 2020_07_11 Fixes: v3.42 Date and time was not include in script log.
# 2020_07_12 Update: v3.43 When virtual system 'wmodel' return (VMWARE,VIRTUALBOX,VM)
# 2020_07_20 Update: v3.44 Change permission for log and rch to allow normal user to run script.
# 2020_07_23 New: v3.45 New function 'sadm_ask', show received msg & wait for y/Y (return 1) or n/N (return 0)
# 2020_07_29 Fix: v3.46 Fix date not showing in the log under some condition.
# 2020_08_10 New: v3.47 Add module "sadm_sleep", sleep for X seconds with progressing info.
# 2020_08_10 Fix: v3.48 Remove improper '::' characters to was inserted im messages.
# 2020_08_12 New: v3.49 Global Var. $SADM_UCFG_DIR was added to refer $SADMIN/usr/cfg directory.
# 2020_08_18 New: v3.50 Change Screen Attribute Variable (Remove 'SADM_', $SADM_RED is NOW $RED).
# 2020_08_19 Fix: v3.51 Remove some ctrl character from the log (sadm_write()).
# 2020_08_20 Fix: v3.52 Adjust sadm_write method
# 2020_09_05 Fix: v3.53 Added Start/End/Elapse Time to Script Alert Message.
# 2020_09_09 Update: v3.54 Remove server name from Alert message (already in subject)
# 2020_10_01 Update: v3.55 Add Host name in email, when alert come from sysmon.
# 2020_10_05 Update: v3.56 Remove export for screen attribute variables.
# 2020_11_24 Update: v3.57 Revisit and Optimize 'send_alert' function.
# 2020_12_02 Update: v3.58 Optimize and fix some problem with Slack ans SMS alerting function.
# 2020_12_12 Update: v3.59 Add 'sadm_capitalize"function, add PID TimeOut, enhance script footer.
# 2020_12_17 Update: v3.60 sadm_get_osname() on 'CentOSStream' now return 'CENTOS'.
# 2020_12_23 Fix: v3.61 Log Header (SADM_LOG_HEADER) & Footer (SADM_LOG_FOOTER) were always produce.
# 2020_12_24 Fix: v3.62 Fix problem with capitalize function.
# 2020_12_26 Update: v3.63 Add Global Variable SADM_WWW_ARC_DIR for Server Archive when deleted
# 2021_01_13 Update: v3.64 Code Optimization (in Progress)
# 2021_01_27 Update: v3.65 By default Temp files declaration done in caller
# 2021_02_27 Update: v3.66 Abort if user not part of '$SADM_GROUP' & fix permission denied message.
# 2021_03_24 Update: v3.67 Non root user MUST be part of 'sadmin' group to use SADMIN library.
# 2021_04_02 Fix: v3.68 Replace test using '-v' with '! -z' on variable.
# 2021_04_09 Fix: v3.69 Fix problem with disabling log header, log footer and rch file.
# 2021_04_10 Fix: v3.70 Fix Path to which command was not set properly because of defined alias.
# 2021_06_30 lib: v3.71 To be more succinct global variables were removed from log footer.
# 2021_08_06 nolog v3.72 $SADMIN/www/tmp directory default permission now set to 777 
# 2021_08_13 lib v3.73 New func. see Doc sadm_lock_status  sadm_unlock_system sadm_check_system_lock
# 2021_08_17 lib v3.74 Performance improvement.
# 2021_09_09 lib v3.75 'sadm_write_err $msg' function added to write to log and error log.
# 2021_09_13 lib v3.76 Enhance script log header to be more concise, yet have more information.
# 2021_09_14 lib v3.77 If script desc. "SADM_DESC" is available , print it in log header.
# 2021_09_15 lib v3.78 Function "sadm_show_version" will show Script Desc. ($SADM_DESC) if Avail.
# 2021_09_30 lib v3.79 Various small little corrections.
# 2021_10_20 lib v3.80 Merge 'slack channel file' with 'alert group' & change log footer.
# 2021_11_07 lib v3.81 Set new 'SADM_RRDTOOL' variable that contain location of 'rrdtool' command.
# 2021_12_02 lib v3.82 Improve 'sadm_server_model' function.
# 2021_12_12 lib v3.83 Fix 'sadm_server_vg' wasn't returning proper size under certain condition.
# 2021_12_20 lib v3.84 Load additional options from the SADMIN configuration file.
# 2022_02_16 lib v3.85 Fix: Serial number return by 'sadm_server_serial()' on iMac was incomplete.
# 2022_04_04 lib v3.86 Replace use of depreciated 'lsb_release' in RHEL v9. 
# 2022_04_10 lib v3.87 When PID exist don't reinitialize the script log.  
# 2022_04_11 lib v3.88 Use '/etc/os-release' file instead of depreciated 'lsb_release' command.
# 2022_04_14 lib v3.89 Fix problem getting O/S version on old RHEL version.
# 2022_04_30 lib v3.90 New function 'sadm_lock_system','sadm_unlock_system','sadm_check_system_lock'.
# 2022_05_03 lib v3.91 Read smtp server info from sadmin.cfg.
# 2022_05_10 lib v3.92 Replace 'mail' command (not avail on RHEL 9) by 'mutt'.
# 2022_05_12 lib v3.93 Move 'sadm_send_alert()' & 'write_alert_history()' to sadm_fetch_client.
# 2022_05_19 lib v3.94 Fix intermittent permission error message when was not running as 'root'.
# 2022_05_20 lib v3.95 Bug fix with 'sadm_capitalize()' function on RHEL(5,4)
# 2022_05_23 lib v3.96 Function 'sadm_write_err()' now write to error log AND regular log.
# 2022_05_25 lib v3.97 Added new global variables 'SADM_ROOT_ONLY' and 'SADM_SERVER_ONLY'.
# 2022_05_25 lib v3.98 Minor text modification related to PID expiration.
# 2022_06_14 lib v3.99 Fix problem 'sadm_get_oscodename()'.
# 2022_07_02 lib v04.00 Fix problem with 'sadm_server_core_per_socket()' function under RHEL 9.
# 2022_07_07 lib v04.01 Add verbosity to 'sadm_sleep()' and fix 'sadm_sendmail()' subject problem.
# 2022_07_12 lib v04.02 Change group of some web directories to solve web system removal error.
# 2022_07_20 lib v04.03 Cmd 'lsb_release' depreciated ? not available on Alma9,Rocky9,CentOS9,RHEL9
# 2022_07_27 lib v04.04 Fix problem related to PID in startup.
# 2022_07_30 lib v04.05 Update 'sadm_sendmail()' fourth parameter (attachment) is now optional.
# 2022_08_22 lib v04.06 Update 'sadm_server_type()' better detection if physical or virtual system.
# 2022_08_24 lib v04.07 Creation of $SADM_TMP_FILE1[1,2,3] done in SADMIN section & remove by stop().
# 2022_08_25 lib v04.08 Change message of the system lock/unlock function.
# 2022_08_26 lib v04.09 Lock file move from $SADMIN/tmp to $SADMIN so it's not remove upon startup.
# 2022_09_04 lib v04.10 Depreciate 'sadm_writelog' to 'sadm_write_log' for standardization.
# 2022_09_20 lib v04.11 MacOS 'arch' is returning i386, change 'sadm_server_arch' to use 'uname -m'.
# 2022_09_20 lib v04.12 MacOS change 'sadm_get_osmajorversion' so it return an integer after v10.
# 2022_09_25 lib v04.13 MacOS architecture was wrong in script header ('arch' command return i386?).
# 2022_11_16 lib v04.14 Remove initialization of $SADM_DEBUG (Set in SADMIN section of script).
# 2023_01_06 lib v04.15 Can now add a suffix to script name in RCH file (Use var. SADM_RCH_DESC).
# 2023_01_27 lib v04.16 Optimize the start function.
# 2023_02_14 lib v04.17 Remove the usage of SADM_RCH_DESC.
# 2023_03_03 lib v04.18 sadm_start() now clear error log '*_e.log' even when 'SADM_LOG_APPEND="Y"'
# 2023_03_04 lib v04.19 Lock file content & owner updated. 
# 2023_04_13 lib v04.20 Load new variables 'SADM_REAR_DIF' 'SADM_REAR_INTERVAL' from sadmin.cfg.
# 2023_04_13 lib v04.21 Load new variable 'SADM_BACKUP_INTERVAL' from sadmin.cfg use on backup page.
# 2023_04_14 lib v04.22 SADMIN server email account pwd now taken from $SADMIN/cfg/.gmpw.
# 2023_04_14 lib v04.23 SADMIN client email account pwd now taken from encrypted $SADMIN/cfg/.gmpw64.
# 2023_04_14 lib v04.24 Change email pwd ($SADMIN/cfg/.gmpw) on SADM server to generate new .gmpw64.
# 2023_05_24 lib v04.25 Umask is now shown in the script header output.
# 2023_06_06 lib v04.26 Set file permission on email password file to prevent problem.
# 2023_08_20 lib v04.27 Code optimization, LIBRARY LOAD A LOT FASTER (So scripts run faster).
# 2023_09_22 lib v04.28 Change default values of SADM_*_KEEPDAYS.
# 2023_09_26 lib v04.29 Code optimization : To function "sadm_get_command_path()".
# 2023_12_21 lib v04.31 Fix problem when copying log and rch when initially created and user isn't root.
# 2023_12_22 lib v04.32 Eliminate 'cp' error message in 'sadm_stop()'' function, when file is missing.
# 2023_12_22 lib v04.33 Add user message when user is not part if the SADMIN group.
# 2023_12_26 lib v04.34 Minor fix, file permission verification.
# 2023_12_29 lib v04.35 Minor bug fix
# 2024_01_16 lib v04.36 Modify sadm_start() to advise user when permission don't allow user to write to log.
# 2024_01_18 lib v04.37 Error given when processing an invalid rch file.
#@2024_03_13 lib v04.38 User assigned to the 'vboxusers' group.
#@2024_03_20 lib v04.39 Load new Global variables for VM from \$SADMIN/cfg/sadmin.cfg
#@2024_04_02 lib v04.40 Function 'sadm_write_log' will now print in color for [ OK ], [ ERROR ], ...
#@2024_04_22 lib v04.41 Alert housekeeping, add 'SADM_DAYS_HISTORY' & ´SADM_MAX_ARC_LINE' to $SADM_CFG_FILE.
#@2024_04_23 lib v04.42 Add option to send email on startup and on shutdown in sadmin.cfg.
#@2024_05_15 lib v04.43 function 'sadm_stop()' now delete empty .rch at the end of execution.
#@2024_05_17 lib v04.44 function 'sadm_stop()' remove last dotted line, before adding result status line.
#@2024_05_18 lib v04.45 function 'sadm_stop()' remove debugging lines
#@2024_07_11 lib v04.46 function 'sadm_ask()' added [C] cancel option.
#@2024_08_12 lib v04.47 Minor changes (perl)
#@2024_08_26 lib v04.48 When timeout is reach, check if script is still running before starting a new one.
#@2024_09_01 lib v04.49 Add the 'From:' email in function 'sadm_sendmail()''
#@2024_10_31 lib v04.50 Add new variable to sadmin.cfg for Virtual Box export new feature.
#@2024_11_01 lib v04.51 sadm_get_osname() was not returning the right O/S under certain condition.
#@2024_11_11 lib v04.52 Add two Global var. accessible to any script 'SADM_VMLIST' & 'SADM_VMHOSTS'.
#@2024_12_16 lib v04.54 On Debian the 'sadm_get_osversion()' did not return the minor version number.
#@2024_12_27 lib v04.55 Under certain condition, 'sadm_get_host_ip' wasn't returning proper IP.
#@2025_01_07 lib v04.56 Fix for Debian the 'sadm_get_osversion()' did not return the minor version.
#@2025_01_23 lib v04.57 Refine locking (Added sadm_show_lock, sadm_unlock sadm_lock, sadm_lock_status 
#@2025_01_30 lib v04.58 3 New global var. for NFS mount in sadmin.cfg, initialize when loading library
#@2025_01_30 lib v04.58 SADM_VM_EXPORT_NFS_SERVER_VER,SADM_BACKUP_NFS_SERVER_VER,SADM_REAR_NFS_SERVER_VER
#@2025_01_30 lib v04.59 Fix some problems these 2 functions 'sadm_get_host_ip() and sadm_get_fqdn()'.
#@2025_03_05 lib v04.60 Change syntax of some command
#@2025_03_25 lib v04.61 Add an alternative way the get current host IP.
#@2025_04_09 lib v04.62 Minor enhancements et fixes. 
#@2025_04_22 lib v04.63 Refine the sadm_server_model() function to return the right model name.
#@2025_05_07 lib v04.64 Add SADM_QUIET (Y/N) variable to control the output of error message.
#@2025_05_19 lib v04.65 Add function 'sadm_nfs_mount' & 'sadm_nfs_unmount', solve PID_TIMEOUT problem.
#@2025_05_26 lib v04.66 Portability minor code change to 'sadm_get_epoch_time()'.
#@2025_05_31 lib v04.67 When a lock is created for sa system, an info line is shown on monitor web page.
#@2025_06_10 lib v04.68 Show the process preventing to run a second copy of a script.
#@2025_06_20 lib v04.69 Change to work on MacOS : sadm_get_fqdn(), sadm_trim(), sadm_server_serial().
#@2025_07_01 lib v04.70 sadm_stop(), line with result code 2 were not deleted in the .rch file.
#@2025_07_09 lib v04.71 Remove the update of rpt file when locking a system (already done).
#@2025_07_20 lib v04.72 Change log directory permission 775 instead of 755
#@2025_08_09 lib v04.73 When on sadmin server, update the way we update the global log/rch directory.
#@2025_08_25 lib v04.74 Change location of 'vm_list.txt' & 'vm_hosts.txt' to '$SADMIN/dat/dr' dir. 
#@2025_09_04 lib v04.75 SHow Process ID of the script already running of the script.
#@2025_10_13 lib v04.76 Enhance sadm_stop() to copy .rch/.log to Global Dir. when run on SADMIN master
#@2025_10_29 lib v04.77 When the PID file epoch time exceed the $SADM_TIMEOUT value.
#@2025_11_30 lib v04.78 Fix some PID file expiration problems.
#@2025_11_30 lib v04.79 Add 'sadm_convert_sec2hms()' convert seconds into hours:minutes:seconds.
#@2026_01_19 lib v04.80 Add global variable "SADM_REAR_DEL_FAILED_BACKUP" with value from sadmin.cfg.
#@2026_02_07 lib v04.81 Change owner & permission on $SADMIN directories.
#@2026_02_22 lib v04.82 Add code name for MacOS, sadm_get_osversion() return minor number for debian.
#@2026_03_03 lib v04.83 New constants: 'SADM_VM_EXPORT_SCRIPT', 'SADM_REAR_BACKUP_SCRIPT'
#@2026_03_03 lib v04.83 New constants: 'SADM_OSUPDATE_SCRIPT'
#@2026_03_30 lib v04.84 Add O/S update options: SADM_OSUPDATE_REBOOT_NEEDED SADM_OSUPDATE_REBOOT_TIME 
#@2026_03_30 lib v04.84 Add O/S update options: SADM_OSUPDATE_LOCK
#@2026_03_31 lib v04.85 Return value on Ubuntu was not ok on raspberry pi.
#@2026_04_18 lib v04.86 If value of  global variable 'SADM_LOG_TYPE' is invalid, set to default 'B'.
#@2026_04_19 lib v04.87 Function 'sadm_write_log' rewrote and now support '\n' in message.
#@2026_04_26 lib v04.88 Add Function 'sadm_ping hostname' Return 0=OK 1=Error.
#@2026_04_28 lib v04.89 NFS Mount use sudo to avoid problem with NFS mount is run by non root user.
#@2026_06_01 lib v04.90.01 Added "chmod 0775 $SADMIN".
#@2026_06_03 lib v04.90.02 Intro. of "SADM_QUIET" var. to ctrl the display of error msg in functions.
#@2026_06_08 lib v04.90.03 Don't remove the mount point Dir. after the unmount in 'sadm_nfs_unmount()'.
#@2026_06_26 lib v04.90.04 Add Variable SADM_ERRMSG & SADM_ERRNO
#@2026_07_03 lib v04.91.00 Fix minor bugs and add in sadmin.cfg, var. to use 'ntfy' as notification.
#@2026_07_04 lib v04.91.01 Fix PID file name.
#@2026_07_04 lib v04.91.02 Variable name 'SADM_MAX_RCLINE' was wrong, now 'SADM_MAX_RCHLINE'.
#@2026_07_08 lib v04.92.01 sadm_sendmail() Email body must be a text file now, no longer a string.
#@2026_07_09 lib v04.92.02 Fix Typo with RCHLINE vs RCLINE
#@2026_07_09 lib v04.92.03 Fix issue new SADMIN section 1.60 (If using old version use default) 
#@2026_07_11 lib v04.92.04 Add Code for "SADM_GROUP_ONLY", Modify Error Msg. when sendmail failed.
#@2026_07_14 lib v04.92.05 Fix problem with the addition of 'SADM_GROUP_ONLY' and minor fixes
#@2026_07_22 lib V04.92.06 Add Array of $SADM_SUPPORTED_OS, $SADM_LWEEKDAY, $SADM_LMTH_NAME
#@2026_07_22 lib V04.92.07 Replace dash '-' with equal sign '=' 
#@2026_07_23 lib V04.92.08 Change to sadm_write_log() to deal with special characters
#@2026_07_27 lib V04.92.09 Fix error "SADM_ROOT_ONLY" and "SADM_SERVER_ONLY" command not found.
#@2026_08_23 lib V04.92.10 Add variable 'SADM_HOST_DEV' not to delete $SADMIN/www on that system.
#@2026_09_04 lib V04.92.11 Add variable 'SADM_CFG_VERSION' to track the configuration file version.
#@2026_09_06 lib V04.92.12 Send email function revision to fix bug.
#@2026_09_13 lib V04.92.13 New array 'SADM_SUPPORTED_OS','SADM_REDHAT_FAMILY','SADM_DEBIAN_FAMILY'
#@2026_09_14 lib V04.92.14 Fix some epoch time math and code revision of sending email.
#@2026_09_27 lib V04.92.15 Fix problem when sending multiple attachments by email (sadm_sendmail)
#@2026_10_01 lib V04.92.16 Remove variable 'SADM_ALERT_REPEAT' to sadmin.cfg, by SADM_ALERT_TTL.
#@2026_10_01 lib V04.92.17 Add variable 'SADM_ALERT_TTL' to sadmin.cfg, Sec. (86400) alert stay valid.
#@2026_10_08 lib V04.92.18 Minor adjustment
#@2026_10_10 lib V04.92.20 Fix problem with 'sadm_sendmail()' when sending multiple attachments.
#@2026_10_21 lib V04.92.21 Prevent startup email when "$SADM_SYS_START_NOEMAIL" file is present.
#@2026_10_21 lib V04.92.22 Prevent shutdown email when "$SADM_SYS_SHUTDOWN_NOEMAIL" file is present.
#@2026_11_06 lib V04.92.23 The 'mysql' command will be depreciated soon, changed to 'mariadb'.
#@2026_11_10 lib V04.92.24 Change log info in the footer & change default of Maxlog line to zero .
#@2026_11_10 lib V04.92.25 Remove ANSI Color Code from Log File
#@2026_11_11 lib v04.92.26 New var. SADM_BACKUP_FILE_CHANGE_ERROR (Y/N) Error file change during backup
#@2026_11_11 lib v04.92.26 New var. SADM_BACKUP_TOP10_MIN_SIZE, Min. size in MB for 10 biggest files.
#@2026_11_20 lib v04.93.00 Include loading of new format of Alert Group file (alert_group.json),
#@2026_11_20 lib v04.93.01 Fix result of 'sadm_server_disks()' function.
#@2026_11_25 lib v04.93.02 Add 'sadm_exec_script()' & alert group file is now a '.json' file format.
#@2026_11_25 lib v04.93.03 Add ntfy messaging service (see alert_group.json), command 'jq' needed.
#@2026_11_25 lib v04.93.04 Add fct sadm_send2ntfy(), sadm_ntfy2group(), sadm_sms2group, 
#                          sadm_email2group, sadm_send2slack
#@2026_12_02 lib v04.93.05 New function 'sadm_get_os_family()' return 'REDHAT','DEBIAN','UNIX','OTHER'.
#@2026_12_02 lib v04.93.06 New function 'sadm_supported_os()' return 0=Supported else Not Supported.
#@2026_12_02 lib v04.93.07 New function 'sadm_validate_alert_group()' return 0=Exist 1-Invalid group.
#@2026_12_02 lib v04.93.08 New function 'sadm_get_alert_group_type()' 1=Error,0=OK set 'ALERT_GROUP_TYPE'.
#@2026_12_02 lib v04.93.09 New function 'sadm_get_alert_group_type()' return 0=OK, 'M','S','T','N' 
#@2026_12_02 lib v04.93.10 New function '0=OK,set 'SADM_ALERT_GROUP_MEMBERS' list of members of group.
#@2026_12_02 lib v04.93.11 New function 'sadm_get_alert_group_data()' valid Group,set GroupType,member.
#@2026_12_02 lib v04.93.12 New functions sadm_email2group(),sadm_ntfy2group(),sadm_send2slack(),sadm_sms2group()''
#===================================================================================================
trap 'exit 0' 2  
#set -x


# V A R I A B L E S      D E F I N I T I O N S
# --------------------------------------------------------------------------------------------------
export SADM_LIB_VER="04.93.12"                                          # This Library Version
export SADM_DASH=$(printf %80s |tr ' ' '=')                             # 80 equals sign line
export SADM_FIFTY_DASH=$(printf %50s |tr ' ' '=')                       # 50 equals sign line
export SADM_80_DASH=$(printf %80s |tr ' ' '=')                          # 80 equals sign line
export SADM_TEN_DASH=$(printf %10s |tr ' ' '=')                         # 10 dashes line
export SADM_STIME=""                                                    # Will be, Script Start Time
export DELETE_PID="Y"                                                   # Default Delete PID On Exit
export LIB_DEBUG=0                                                      # This Library Debug Level
export SADM_LIBTMP_FILE1=$(mktemp -q "$SADMIN/tmp/sadm_libtmp1_XXX")    # tmpfile1, only for libr.

# SADMIN DIRECTORIES STRUCTURES DEFINITIONS
export SADM_BASE_DIR=${SADMIN:="/opt/sadmin"}                           # Script Root Base Dir.
export SADM_BIN_DIR="$SADM_BASE_DIR/bin"                                # Script Root binary Dir.
export SADM_TMP_DIR="$SADM_BASE_DIR/tmp"                                # Script Temp  directory
export SADM_LIB_DIR="$SADM_BASE_DIR/lib"                                # Script Lib directory
export SADM_LOG_DIR="$SADM_BASE_DIR/log"                                # Script log directory
export SADM_CFG_DIR="$SADM_BASE_DIR/cfg"                                # Configuration Directory
export SADM_SYS_DIR="$SADM_BASE_DIR/sys"                                # System related scripts
export SADM_DAT_DIR="$SADM_BASE_DIR/dat"                                # Data directory
export SADM_DOC_DIR="$SADM_BASE_DIR/doc"                                # Documentation directory
export SADM_PKG_DIR="$SADM_BASE_DIR/pkg"                                # Package rpm,deb  directory
export SADM_SETUP_DIR="$SADM_BASE_DIR/setup"                            # Package rpm,deb  directory
export SADM_NMON_DIR="$SADM_DAT_DIR/nmon"                               # Where nmon file reside
export SADM_DR_DIR="$SADM_DAT_DIR/dr"                                   # Disaster Recovery  files
export SADM_RCH_DIR="$SADM_DAT_DIR/rch"                                 # Result Code History Dir
export SADM_NET_DIR="$SADM_DAT_DIR/net"                                 # Network SubNet Info Dir
export SADM_RPT_DIR="$SADM_DAT_DIR/rpt"                                 # SADM Sysmon Report Dir
export SADM_DBB_DIR="$SADM_DAT_DIR/dbb"                                 # Database Backup Directory
export SADM_WWW_DIR="$SADM_BASE_DIR/www"                                # Web Dir

# SADMIN USER DIRECTORIES
export SADM_USR_DIR="$SADM_BASE_DIR/usr"                                # Script User directory
export SADM_UBIN_DIR="$SADM_USR_DIR/bin"                                # Script User Bin Dir.
export SADM_UCFG_DIR="$SADM_USR_DIR/cfg"                                # Script User Cfg Dir.
export SADM_ULIB_DIR="$SADM_USR_DIR/lib"                                # Script User Lib Dir.
export SADM_UDOC_DIR="$SADM_USR_DIR/doc"                                # Script User Doc. Dir.
export SADM_UMON_DIR="$SADM_USR_DIR/mon"                                # Script User SysMon Scripts

# SADMIN SERVER WEB SITE DIRECTORIES DEFINITION
export SADM_WWW_DOC_DIR="$SADM_WWW_DIR/doc"                             # www Doc Dir
export SADM_WWW_DAT_DIR="$SADM_WWW_DIR/dat"                             # www Dat Dir
export SADM_WWW_ARC_DIR="$SADM_WWW_DAT_DIR/archive"                     # www archive Dir
export SADM_WWW_RRD_DIR="$SADM_WWW_DIR/rrd"                             # www RRD Dir
export SADM_WWW_CFG_DIR="$SADM_WWW_DIR/cfg"                             # www CFG Dir
export SADM_WWW_VIEW_DIR="$SADM_WWW_DIR/view"                           # www view Dir
export SADM_WWW_RRD_DIR="$SADM_WWW_DIR/rrd"                             # www rrd database Dir
export SADM_WWW_CSS_DIR="$SADM_WWW_DIR/css"                             # www CSS Dir
export SADM_WWW_CRUD_DIR="$SADM_WWW_DIR/crud"                           # www CRUD Dir
export SADM_WWW_LIB_DIR="$SADM_WWW_DIR/lib"                             # www Lib Dir
export SADM_WWW_IMG_DIR="$SADM_WWW_DIR/images"                          # www Img Dir
export SADM_WWW_NET_DIR="$SADM_WWW_DAT_DIR/${SADM_HOSTNAME}/net"        # web net dir
export SADM_WWW_RPT_DIR="$SADM_WWW_DAT_DIR/${SADM_HOSTNAME}/rpt"        # web rpt dir
export SADM_WWW_TMP_DIR="$SADM_WWW_DIR/tmp"                             # web tmp dir
export SADM_WWW_PERF_DIR="$SADM_WWW_TMP_DIR/perf"                       # web perf dir

# SADM CONFIG FILES, LOGS AND TEMP FILES USER CAN USE
export SADM_ETCENV="/etc/environment"                                   # SADMIN define in this file
export SADM_PID_FILE="${SADM_TMP_DIR}/${SADM_INST}.$$"                  # PID file name
export SADM_CFG_FILE="$SADM_CFG_DIR/sadmin.cfg"                         # Cfg file name
#export SADM_ALERT_FILE="$SADM_CFG_DIR/alert_group.cfg"                  # AlertGrp File old format
export SADM_ALERT_FILE="$SADM_CFG_DIR/alert_group.json"                 # Alert Group file .json
export SADM_ALERT_INIT="$SADM_CFG_DIR/.alert_group.json"                # Initial Alert (Template)
export SADM_SLACK_FILE="$SADM_CFG_DIR/alert_slack.cfg"                  # Old Slack Alert File
export SADM_SLACK_INIT="$SADM_CFG_DIR/.alert_slack.cfg"                 # Old Slack Alert Init File
export SADM_ALERT_HIST="$SADM_CFG_DIR/alert_history.txt"                # Alert History
export SADM_ALERT_HINI="$SADM_CFG_DIR/.alert_history.txt"               # History Init
export SADM_ALERT_ARC="$SADM_CFG_DIR/alert_archive.txt"                 # Alert Archive
export SADM_ALERT_ARCINI="$SADM_CFG_DIR/.alert_archive.txt"             # Init Archive
export SADM_REL_FILE="$SADM_CFG_DIR/.release"                           # Release Ver.

export SADM_SYS_STARTUP="$SADM_SYS_DIR/sadm_startup.sh"                 # Startup script
export SADM_SYS_START="$SADM_SYS_DIR/.sadm_startup.sh"                  # Startup script template
export SADM_SYS_START_NOEMAIL="$SADM_SYS_DIR/sadm_startup_noemail.txt"  # If exist, no email on boot
export SADM_EMAIL_STARTUP="Y"                                           # Y/N email @ startup

export SADM_SYS_SHUTDOWN="$SADM_SYS_DIR/sadm_shutdown.sh"               # Shutdown 
export SADM_SYS_SHUT="$SADM_SYS_DIR/.sadm_shutdown.sh"                  # Shutdown Template
export SADM_SYS_SHUTDOWN_NOEMAIL="$SADM_SYS_DIR/sadm_shutdown_noemail.txt" # If exist, no email on shut
export SADM_EMAIL_SHUTDOWN="Y"                                           # Y/N email @ shutdown

export SADM_CRON_FILE="$SADM_CFG_DIR/.sadm_osupdate"                    # Work crontab
export SADM_CRONTAB="/etc/cron.d/sadm_osupdate"                         # Final crontab
export SADM_BACKUP_NEWCRON="$SADM_CFG_DIR/.sadm_backup"                 # Tmp Cron
export SADM_BACKUP_CRONTAB="/etc/cron.d/sadm_backup"                    # Act Cron
export SADM_REAR_NEWCRON="$SADM_CFG_DIR/.sadm_rear_backup"              # Tmp Cron
export SADM_REAR_CRONTAB="/etc/cron.d/sadm_rear_backup"                 # Real Cron
export SADM_VMEXPORT_NEWCRON="$SADM_CFG_DIR/.sadm_vm_export"            # VM Export Tmp Cron
export SADM_VMEXPORT_CRONTAB="/etc/cron.d/sadm_vm"                      # VM Export Real Contab
export SADM_BACKUP_LIST="$SADM_CFG_DIR/backup_list.txt"                 # List of file to Backup
export SADM_BACKUP_LIST_INIT="$SADM_CFG_DIR/.backup_list.txt"           # Default files to Backup
export SADM_BACKUP_EXCLUDE="$SADM_CFG_DIR/backup_exclude.txt"           # files Exclude from Backup
export SADM_BACKUP_EXCLUDE_INIT="$SADM_CFG_DIR/.backup_exclude.txt"     # Default Files to Exclude
export SADM_REAR_EXCLUDE_INIT="$SADM_CFG_DIR/.rear_exclude.txt"         # Default Rear Files Excl.
export SADM_CFG_HIDDEN="$SADM_CFG_DIR/.sadmin.cfg"                      # Default SADMIN Cfg File
export SADM_DOCLINK="$SADM_WWW_DOC_DIR/sadm_commands/sadm_link2doc.cfg" # Script to Doc Link File
export SADM_WEBSITE="https://sadmin.ca"                                 # sadmin website URL
export SADM_VM_EXCLUDE_TEMPLATE="$SADM_CFG_DIR/.sadm_vm_exclude_start.txt" # VM Start exclude file
export SADM_VMLIST_ALL="$SADM_WWW_DAT_DIR/global_vm_list.txt"           # List all VMs on all hosts
export SADM_VMHOST_ALL="$SADM_WWW_DAT_DIR/global_vm_hosts.txt"          # List all VMs on all Hosts
export SADM_VMLIST="$SADM_DR_DIR/vm_list.txt"                           # List of VMs for this host


# Definition of SADMIN log, error log, Result Code  History (.rch) and Monitor report file (*.rpt).
export SADM_LOG="${SADM_LOG_DIR}/${SADM_HOSTNAME}_${SADM_INST}.log"       # Script Output LOG
export SADM_ELOG="${SADM_LOG_DIR}/${SADM_HOSTNAME}_${SADM_INST}_e.log"    # Script Error LOG
export SADM_RCH_FILE="${SADM_RCH_DIR}/${SADM_HOSTNAME}_${SADM_INST}.rch"  # Result Code History File
export SADM_RPT_FILE="${SADM_RPT_DIR}/${SADM_HOSTNAME}_${SADM_INST}.rpt"  # Monitor Report file (rpt)

# COMMAND PATH REQUIRE THAT SADMIN USE
export SADM_DMIDECODE=""                                    # Command dmidecode Path
export SADM_BC=""                                           # Command bc (Do Some Math)
export SADM_LSB_RELEASE=""                                  # Path to lsb_release
export SADM_FDISK=""                                        # fdisk (Read Disk Capacity)
export SADM_WHICH=""                                        # which Path - Required
export SADM_PERL=""                                         # perl Path (for epoch time)
export SADM_MUTT=""                                         # mutt Pgm Path
export SADM_CURL=""                                         # curl Pgm Path
export SADM_LSCPU=""                                        # Path to lscpu Command
export SADM_NMON=""                                         # Path to nmon Command
export SADM_JQ=""                                           # Path to Jason Query jq Command
export SADM_PARTED=""                                       # Path to parted Command
export SADM_ETHTOOL=""                                      # Path to ethtool Command
export SADM_SSH=""                                          # Path to ssh Exec.
export SADM_MYSQL=""                                        # Default mysql 
export SADM_MARIADB=""                                      # Default mariadb
export SADM_SED=""                                          # Path to sed Command
export SADM_RRDTOOL=""                                      # Path to rrdtool
export SADM_INXI=""                                         # Path to inxi


# SADMIN CONFIG FILE VARIABLES (Default Values here will be overridden by SADM CONFIG FILE Content)
export SADM_CFG_VERSION=""                                  # Configuration File Version
export SADM_MAIL_ADDR="your_email@domain.com"               # Default is in $SADMIN/cfg/sadmin.cfg
#
export SADM_ALERT_TYPE=1                                    # 0=No 1=Err 2=Success 3=All
export SADM_ALERT_GROUP_TYPE="M"                            # 'M'=Mail,'S'=Slack,'T'=Texto,'N'=ntfy
export SADM_ALERT_GROUP_MEMBERS=()                          # Members of Alert Group ',' separated
export SADM_ALERT_GROUP="default"                           # Error Group (Prod)  (alert_group.cfg)
export SADM_WARNING_GROUP="default"                         # Warning Group (Dev) (alert_group.cfg)
export SADM_INFO_GROUP="default"                            # Info alert Group    (alert_group.cfg)
export SADM_ALERT_TTL=86400                                 # Alert Valid TimeToLive 86400 Sec=1Day
#
export SADM_TEXTBELT_KEY="textbelt"                         # Textbelt.com API Key
export SADM_TEXTBELT_URL="https://textbelt.com/text"        # Textbelt.com API URL
#
export SADM_NTFY_EMAIL=""                                   # NTFY Email Address
export SADM_NTFY_PWD=""                                     # NTFY Password
export SADM_NTFY_TOKEN=""                                   # NTFY Token
export SADM_NTFY_TOPIC=""                                   # NTFY Topic
export SADM_NTFY_URL="https://ntfy.sh"                      # NTFY URL
export SADM_NTFY_USER=""                                    # NTFY User
#
export SADM_DAYS_HISTORY=14                                 # Days to move alert to Arch
export SADM_MAX_ARC_LINE=1000                               # Max Lines in Alert Archive
export SADM_CIE_NAME="Your Company Name"                    # Company Name
export SADM_HOST_TYPE=""                                    # [S]erver/[C]lient/[D]ev.
export SADM_USER="sadmin"                                   # sadmin user account
export SADM_GROUP="sadmin"                                  # sadmin group account
export SADM_PWD_RANDOM="N"                                  # ReGenerate sadmin pwd Y/N
export SADM_WWW_USER="apache"                               # /sadmin/www owner
export SADM_WWW_GROUP="apache"                              # /sadmin/www group
export SADM_MAX_LOGLINE=0                                   # No Max Nb. Lines in LOG
export SADM_MAX_RCHLINE=35                                  # Max Nb. Lines in RCH file
export SADM_NMON_KEEPDAYS=10                                # Days to keep old *.nmon
export SADM_RCH_KEEPDAYS=35                                 # Days to keep old *.rch
export SADM_LOG_KEEPDAYS=35                                 # Days to keep old *.log
export SADM_DBNAME="sadmin"                                 # MySQL DataBase Name
export SADM_DBHOST="sadmin.maison.ca"                       # MySQL DataBase Host
export SADM_DBPORT=3306                                     # MySQL Listening Port
export SADM_RW_DBUSER=""                                    # MySQL Read/Write User
export SADM_RW_DBPWD=""                                     # MySQL Read/Write Passwd
export SADM_RO_DBUSER=""                                    # MySQL Read Only User
export SADM_RO_DBPWD=""                                     # MySQL Read Only Passwd
export SADM_SERVER=""                                       # Server FQDN Name
export SADM_DOMAIN=""                                       # Default Domain Name
export SADM_NETWORK1=""                                     # Network 1 to Scan
export SADM_NETWORK2=""                                     # Network 2 to Scan
export SADM_NETWORK3=""                                     # Network 3 to Scan
export SADM_NETWORK4=""                                     # Network 4 to Scan
export SADM_NETWORK5=""                                     # Network 5 to Scan
export SADM_MONITOR_UPDATE_INTERVAL=60                      # Monitor page upd interval
export SADM_MONITOR_RECENT_COUNT=10                         # Sysmon Nb. Recent Scripts 
export SADM_MONITOR_RECENT_EXCLUDE="sadm_nmon_watcher"      # Exclude from SysMon Recent
export DBPASSFILE="${SADM_CFG_DIR}/.dbpass"                 # MySQL Passwd File
export GMPW_FILE_TXT="${SADM_CFG_DIR}/.gmpw"                # SMTP Unencrypted PasswdFile
export GMPW_FILE_B64="${SADM_CFG_DIR}/.gmpw64"              # SMTP Encrypted PasswdFile
export SADM_RELEASE=$(cat $SADM_REL_FILE)                   # SADM Release Ver. Number
export SADM_SSH_PORT="22"                                   # Default SSH Port
export SADM_MONITOR_RECENT_COUNT=10                         # SysMon Nb Recent Script 
export SADM_MONITOR_RECENT_EXCLUDE="sadm_nmon_watcher"      # SysMon Page Recent Exclude List
export SADM_SMTP_SERVER="smtp.gmail.com"                    # smtp mail relay host name
export SADM_SMTP_PORT=587                                   # smtp port(25,465,587,2525)
export SADM_SMTP_SENDER="sadmin.gmail.com"                  # Email address of sender 
export SADM_GMPW=""                                         # GMail Password 

# O?S Update Variables (Default Values here will be overridden by SADM CONFIG FILE Content)
export SADM_OSUPDATE_INTERVAL=15                            # Threshold between o/s update in days 
export SADM_OSUPDATE_SCRIPT="sadm_osupdate.sh"              # Name of O/S update script
export SADM_OSUPDATE_AUTOREMOVE="N"                         # Remove unused package after update
export SADM_OSUPDATE_FLATPAK="N"                            # Also Update the Flatpak package,if any
export SADM_OSUPDATE_SNAP="N"                               # Also Update the Snap package (if any)
export SADM_OSUPDATE_REBOOT_NEEDED=N                        # If reboot is needed after O/S update
export SADM_OSUPDATE_REBOOT_TIME=240                        # Seconds to wait for starting Apps.
export SADM_OSUPDATE_LOCK="Y"                               # Lock system during O/S update Y/N
export SADM_OSUPDATE_BATCH_MODE="N"                         # Run script in batch mode (Y/N) 
export SADM_OSUPDATE_BATCH_START_TIME="00:05"               # Start time for launch batch backup  
export SADM_OSUPDATE_CONCURRENT=1                           # Concurrent backup processes
export SADM_OSUPDATE_BATCH_DAY2RUN="2,7"                    # 0=Any Day,1=Su,2=Mo,3=Tu,4=We,5=Th,6=Fr,7=Sa
export SADM_OSUPDATE_BATCH_MTH2RUN=0                        # 0=Any Month, [1,2,...12] Month to run
export SADM_OSUPDATE_BATCH_DATE2RUN=0                       # 0=AnyDateDate to run [1,2...27,28]

# Backup Variables (Default Values here will be overridden by SADM CONFIG FILE Content)
export SADM_BACKUP_NFS_SERVER=""                            # Backup NFS Server
export SADM_BACKUP_NFS_SERVER_VER=3                         # NFS mount version (3-4)
export SADM_BACKUP_NFS_MOUNT_POINT=""                       # Backup Mnt Point
export SADM_BACKUP_INTERVAL=10                              # Days before yellow alert
export SADM_DAILY_BACKUP_TO_KEEP=3                          # Daily to Keep
export SADM_WEEKLY_BACKUP_TO_KEEP=3                         # Weekly to Keep
export SADM_MONTHLY_BACKUP_TO_KEEP=2                        # Monthly to Keep
export SADM_YEARLY_BACKUP_TO_KEEP=1                         # Yearly to Keep
export SADM_WEEKLY_BACKUP_DAY=5                             # 1=Mon, ... ,7=Sun
export SADM_MONTHLY_BACKUP_DATE=1                           # Monthly Back Date
export SADM_YEARLY_BACKUP_MONTH=12                          # Yearly Backup Mth
export SADM_YEARLY_BACKUP_DATE=31                           # Yearly Backup Day
export SADM_BACKUP_DIF=40                                   # % size diff cur. vs prev.
export SADM_BACKUP_BATCH_MODE="N"                           # Run backup script in batch mode (Y/N) 
export SADM_BACKUP_BATCH_START_TIME="00:05"                 # Start time for launch batch backup  
export SADM_BACKUP_CONCURRENT=1                             # Concurrent backup processes
export SADM_BACKUP_BATCH_DAY2RUN="2,7"                      # 0=AnyDay,1=Su,2=Mo,3=We,4=Tu,6=Fr,7=Sa
export SADM_BACKUP_BATCH_MTH2RUN="0"                        # 0=AnyMonth or [1,2,,,12] Month to run
export SADM_BACKUP_BATCH_DATE2RUN="0"                       # 0=AnyDate, or Date to run [1,2...27,28]
export SADM_BACKUP_FILE_CHANGE_ERROR="Y"                    # Error if file change during backup
export SADM_BACKUP_TOP10_MIN_SIZE=500                       # Min. MB size for Top10 files in backup


# Rear Backup Variables (Default Values here will be overridden by SADM CONFIG FILE Content)
export SADM_REAR_NFS_SERVER=""                              # ReaR NFS Server
export SADM_REAR_NFS_SERVER_VER=3                           # NFS mount version (3-4)
export SADM_REAR_NFS_MOUNT_POINT=""                         # ReaR Mount Point
export SADM_REAR_BACKUP_TO_KEEP=3                           # Rear Nb.Copy
export SADM_REAR_BACKUP_DIF=25                              # % size diff cur. vs prev.
export SADM_REAR_BACKUP_INTERVAL=7                          # Alert when 7 days without 
export SADM_REAR_DEL_FAILED_BACKUP="Y"                      # Del backup that failed integrity check
export SADM_REAR_BATCH_MODE="N"                             # Run script in batch mode (Y/N) 
export SADM_REAR_BATCH_START_TIME="00:05"                   # Start time for launch batch backup  
export SADM_REAR_CONCURRENT=1                               # Concurrent backup processes
export SADM_REAR_BATCH_DAY2RUN="2,7"                        # 0=AnyDay,1=Su,2=Mo,3=We,4=Tu,6=Fr,7=Sa
export SADM_REAR_BATCH_MTH2RUN="0"                          # 0=AnyMonth or [1,2,,,12] Month to run
export SADM_REAR_BATCH_DATE2RUN="0"                         # 0=AnyDate,Date to run [1,2...27,28]

# Virtual Machine Parameters (Default Values here will be overridden by SADM CONFIG FILE Content)
export SADM_VM_EXPORT_NFS_SERVER=""                         # NFS Server for VM Export
export SADM_VM_EXPORT_NFS_SERVER_VER=3                      # NFS server ver.(3-4) to use
export SADM_VM_EXPORT_MOUNT_POINT=""                        # NFS mount port for Export
export SADM_VM_EXPORT_TO_KEEP=""                            # Nb export to keep per VM
export SADM_VM_EXPORT_INTERVAL=""                           # Days without export=alert
export SADM_VM_EXPORT_ALERT="N"                             # Y/N alert if days exceeded
export SADM_VM_USER="UserPartOfVBoxUserGroup"               # User part of vboxusers grp
export SADM_VM_STOP_TIMEOUT=120                             # Seconds given to stop a VM
export SADM_VM_START_INTERVAL=30                            # Sec before start of next VM
export SADM_VM_EXPORT_DIF=25                                # When Size 25% greater 
export SADM_VM_EXPORT_SCRIPT="sadm_vm_export.sh"            # Default path to export script
export SADM_VM_EXPORT_BATCH_MODE="N"                        # Run backup script in batch mode (Y/N) 
export SADM_VM_EXPORT_BATCH_START_TIME="00:05"              # Start time for launch batch backup  
export SADM_VM_EXPORT_CONCURRENT=1                          # Concurrent backup processes
export SADM_VM_EXPORT_BATCH_DAY2RUN="2,7"                   # 0=AnyDay,1=Su,2=Mo,3=We,4=Tu,6=Fr,7=Sa
export SADM_VM_EXPORT_BATCH_MTH2RUN="0"                     # 0=AnyMonth or [1,2,,,12] Month to run
export SADM_VM_EXPORT_BATCH_DATE2RUN="0"                    # 0=AnyDate, Date to run [1,2...27,28]


# Array of O/S Supported & Package Family - ${SADM_SUPPORTED_OS[2]} = "FEDORA" 
export SADM_REDHAT_FAMILY=("REDHAT" "CENTOS" "FEDORA" "ALMA" "ROCKY")
export SADM_DEBIAN_FAMILY=("DEBIAN" "RASPBIAN" "UBUNTU" "MINT")
export SADM_UNIX_FAMILY=("MACOS" "AIX" "HPUX" "SOLARIS")
export SADM_SUPPORTED_OS=("$SADM_REDHAT_FAMILY" "$SADM_DEBIAN_FAMILY" "$SADM_UNIX_FAMILY")
export SADM_OS_FAMILY=""                                    # Uppercase DEBIAN,REDHAT,UNIX


# This host name is use for my development and is treated as a SADMIN server
# This is to allow me to test the SADMIN web site on my development system.
# The $SADMIN/www directories will not be deleted (Even if $SADM_HOST_TYPE="C") on this hostname. 
export SADM_DEV_HOST="bilbo"                                # Development system host name
 

# OS Release File
export OS_RELFILE="/etc/os-release"                         # O/S Release File


# [L]ong   WEEKDAY is from 1="Monday" to "7=Sunday" - 
# [S]short WEEKDAY is from 1="Mon" to 7="Sun"
export SADM_LWEEKDAY=("index0" "Monday" "Tuesday" "Wednesday" "Thursday" "Friday" "Saturday" "Sunday")
export SADM_SWEEKDAY=("index0" "Mon" "Tue" "Wed" "Thu" "Fri" "Sat" "Sun")

# [L]ong   MTH_NAME is from 1="January" to "12=December" - 
# [S]short MTH_NAME is from 1="Jan" to 12="Dec"
export SADM_LMTH_NAME=("index0" "January" "February" "March" "April" "May" "June" "July" "August" 
                        "September" "October" "November" "December")
export SADM_SMTH_NAME=("in0" "Jan" "Feb" "Mar" "Apr" "May" "Jun" "Jul" "Aug" "Sep" "Oct" "Nov" "Dec")


# Local to Library Variable - Can't be use elsewhere outside this script
export LOCAL_TMP="$SADM_TMP_DIR/sadmlib_tmp.$$"              # Local Temp File

# Constant Variable use in sadm_write_log() and sadm_write_err() definition.
# If message begin with these constant, it's showed with in color by sadm_write_...
SADM_ERROR="[ ERROR ]"                                       # [ ERROR ] in Red Trigger 
SADM_FAILED="[ FAILED ]"                                     # [ FAILED ] in Red Trigger 
SADM_WARNING="[ WARNING ]"                                   # [ WARNING ] in Yellow
SADM_OK="[ OK ]"                                             # [ OK ] in Green Trigger
SADM_SUCCESS="[ SUCCESS ]"                                   # [ SUCCESS ] in Green
SADM_INFO="[ INFO ]"                                         # [ INFO] in Blue Trigger

# When mess. contain one of these constant, they are substituted by their equivalent in color below.
SADM_SERROR="${BOLD}${MAGENTA}[ ${RED}ERROR${MAGENTA} ]${NORMAL}"          # [ ERROR ] Red
SADM_SFAILED="${BOLD}${MAGENTA}[ ${RED}FAILED${MAGENTA} ]${NORMAL}"        # [ FAILED ] Red
SADM_SWARNING="${BOLD}${MAGENTA}[ ${YELLOW}WARNING${MAGENTA} ]${NORMAL}"   # [ WARNING ] Yellow
SADM_SOK="${BOLD}${MAGENTA}[ ${GREEN}OK${MAGENTA} ]${NORMAL}"              # [ OK ] Green
SADM_SSUCCESS="${BOLD}${MAGENTA}[ ${GREEN}SUCCESS${MAGENTA} ]${NORMAL}"    # [ SUCCESS ] Green
SADM_SINFO="${BOLD}${MAGENTA}[ ${BLUE}INFO${MAGENTA} ]${NORMAL}"           # [ INFO ] Blue


# Misc. Screen Attribute
if [ -z "$TERM" ] || [ "$TERM" = "dumb" ] || [ "$TERM" = "unknown" ]
    then export CLREOL=""                                   # Clear to End of Line
         export CLREOS=""                                   # Clear to End of Screen
         export BOLD=""                                     # Set Bold Attribute
         export BELL=""                                     # Ring the Bell
         export REVERSE=""                                  # Reverse Video On
         export UNDERLINE=""                                # Set UnderLine On
         export HOME_CURSOR=""                              # Home Cursor
         export UP=""                                       # Cursor up
         export DOWN=""                                     # Cursor down
         export RIGHT=""                                    # Cursor right
         export LEFT=""                                     # Cursor left
         export CLRSCR=""                                   # Clear Screen
         export BLINK=""                                    # Blinking on
         export NORMAL=""                                   # Reset Screen Attribute
         export BLACK=""                                    # Foreground Color Black
         export MAGENTA=""                                  # Foreground Color Magenta
         export RED=""                                      # Foreground Color Red
         export GREEN=""                                    # Foreground Color Green
         export YELLOW=""                                   # Foreground Color Yellow
         export BLUE=""                                     # Foreground Color Blue
         export CYAN=""                                     # Foreground Color Cyan
         export WHITE=""                                    # Foreground Color White
         export BBLACK=""                                   # Background Color Black
         export BRED=""                                     # Background Color Red
         export BGREEN=""                                   # Background Color Green
         export BYELLOW=""                                  # Background Color Yellow
         export BBLUE=""                                    # Background Color Blue
         export BMAGENTA=""                                 # Background Color Magenta
         export BCYAN=""                                    # Background Color Cyan
         export BWHITE=""                                   # Background Color White
    else export CLREOL=$(tput el)          2>/dev/null      # Clear to End of Line
         export CLREOS=$(tput ed)          2>/dev/null      # Clear to End of Screen
         export BOLD=$(tput bold)          2>/dev/null      # Set Bold Attribute On
         export BELL=$(tput bel)           2>/dev/null      # Ring the Bell
         export REVERSE=$(tput rev)        2>/dev/null      # Reverse Video 
         export UNDERLINE=$(tput sgr 0 1)  2>/dev/null      # UnderLine
         export HOME_CURSOR=$(tput home)   2>/dev/null      # Home Cursor
         export UP=$(tput cuu1)            2>/dev/null      # Cursor up
         export DOWN=$(tput cud1)          2>/dev/null      # Cursor down
         export RIGHT=$(tput cub1)         2>/dev/null      # Cursor right
         export LEFT=$(tput cuf1)          2>/dev/null      # Cursor left
         export CLRSCR=$(tput clear)       2>/dev/null      # Clear Screen
         export BLINK=$(tput blink)        2>/dev/null      # Blinking on
         export NORMAL=$(tput sgr0)        2>/dev/null      # Reset Screen
         export RESET=$(tput sgr0)         2>/dev/null      # Reset Screen
         export BLACK=$(tput setaf 0)      2>/dev/null      # Foreground Color Black
         export RED=$(tput setaf 1)        2>/dev/null      # Foreground Color Red
         export GREEN=$(tput setaf 2)      2>/dev/null      # Foreground Color Green
         export YELLOW=$(tput setaf 3)     2>/dev/null      # Foreground Color Yellow
         export BLUE=$(tput setaf 4)       2>/dev/null      # Foreground Color Blue
         export MAGENTA=$(tput setaf 5)    2>/dev/null      # Foreground Color Magenta
         export CYAN=$(tput setaf 6)       2>/dev/null      # Foreground Color Cyan
         export WHITE=$(tput setaf 7)      2>/dev/null      # Foreground Color White
         export BBLACK=$(tput setab 0)     2>/dev/null      # Background Color Black
         export BRED=$(tput setab 1)       2>/dev/null      # Background Color Red
         export BGREEN=$(tput setab 2)     2>/dev/null      # Background Color Green
         export BYELLOW=$(tput setab 3)    2>/dev/null      # Background Color Yellow
         export BBLUE=$(tput setab 4)      2>/dev/null      # Background Color Blue
         export BMAGENTA=$(tput setab 5)   2>/dev/null      # Background Color Magenta
         export BCYAN=$(tput setab 6)      2>/dev/null      # Background Color Cyan
         export BWHITE=$(tput setab 7)     2>/dev/null      # Background Color White
fi 







# ---------------------------------------------------------------------------------------------------
#""" 
# SADM_SUPPORTED_OS()
#
#   Determine if current O/S name is supported by this Library.
#       - Supported system got to be define in 'sadm_supported_os' array to be valid.
#
#   Argument (str) : 
#       None :  Operating System Name to determine if supported by library.
#                - Function '$(sadm_get_osname)' will return current O/S name.
#
#   Return Code (Int) : 
#       0 = O/S is supported by current Library
#       1 = O/S is not supported by current Library
#   
#   Example  : 
#       if [[ "$(SADM_SUPPORTED_OS)" ]] 
#           then echo "$(sadm_get_osname) is Supported" 
#           else echo "$(sadm_get_osname) is Not Supported" 
#       fi
#
#"""
sadm_supported_os() 
{
    os=$(sadm_get_osname)                                               # Get O/S Name in Uppercase
    RC=1                                                                # O/S unknown yet

    for wos in "${SADM_SUPPORTED_OS@]}"                                # Loop in O/S supported array
      do 
      if [[ "$wos" == "$os" ]] ; then return 0 ; fi                     # If O/S In Supported array
      done
    if [[ "$RC" -ne 0 ]] 
        then sadm_write_err "[ ERROR ] O/S '$os' is currently not supported by current Library."
    fi 
    return $RC
}




# ---------------------------------------------------------------------------------------------------
#""" 
# sadm_get_os_family()
#
#   Return what the current system of witch family (1=Debian, 2=Redhat)
#       - Supported system got to be define in 'SADM_SUPPORTED_OS' array to be valid.
#
#   Argument (str) : None
#
#   Returns (str)
#       'DEBIAN' : If curtrent O/S is part of the Debian Family.
#       'REDHAT' : If curtrent O/S is part of the RedHat Family.
#       'MACOS'  : If curtrent O/S is part of the Unix Family.
#       'OTHER'  : If part of unknown O/S family.
#   
#   Example  : 
#       sadm_write_log "The O/S family of current system is $(sadm_get_os_family)"
#
#"""
sadm_get_os_family() 
{
    os=$(sadm_get_osname)                                               # Get O/S Name in Uppercase
    RC=1                                                                # Family unknown yet

    for wos in "${SADM_DEBIAN_FAMILY[@]}"                               # Chech in Debian Array
      do 
      if [[ "$wos" == "$os" ]] ;then RC=0 ; echo "DEBIAN" ;return 0 ;fi # Found OS in Debian Family
      done

    for wos in "${SADM_REDHAT_FAMILY[@]}"                               # Chech in RedHat Array
      do 
      if [[ "$wos" == "$os" ]] ;then RC=0 ; echo "REDHAT" ;return 0 ;fi # Found OS in RedHat Family
      done

    for wos in "${SADM_UNIX_FAMILY[@]}"                                 # Check in Unix Array
      do 
      if [[ "$wos" == "$os" ]] ;then RC=0 ; echo "UNIX"   ;return 0 ;fi # Found OS in Unix Family
      done

    echo "OTHER"                                                        # Echo Others Family
    return $RC
}



# ---------------------------------------------------------------------------------------------------
# Function return the string received to uppercase
sadm_toupper() {
    echo "$1" | tr  "[:lower:]" "[:upper:]"
}



# Function return the string received to uppercase
sadm_tolower() {
    echo "$1" | tr "[:upper:]" "[:lower:]" 
}



# Function return the string received to with the first character in uppercase
sadm_capitalize() {
    C=$(echo "$1" | tr "[:upper:]" "[:lower:]")
    premier=$(echo ${C:0:1} | tr  "[:lower:]" "[:upper:]")
    echo "${premier}${C:1}"
    #echo "${C^}"
}



# Check if variable is an integer - Return 1, if not an integer - Return 0 if it is an integer
sadm_isnumeric() {
    wnum=$1
    if [ "$wnum" -eq "$wnum" ] 2>/dev/null ; then return 0 ; else return 1 ; fi
}




#""" sadm_ord()
#    Use get the ascii code a character.
#
# Argument : One character, can be uppercase or lowercase.
#
# Returns  : The Ascii number (0-255) the correspond to the character receive.
#
# Example  : $(sadm_ord M) will return the number 77 that correspond to uppercase 'M'.
#            See ASCII table at https://www.ascii-code.com/
#
#"""
# --------------------------------------------------------------------------------------------------
sadm_ord() {
  # POSIX
  LC_ALL= LC_CTYPE=C printf %d "'$1"
}



#"""
# sadm_chr()
#    Use get the character corresponding to the number (0-255) receive.
#
# Argument : Number between 0 and 255 (ASCII) 
#
# Returns  : The character that correspond to the number receive.
#
# Example  : $(sadm_chr 77) will return the letter 'M'.
#            See ASCII table at https://www.ascii-code.com/
#
#"""
sadm_chr() {
  local val
  [ "$1" -lt 256 ] || return 1
  printf -v val %o "$1"; printf "\\$val"
  # That one requires bash 3.1 or above.
}


# Display Question ($1) and wait for response from user, Y/y (return 1) or N/n (return 0)
sadm_ask() {
    wmess="$1 [y,n] ? "                                                 # Add Y/N to Mess. Rcv
    while :                                                             # While until good answer
        do
        printf "%s" "$wmess"                                            # Print "Question [Y/N/C] ?"
        read answer                                                     # Read User answer
        case "$answer" in                                               # Test Answer
           y | Y | yes | Yes | YES) 
                 wreturn=1                                              # Yes = Return Value of 1
                 break                                                  # Break of the loop
                 ;;
           n | N | no | No | NO)    
                 wreturn=0                                              # No = Return Value of 0
                 break                                                  # Break of the loop
                 ;;
             * ) echo "Invalid input '$answer', please enter y or n." 
                 ;;                                                     # Other stay in the loop
        esac
    done
    return $wreturn                                                     # Return Answer to caller 
}



# For compatibility with previous version
# Write String received to Log (L), Screen (S) or Both (B) depending on $SADM_LOG_TYPE variable.
# Use sadm_write (No LF at EOL) instead of sadm_write_log (With LF at EOL).
sadm_write() {
    SADM_SMSG="$@"                                                      # Screen Msg = Msg Received
    sadm_write_log "$SADM_SMSG" "NOLF"  
    return 0
}


# Write String received to Log (L), Screen (S) or Both (B) depending on $SADM_LOG_TYPE variable.
# A newLine is added at the end of each file written.
sadm_writelog() {
    SADM_SMSG="$@"                                                      # Screen Msg = Msg Received
    sadm_write_log "$SADM_SMSG"    
    return $?
}


#---------------------------------------------------------------------------------------------------
# sadm_write_log(String, [Option])
#
# Description: 
#   Write a message to the log file ($SADM_LOG) and/or to the screen.
#   Write String received to Log (L), Screen (S) or Both (B) depending on $SADM_LOG_TYPE variable.
#
# Arguments: 
#   $1  = Message to write to log and/or screen. 
#   $2  = Optional, if 'NOLF' NO LineFeed will be issued after the message is recorded.
#
# Example of optional second parameter: 
#   - "NOLF"   Issue no line feed at the end of the line.
#       'sadm_write_log "No Line Feed Test" "NOLF"'
#
sadm_write_log()
{
    init_msg="$1"                                                       # Initial message received
    LINEFEED='Y'                                                        # Add Linefeed (Default)
    dated_msg="$(date "+%C%y.%m.%d %H:%M:%S") $init_msg"                # Insert Date & Time in msg

    # If a second parameter 'NOLF' is specified means no LineFeed at the end of the line.
    if [ "$#" -eq 2 ]                                                   # Extra parameter received ?
        then OPTION=$(sadm_toupper "$2")                                # Convert it to UpperCase
             if [ "$OPTION" = "NOLF" ] ;then LINEFEED='N' ;fi           # No LineFeed at EOL now
        else OPTION=""                                                  # Use default, With LineFeed 
    fi  

    # Put Color for those special messages.
    SC_MSG="$init_msg"                                                  # Screen msg is init msg 
    SC_MSG="${SC_MSG/"$SADM_OK"/$SADM_SOK}"          
    SC_MSG="${SC_MSG/"$SADM_INFO"/$SADM_SINFO}"      
    SC_MSG="${SC_MSG/"$SADM_ERROR"/$SADM_SERROR}"    
    SC_MSG="${SC_MSG/"$SADM_FAILED"/$SADM_SFAILED}"  
    SC_MSG="${SC_MSG/"$SADM_WARNING"/$SADM_SWARNING}"
    SC_MSG="${SC_MSG/"$SADM_SUCCESS"/$SADM_SSUCCESS}"

    case "$SADM_LOG_TYPE" in                                            # [S]creen [L]og or [B]oth 
        S)      if [ "$LINEFEED" = "N" ] 
                    then echo -en "$SC_MSG" 
                    else echo -e  "$SC_MSG" 
                fi
                ;;
        L)      echo -e "${dated_msg}\n" >> $SADM_LOG                   # Write dated Msg to LogFile
                ;;
        B)      if [ "$LINEFEED" = "N" ]
                    then echo -en "$SC_MSG" 
                    else echo -e  "$SC_MSG" 
                fi
                echo -e "${dated_msg}" >> $SADM_LOG                     # Write Msg to Log File
                ;;
        *)      ERRMSG="Invalid log type '$SADM_LOG_TYPE' on line ${LINENO}." 
                echo -e "$ERRMSG" 
                echo -e "$ERRMSG" >> $SADM_LOG
                ERRMSG="Valid values are 'S' for Screen, 'L' for Log and 'B' for Both."
                echo -e "$ERRMSG" 
                echo -e "$ERRMSG" >> $SADM_LOG
                return 1                                                # Return Error to Caller       
                ;;
    esac
}



# Write String received to log ($SADM_LOG) & Error log ($SADM_ELOG)
# String received is written to Log(L), Screen(S) or Both(B) depending on $SADM_LOG_TYPE variable.
sadm_write_err() {
    SADM_SMSG="$1"                                                      # Screen Mess no Date/Time
    sadm_write_log "$SADM_SMSG"                                         # Go write normal Scr/log
    SADM_ERRMSG="$(date "+%C%y.%m.%d %H:%M:%S") $SADM_SMSG"                  # Prefix Msg by Date & Time
    case "$SADM_LOG_TYPE" in                                            # Depending of LOG_TYPE
                l|L|b|B) echo "$SADM_ERRMSG" >> $SADM_ELOG                   # Write Msg to Error Log 
                         ;;
    esac
}



# --------------------------------------------------------------------------------------------------
# Write Debug information in the script log ($SADM_LOG) file (Use it in test mode)
# 
sadm_write_dbg() {
    if [ "$SADM_DEBUG" = "0" ] ; then return 0 ; fi                     # If Debug not activated, exit
    message="$1"                                                        # Screen Mess 
    date_msg="$(date "+%C%y.%m.%d %H:%M:%S")"
    sadm_write_err "$date_msg DL:$SADM_DEBUG FN: ${FUNCNAME[0]} LN:${LINENO} $message"
}



#---------------------------------------------------------------------------------------------------
#"""" 
# sadm_get_username()
#
# Description: 
#   Function to get current username.
#
# Arguments: 
#   None
#
# Return : 
#   - Current Username.
#   - Blank if username could not be obtained.
#
# Example of optional second parameter:  wusername = sadm_get_username() 
#
#"""
sadm_get_username() {
    whoami > /dev/null 2>&1
    if [ $? -eq 0 ] 
        then username=$(whoami)
        else username=""
    fi
    echo "$username"
}




# --------------------------------------------------------------------------------------------------
# Mount NFS Directory.
#
# Example: sadm_nfs_mount "batnas.maison.ca" "/volume1/software" "$MountPoint" 
#    NFS_SERVER="$1"                              # NFS Server name or IP
#    NFS_DIR="$2"                                 # NFS Directory to mount
#    NFS_MOUNT_POINT="$3"                         # Local dir. to create & use to mount nfs
#    NFS_MOUNT_OPTIONS=$4                         # Optional NFS Mount option (-o) like 'vers=3'.
# --------------------------------------------------------------------------------------------------
sadm_nfs_mount()
{
    # Validate number of parameters received (3 or 4)
    if [ $# -lt 3 ]                                                     # Less than 3 Parameter ? 
        then if [ "$SADM_QUIET" == "N" ]                                # If not in quiet mode
                then SADM_ERRMSG="[ ERROR ] $FUNCNAME - Nb. of parameter should be '3' or '4', not '$#'."
                     sadm_write_err "$SADM_ERRMSG"
                     sadm_write_err "  - Parameters received are '$@'."
                     sadm_write_err "  - 'nfs_server' 'nfs_dir' 'local mount point'  'vers=3' (optional)"
             fi
             SADM_ERRNO=1
             return 1                                                   # Error back to caller 
    fi 

    # Set NFS Mount Variables.
    NFS_SERVER="$1"                                                     # NFS Server name or IP
    NFS_DIR="$2"                                                        # NFS Directory to mount
    NFS_MOUNT_POINT="$3"                                                # Local dir. to mount nfs
    NFS_MOUNT_OPTIONS=""                                                # No NFS option default
    if [ $# -gt 3 ] ; then NFS_MOUNT_OPTIONS="$4" ; fi                  # NFS Mount option Specified
  
    # Verify existence of mount point directory, if don't exist create it. 
    umount  "$NFS_MOUNT_POINT" > /dev/null 2>&1                         # In case of re-run.
    if [ ! -d "$NFS_MOUNT_POINT" ]                                      # If mount point not exist
        then sudo mkdir -p "$NFS_MOUNT_POINT" >> $SADM_LOG 2>&1         # Create Dir mount point
             if [ $? -ne 0 ]                                            # Problem creating dir
                then if [ "$SADM_QUIET" = "N" ]                         # User want message
                        then SADM_ERRMSG="[ ERROR ] Can't create NFS mount point '$NFS_MOUNT_POINT'." 
                             sadm_write_err "$SADM_ERRMSG"
                     fi 
                     SADM_ERRNO=1
                     return 1 
             fi
    fi
    if [ "$SADM_QUIET" = "N" ]                                          # User don't want Libr. msg
        then sadm_write_log "[ OK ] NFS mount point '$NFS_MOUNT_POINT' exist." 
    fi

    # Mount the NFS Directory (With and Without options)
    if [ "$NFS_MOUNT_OPTIONS" = "" ] 
        then CMD="sudo mount -t nfs ${NFS_SERVER}:${NFS_DIR} $NFS_MOUNT_POINT "
        else CMD="sudo mount -t nfs -o ${NFS_MOUNT_OPTIONS} ${NFS_SERVER}:${NFS_DIR} $NFS_MOUNT_POINT "
    fi 
    eval "$CMD" >>$SADM_LOG 2>&1
    if [ $? -ne 0 ]                                                     # Problem Mounting NFS Dir.
        then ERRMSG="[ ERROR ] Doing $CMD"                              # Show command that failed.
             if [ "$SADM_QUIET" = "N" ] 
                then sadm_write_err "$ERRMSG"                           # Show command that failed.
             fi 
             umount "$NFS_MOUNT_POINT" > /dev/null 2>&1                 # Ensure mount point unmount
             SADM_ERRNO=1                                               # Set Return Error No.
             return 1
    fi 

    # Mount Succeeded 
    if [ "$SADM_QUIET" = "N" ]                                          # User want message
       then sadm_write_log "[ OK ] $CMD"                                # Show command that failed.
            sadm_write_log "[ INFO ] $(df -h |grep "$NFS_MOUNT_POINT")" # Show df 
    fi
    RC=0                                                                # Mount OK Return 0 to caller
                                                                        
    return $RC                                                          # Return Mount Status to Usr
}



# --------------------------------------------------------------------------------------------------
# Unmount NFS Directory 
# 
# Parameter : NFS_MOUNT_POINT                    # Local mount point to unmount
#
# Example: sadm_nfs_unmount "$MountPoint"
# --------------------------------------------------------------------------------------------------
sadm_nfs_unmount()
{
    # Validate number of parameter (1)
    if [ $# -ne 1 ] 
        then SADM_ERRMSG="[ ERROR ] In $FUNCNAME - Number of parameter expected is 1 and is $#."
             sadm_write_err "$SADM_ERRMSG" 
             sadm_write_err "  - Received : '$@'"
             sadm_write_err "  - Example:   \"sadm_nfs_unmount 'local mount point'\""
             SADM_ERRNO=1                                               # Set error no.
             return 1                                                   # Error back to caller 
    fi 
    NFS_MOUNT_POINT="$1"                                                # Local dir. to unmount

    # Verify existence of directory mount point
    if [ ! -d "$NFS_MOUNT_POINT" ]                                      # Mount point not there
        then SADM_ERRMSG="[ ERROR ] NFS mount point '$NFS_MOUNT_POINT' doesn't exist." 
             if [ "$SADM_QUIET" = "N" ] 
                then sadm_write_err "$SADM_ERRMSG"
             fi 
             SADM_ERRNO=1                                               # Set error no.
             return 1                                                   # Return error to caller
    fi 

    # Unmount NFS mounted Directory
    xpwd=$(pwd) && cd /tmp                                              # Save Cur. Dir. & cd /tmp
    umount "$NFS_MOUNT_POINT" >> "$SADM_LOG" 2>&1                       # Unmount NFS Source
    if [ $? -eq 0 ] 
        then if [ "$SADM_QUIET" = "N" ] 
                then sadm_write_log "[ OK ] Unmount of '$NFS_MOUNT_POINT' succeeded." 
                fi 
        else SADM_ERRMSG="[ ERROR ] Unmount of '$NFS_MOUNT_POINT' failed."
             if [ "$SADM_QUIET" = "N" ] 
                then sadm_write_err "$SADM_ERRMSG" 
             fi 
             SADM_ERRNO=1                                               # Set error no.
             return 1                                                   # Return error to caller
    fi
    cd "$xpwd"                                                          # Back to previous dir.

    # Save current directory & 'cd /tmp' to ensure we are not in the mount point dir. 
    # Unmount NFS mount point 
    #if [ -d "$NFS_MOUNT_POINT" ]                                        # Mount point exist
    #   then rm -fr "$NFS_MOUNT_POINT"                                  # Delete dir content
    #        if [ "$SADM_QUIET" = "N" ] 
    #          then sadm_write_log "[ OK ] NFS mount point '$NFS_MOUNT_POINT' removed." 
    #         fi 
    #fi 

    SADM_ERRNO=0                                                        # Set error no.
    return 0 
} 






#===================================================================================================
#"""
# Synopsys:
#   sadm_ping "hostname"
#
# Description:
#   Do a ping to hostname received as a paraneter.
#   
# Args: 
#   String:     The hostname to ping.
#
# Return: 
#   Integer: #  1 = Ping failed.
#               0 = Ping Succeeded.
#
# Example: 
#    sadm_ping "$SADM_VM_EXPORT_NFS_SERVER" 
#    if [ $? -ne 0 ]                                                     
#       then sadm_write_err "Ping failed."
#       else sadm_write_log "Ping succeeded."
#    fi    
#
#"""
# --------------------------------------------------------------------------------------------------
# Ping Backup server received as $1 - If it failed Return (1) error to caller
# --------------------------------------------------------------------------------------------------
sadm_ping()
{
    if [ $# -ne 1 ]                                                     # Invalid No. of Parameter
        then if [ "$SADM_QUIET" = "N" ]                                 # User want error message
                then sadm_write_err "[ ERROR ] Number of argument invalid, '$#' received by ${FUNCNAME}."
                     sadm_write_err "Should be 1, but we received $# : $* "     # Show what received
             fi
             return 1                                                   # Return Error to caller
    fi

    WSERVER=$1                                                          # System Name to ping
    ping -c 2 -W 2 $WSERVER >/dev/null 2>/dev/null                      # Ping the Server
    RC=$?  
    if [ $RC -ne 0 ]                                                    # Ping did not work
        then if [ "$SADM_QUIET" = "N" ]                                 # If Quiest mode is OFF
                then sadm_write_err "[ ERROR ] No.$RC - System '$WSERVER' doesn't respond to ping."
             fi                                                         # Then show user error msg.
             RC=1                                                       # Return error to caller
        else if [ "$SADM_QUIET" = "N" ] 
                then sadm_write_log "[ OK ] System '$WSERVER' is alive." # Inform user ping is OK
             fi 
             RC=0                                                       # Return success to caller      
    fi
    return $RC
}




# sadm_abort()
#
# Instead of issuing the command 'exit 1', we can call this function to exit gracefully.
# In construction
#
sadm_abort()
{
    sadm_write_err "[ ERROR ] Aborting execution of script '${SADM_PN}'."
    exit 1

}




# Show Script Name, version, Library Version, O/S Name/Version and Kernel version.
# Use for '-v' arguments of a script
sadm_show_version()
{
    printf "\n${SADM_PN} v${SADM_VER} - Hostname ${SADM_HOSTNAME}"
    # If NOT blank, run the command after && (using -n)
    [[ -n "$SADM_DESC" ]] && printf "\nDesc: ${SADM_DESC}"
    printf "\nSADMIN Shell Library v${SADM_LIB_VER}"
    printf "\n$(sadm_get_osname) v$(sadm_get_osversion)"
    printf " - Kernel $(sadm_get_kernel_version)"
    printf "\n\n" 
}




# sadm_trimfile() 
#   Trim a file 
#
# Parameter(s)  : 
#   1) File name to trim.
#   2) Number of lines to keep - Keep the last X number of lines  
#
# Return Value : 
#   0 - if the trim done with success 
#   1 - if problem occured while trimming the file
# 
sadm_trimfile() {
    wfile=$1 ; maxline=$2                                               # Save FileName & Trim Num.
    tail -n $maxline $wfile > $wfile.tmp && mv $wfile.tmp $wfile
    RC=$?
    return $RC



    wreturn_code=0                                                      # Default Return Code 
    if [ $# -ne 2 ]                                                     # Should have rcv 1 Param
        then SADM_ERRMSG΅"${FUNCNAME}: Should receive 2 Parameters"  # Show User Info on Err
             sadm_write_err "$SADM_ERRMSG"
             sadm_write_err "Have received $# parameters ($*)"          # Advise User to Correct
             SADM_ERRNO=1                                               # Set Error number
             return 1                                                   # Return Error to Caller
    fi

    if [ ! -r "$wfile" ]                                                # Check if File Rcvd Exist
        then sadm_write_err "sadm_trimfile : Can't read file $wfile"    # Advise user
             return 1                                                   # Return Error to Caller
    fi

    sadm_isnumeric "$maxline"                                           # Test if an Integer
    if [ $? -ne 0 ]                                                     # If not an Integer
        then wreturn_code=1                                             # Return Code report error
             sadm_write_err "${FUNCNAME}: Invalid nb. of line ($maxline)"  # Advise User
             return 1                                                   # Return Error to Caller
    fi

    nbline=$(wc -l $wfile | awk '{print $1}')                           # How many lines in the file
    if [ $nbline -le $maxline ] ; then return 0 ; fi                    # If no need to trim file
    nbdel=$(( $nbline - $maxline ))                                     # Number of lines to delete

    
    if [ "$(sadm_get_ostype)" = "DARWIN" ]                              # If MacOS
        then $SADM_SED -i '' "1,${nbdel}d" $wfile                       # Delete lines in the file
        else $SADM_SED -i    "1,${nbdel}d" $wfile                       # Delete lines in the file
    fi 
    if [ $? -ne 0 ] ; then wreturn_code=1 ; fi                          # Return Code report error
    return ${wreturn_code}                                              # Return to Caller
}




#---------------------------------------------------------------------------------------------------
# sadm_get_command_path() 
#
#   Verify presence of a command on current system and return the full path of command or blank.
#
# Parameter(s)  : 
#   1) Name of the command ('cal' for example)
#
# Return Values : 
#   0) If command exist & the full command path is returned (/usr/bin/cal).
#   1) If command doesn't exist & an empty string is returned ("")
#
#   Also return a string : 
#   - Blank              : Will return blank if the command was not found.
#   - Command Full Path: : Example if received 'lsb_release' will return '/usr/bin/lsb_release'.
#
#---------------------------------------------------------------------------------------------------
sadm_get_command_path() {
    SADM_CMD=$1                                                         # Save Parameter received
    CMD_PATH=$(command -v ${SADM_CMD})                                  # Try to get cmd path
    if [ "$?" -ne 0 ] ; then echo "" ; return 1 ; fi                    # command not found,return 1
    echo "$CMD_PATH"                                                    # echo the Command Path 
    return 0  
}



# Purpose : 
#   Determine The Installation Package Type Of Current O/S 
#
# Parameter(s)  : 
#   1) None
#
# Return Value : 
#   0= If package type was determine and echo : 
#       - rpm       (Redhat,CentOS,Suse,...), 
#       - deb       (Ubuntu,Debian,Raspbian,...)
#       - aix       (Aix)
#       - launchctl (MacOS)
#
#   1= If couldn't determine package type and echo and empty string
#
# Test: 
# packtype=$(basename $(for cmd in dpkg rpm pacman apk xbps-install; do command -v $cmd && break; done))
sadm_get_packagetype() {
    packtype=""                                                     # Initial Package None
    found=$(sadm_get_command_path 'rpm')                            # Is command rpm available ?
    if [ "$?" -eq 0 ] ; then packtype="rpm" ; echo "$packtype" ; return 0 ; fi 

    found=$(sadm_get_command_path 'dpkg')                           # Is command dpkg available ?
    if [ "$?" -eq 0 ] ; then packtype="deb" ; echo "$packtype" ; return 0 ; fi 

    found=$(sadm_get_command_path 'lslpp')                          # Is command lslpp available ?
    if [ "$?" -eq 0 ] ; then packtype="aix" ; echo "$packtype" ; return 0 ; fi 

    found=$(sadm_get_command_path 'launchctl')                      # Is command launchctl available 
    if [ "$?" -eq 0 ] ; then packtype="dmg" ; echo "$packtype" ; return 0 ; fi 

    echo "$packtype"                                                # Return Package Type
    return 1                                                        # Error - Return code 1
}



# This Function Make Sure That All  Requirements for using SADM Shell Libraries (Lib/Sadm_*) Are Met
# If Requirenments Aren't Met, Then The Script Will Abort Informing User To Correct Situation
sadm_load_cmd_path() {
    if [ "$LIB_DEBUG" -gt 4 ] ;then sadm_write_log "sadm_check_requirement\n" ; fi

    # The 'which' command is needed to determine presence of command - Return Error if not found
    if which which >/dev/null 2>&1                                      # Try the command which
        then SADM_WHICH="/usr/bin/which"; export SADM_WHICH             # Save Path of Which Command
        else sadm_write_err "[ ERROR ] The command 'which' couldn't be found\n"
             sadm_write_err "          This program is often used by the SADMIN tools\n"
             sadm_write_err "          Please install it and re-run this script\n"
             sadm_write_err "          *** Script Aborted\n"
             return 1                                                   # Return Error to Caller
    fi

    # Get Command path for Linux O/S command or "" if couldn't find it.
    if [ "$(sadm_get_ostype)" = "LINUX" ]                               # Under Linux O/S
       then SADM_DMIDECODE=$(sadm_get_command_path "dmidecode")         # Get dmidecode cmd path
            SADM_NMON=$(sadm_get_command_path "nmon")                   # Get nmon cmd path   
            SADM_ETHTOOL=$(sadm_get_command_path "ethtool")             # Get ethtool cmd path   
            SADM_PARTED=$(sadm_get_command_path "parted")               # Get parted cmd path   
            SADM_LSCPU=$(sadm_get_command_path "lscpu")                 # Get lscpu cmd path   
            SADM_FDISK=$(sadm_get_command_path "fdisk")                 # Get fdisk cmd path   
            SADM_LSB_RELEASE=$(sadm_get_command_path "lsb_release")     # Get lsb_release cmd path   
    fi

    # Special consideration for nmon on Aix 5.x & 6.x (After that it is included as part of O/S ----
    if [ "$(sadm_get_ostype)" = "AIX" ]                                 # Under Aix O/S
       then SADM_NMON=$(sadm_get_command_path "nmon")                   # Get nmon cmd path   
            if [ "$SADM_NMON" = "" ]                                    # If Command not found
               then NMON_WDIR="${SADM_PKG_DIR}/nmon/aix/"               # Where Aix nmon exec are
                    NMON_EXE="nmon_aix$(sadm_get_osmajorversion)$(sadm_get_osminorversion)"
                    NMON_USE="${NMON_WDIR}${NMON_EXE}"                  # Use exec. of your version
                    if [ ! -x "$NMON_USE" ]                             # nmon exist and executable
                        then sadm_write_log "'nmon' for AIX $(sadm_get_osversion) isn't available"
                             sadm_write_log "The nmon executable we need is ${NMON_USE}"
                        else sadm_write_log "ln -s ${NMON_USE} /usr/bin/nmon"
                             ln -s ${NMON_USE} /usr/bin/nmon            # Link nmon avail to user
                             if [ $? -eq 0 ] ; then SADM_NMON="/usr/bin/nmon" ; fi # Set SADM_NMON
                    fi
            fi
    fi

    # Get Command path for All supported O/S -------------------------------------------------------
    SADM_PERL=$(sadm_get_command_path "perl")                           # Get perl cmd path   
    SADM_SSH=$(sadm_get_command_path "ssh")                             # Get ssh cmd path   
    SADM_BC=$(sadm_get_command_path "bc")                               # Get bc cmd path   
    SADM_MUTT=$(sadm_get_command_path "mutt")                           # Get mutt cmd path   
    SADM_CURL=$(sadm_get_command_path "curl")                           # Get curl cmd path   
    SADM_MYSQL=$(sadm_get_command_path "mysql")                         # Get mysql cmd path  
    SADM_MARIADB=$(sadm_get_command_path "mariadb")                     # Get mariadb cmd path  
    SADM_SED=$(sadm_get_command_path "sed")                             # Get sed cmd path  
    SADM_RRDTOOL=$(sadm_get_command_path "rrdtool")                     # Get rrdtool cmd path  
    SADM_INXI=$(sadm_get_command_path "inxi")                           # Get inxi cmd path  

    # JQ Command is needed to read/write json file (Alert Group file)
    SADM_JQ=$(sadm_get_command_path "jq")                               # Get jq cmd path  
    if [[ "$SADM_JQ" == "" ]] 
        then sadm_write_err "The 'jq' command is missing, you need to install it." 
             sadm_write_err "Debian Family : 'apt install jq'."
             sadm_write_err "Redhat Family : 'dnf install jq'."
             sadm_write_err "Script aborted " 
             return 1 
    fi 

    return 0
}





# Function will Sleep for a number of seconds.
# Parameters:
#   - 1st is the total time to sleep in seconds.
#   - 2nd is the interval in seconds, user will be showed the remaining seconds at each interval.
sadm_sleep() {
    SLEEP_TIME=$1                                                       # Nb. Sec. to Sleep 
    SLEEP_INTERVAL=$2                                                   # Interval show user count
    TIME_LEFT=$SLEEP_TIME                                               # Time Slept in Seconds
    printf "%d" $TIME_LEFT                                              # Time left to sleep
    while [ $TIME_LEFT -gt 0 ]                                          # Loop Sleep time Exhaust
        do
        sleep $SLEEP_INTERVAL                                           # Sleep Interval Nb. Seconds
        TIME_LEFT=$(( $TIME_LEFT - $SLEEP_INTERVAL ))                   # Inc Slept Time by Interval
        printf "...%s" $TIME_LEFT                                       # Indicate Sec. Slept
        done
}



#  R E T U R N      C U R R E N T    E P O C H   T I M E
sadm_get_epoch_time() {
    if [ "$(sadm_get_ostype)" = "LINUX" ] 
        then w_epoch_time=$(date +%s)                                   # Use date to get Epoch Time
        else w_epoch_time=$(${SADM_PERL} -e 'print time')               # Use Perl to get Epoch Time
    fi
    echo "$w_epoch_time"                                                # Return Epoch to Caller
}



# --------------------------------------------------------------------------------------------------
#    C O N V E R T   E P O C H   T I M E    R E C E I V E   T O    D A T E  (YYYY.MM.DD HH:MM:SS)
# --------------------------------------------------------------------------------------------------
sadm_epoch_to_date() {

    if [ $# -ne 1 ]                                                     # Should have rcv 1 Param
        then sadm_write_err "No parameter received by $FUNCNAME function" # Show User Info on Error
             sadm_write_err "Please correct your script - Script Aborted" # Advise User to Correct
             sadm_stop 1                                                # Prepare to exit gracefully
             exit 1                                                     # Terminate the script
    fi
    wepoch=$1                                                           # Save Epoch Time Receivec

    # Verify if parameter received is all numeric - If not advice user and exit
    echo $wepoch | grep [^0-9] > /dev/null 2>&1                         # Grep for Number
    if [ "$?" -eq "0" ]                                                 # Not All Number
        then sadm_write_err "Incorrect parameter received by \"sadm_epoch_to_date\" function"
             sadm_write_err "Should recv. epoch time & received ($wepoch)" # Advise User
             sadm_write_err "Please correct situation - Script Aborted"    # Advise that will abort
             sadm_stop 1                                                # Prepare to exit gracefully
             exit 1                                                     # Terminate the script
    fi

    # Format the Converted Epoch time obtain from Perl
    WDATE=`$SADM_PERL -e "print scalar(localtime($wepoch))"`            # Perl Convert Epoch to Date
    YYYY=`echo    $WDATE | awk '{ print $5 }'`                          # Extract the Year
    HMS=`echo     $WDATE | awk '{ print $4 }'`                          # Extract Hour:Min:Sec
    DD=`echo      $WDATE | awk '{ print $3 }'`                          # Extract Day Number
    MON_STR=`echo $WDATE | awk '{ print $2 }'`                          # Extract Month String
    if [ "$MON_STR" = "Jan" ] ; then MM=01 ; fi                         # Convert Jan to 01
    if [ "$MON_STR" = "Feb" ] ; then MM=02 ; fi                         # Convert Feb to 02
    if [ "$MON_STR" = "Mar" ] ; then MM=03 ; fi                         # Convert Mar to 03
    if [ "$MON_STR" = "Apr" ] ; then MM=04 ; fi                         # Convert Apr to 04
    if [ "$MON_STR" = "May" ] ; then MM=05 ; fi                         # Convert May to 05
    if [ "$MON_STR" = "Jun" ] ; then MM=06 ; fi                         # Convert Jun to 06
    if [ "$MON_STR" = "Jul" ] ; then MM=07 ; fi                         # Convert Jul to 07
    if [ "$MON_STR" = "Aug" ] ; then MM=08 ; fi                         # Convert Aug to 08
    if [ "$MON_STR" = "Sep" ] ; then MM=09 ; fi                         # Convert Sep to 09
    if [ "$MON_STR" = "Oct" ] ; then MM=10 ; fi                         # Convert Oct to 10
    if [ "$MON_STR" = "Nov" ] ; then MM=11 ; fi                         # Convert Nov to 11
    if [ "$MON_STR" = "Dec" ] ; then MM=12 ; fi                         # Convert Dec to 12
    w_epoch_to_date="${YYYY}.${MM}.${DD} ${HMS}"                        # Combine Data to form Date
    echo "$w_epoch_to_date"                                             # Return converted date
}



# --------------------------------------------------------------------------------------------------
#    C O N V E R T   D A T E  (YYYY.MM.DD HH:MM:SS)  R E C E I V E D   T O    E P O C H   T I M E
# --------------------------------------------------------------------------------------------------
sadm_date_to_epoch() {
    if [ $# -ne 1 ]                                                     # Should have rcv 1 Param
        then sadm_write_err "No Parameter received by $FUNCNAME function." # Log Error Mess,
             sadm_write_err "Please correct script please,script aborted." # Advise that will abort
             sadm_stop 1                                                # Prepare to exit gracefully
             exit 1                                                     # Terminate the script
    fi

    WDATE=$1                                                            # Save Received Date
    YYYY=`echo $WDATE | awk -F. '{ print $1 }'`                         # Extract Year from Rcv Date
    MTH=` echo $WDATE | awk -F. '{ print $2 }'`                         # Extract MTH  from Rcv Date
    DD=`echo   $WDATE | awk -F. '{ print $3 }' | awk '{ print $1 }'`    # Extract Day
    HH=`echo   $WDATE | awk '{ print $2 }' | awk -F: '{ print $1 }'`    # Extract Hours
    MM=`echo   $WDATE | awk '{ print $2 }' | awk -F: '{ print $2 }'`    # Extract Min
    SS=`echo   $WDATE | awk '{ print $2 }' | awk -F: '{ print $3 }'`    # Extract Sec
    case "$(sadm_get_ostype)" in
        "LINUX")    if [ ${#DD} -lt 2 ]     ; then  DD=` printf "%02d" $DD`     ; fi
                    if [ ${#MTH} -lt 2 ]    ; then  MTH=`printf "%02d" $MTH`    ; fi
                    if [ ${#HH} -lt 2 ]     ; then  HH=` printf "%02d" $HH`     ; fi
                    if [ ${#MM} -lt 2 ]     ; then  MM=` printf "%02d" $MM`     ; fi
                    if [ ${#SS} -lt 2 ]     ; then  SS=` printf "%02d" $SS`     ; fi
                    sadm_date_to_epoch=`date +"%s" -d "$YYYY/$MTH/$DD $HH:$MM:$SS" `
                    ;;
        "AIX")      if [ "$MTH" -gt 0 ] ; then MTH=`echo $MTH | sed 's/^0//'` ; fi      # Remove Leading 0 from Mth
                    MTH=`echo "$MTH -1" | $SADM_BC`
                    DD=`echo   $WDATE | awk -F. '{ print $3 }' | awk '{ print $1 }' | sed 's/^0//'` # Extract Day
                    HH=`echo   $WDATE | awk '{ print $2 }' | awk -F: '{ print $1 }' | sed 's/^0//'` # Extract Hours
                    MM=`echo   $WDATE | awk '{ print $2 }' | awk -F: '{ print $2 }' | sed 's/^0//'` # Extract Min
                    SS=`echo   $WDATE | awk '{ print $2 }' | awk -F: '{ print $3 }' | sed 's/^0//'` # Extract Sec
                    sadm_date_to_epoch=`perl -e "use Time::Local; print timelocal($SS,$MM,$HH,$DD,$MTH,$YYYY)"`
                    ;;
        "DARWIN")   if [ ${#DD} -lt 2 ]     ; then  DD=` printf "%02d" $DD`     ; fi
                    if [ ${#MTH} -lt 2 ]    ; then  MTH=`printf "%02d" $MTH`    ; fi
                    if [ ${#HH} -lt 2 ]     ; then  HH=` printf "%02d" $HH`     ; fi
                    if [ ${#MM} -lt 2 ]     ; then  MM=` printf "%02d" $MM`     ; fi
                    if [ ${#SS} -lt 2 ]     ; then  SS=` printf "%02d" $SS`     ; fi
                    sadm_date_to_epoch=`date -j -f "%Y/%m/%d %T" "$YYYY/$MTH/$DD $HH:$MM:$SS" +"%s"`
                    ;;
    esac
    echo "$sadm_date_to_epoch"                                          # Return Epoch of Date Rcv.
}



# Convert seconds into a formatted hours:minutes:seconds
sadm_convert_sec2hms()
{
    # Total number of seconds to show and format like HH:MM:SS
    declare -i total_seconds=$1    
    declare -i remaining_sec                            
    

    # Calculate how many hours ($HOURS) in the number of seconds received.
    if [ "$total_seconds" -gt 3600 ]                                    # More than 1 hour (3600sec)
        then full_hours=$(echo "$total_seconds / 3600" | $SADM_BC)      # How many hours 
             HOURS=${full_hours%.*}                                     # Float result to integer
             #w=$((HOURS * 3600 ))
             remaining_sec=$(( total_seconds - ((HOURS * 3600 ))  ))    # Substract hours * 3600
        else HOURS=0                                                    # No hours = 0 
             remaining_sec=$total_seconds                               # Set remaining seconds
    fi
    #sadm_write_log "caca $HOURS Hours in $total_seconds sec., remaining seconds: $remaining_sec" 

    # With the remaining seconds, calculate how many minutes (MINUTES)
    if [ "$remaining_sec" -gt 60 ]                                      # Remaining Sec > 60sec=1Min
        then #echo "coco0 remaning sec:$remaining_sec bc=$SADM_BC"
             full_minutes=$(echo "$remaining_sec / 60" | $SADM_BC)      # Nb minute in sec.remaining
             #echo "coco1 full_minutes:$full_minutes" 
             MINUTES=${full_minutes%.*}                                 # Float result to integer
             #echo "coco2 full_minutes:$full_minutes MINUTES=$MINUTES" 
             #$w=$(( MINUTES * 60 ))                                    # Float to integer
             (( SECONDS = $remaining_sec - (( MINUTES * 60 )) ))        # Calculate remaining second
             #remaining_sec=$SECONDS                                        
        else SECONDS=$remaining_sec
             MINUTES=0 
    fi
    #sadm_write_log "$HOURS Hours & $MINUTES minutes & $SECONDS seconds, remaining seconds: $remaining_sec"

    if [[ "$HOURS"   -ne 0 ]] ; then hrs=$(printf "%-d hrs " $HOURS)   ;else hrs="" ; fi 
    if [[ "$MINUTES" -ne 0 ]] ; then min=$(printf "%-d min " $MINUTES) ;else min="" ; fi
    if [[ "$HOURS"   -eq 0 ]] && [[ "$MINUTES" -eq 0 ]] && [[ "$SECONDS" -eq 0 ]] ; then SECONDS=1 ; fi
    if [[ "$SECONDS" -ne 0 ]] ; then sec=$(printf "%-d sec " $SECONDS) ;else sec="" ; fi
    echo "${hrs}${min}${sec}"
}


sadm_validate_datetime() {
    local input="$1"

    # 1. Enforce the exact layout using a Regular Expression
    # Matches: 4 digits, dot, 2 digits, dot, 2 digits, space, 2 digits, colon, 2 digits, colon, 2 digits
    if [[ ! "$input" =~ ^[0-9]{4}\.[0-9]{2}\.[0-9]{2}[[:space:]][0-9]{2}:[0-9]{2}:[0-9]{2}$ ]]
        then return 1
    fi

    # 2. Transform dots to dashes so the GNU 'date' utility can parse it
    # 'YYYY.MM.DD HH:MM:SS' becomes 'YYYY-MM-DD HH:MM:SS'
    local normalized_input="${input//./-}"

    # 3. Use GNU date to verify if it is a real calendar date/time
    if date -d "$normalized_input" >/dev/null 2>&1; then
        return 0  # Valid
    else
        return 1  # Invalid calendar date (e.g., 2026.02.31)
    fi
}


# --------------------------------------------------------------------------------------------------
#    Calculate elapse time between date1 (YYYY.MM.DD HH:MM:SS) and date2 (YYYY.MM.DD HH:MM:SS)
#    Date 1 MUST be greater than date 2  (Date 1 = Like End time,  Date 2 = Start Time )
# Return: 
#   The difference ($1 - $2) in the format HH:MM:SS.
# --------------------------------------------------------------------------------------------------
sadm_elapse() {

    if [ $# -ne 2 ]                                             # Should have received 2 Parameters
        then sadm_write_err "Invalid number of parameter received by $FUNCNAME function."
             sadm_write_err "Function received this '$@'."
             return 1                                           # Return error to caller
    fi

    w_endtime=$1                                                        # Ending YYYY.MM.DD HH:MM:SS
    w_starttime=$2                                                      # Start YYYY.MM.DD HH:MM:SS


    #sadm_validate_datetime "$w_endtime"                         # Check if a valid Date & Time
    #if [[ $? -ne 0 ]] ; then echo "00:00:00" ; return ; fi      # If Invalid, default is 00:00:00
#   # if [[ $? -ne 0 ]] ; then sadm_write_err "Invalid end date : '$w_endtime'"   ; return 1 ; fi
    #sadm_validate_datetime "$w_startime" 
    #if [[ $? -ne 0 ]] ; then echo "00:00:00" ; return ; fi
#   # if [[ $? -ne 0 ]] ; then sadm_write_err "Invalid start date : '$w_starttime'" ; return 1 ; fi

    epoch_start=$(sadm_date_to_epoch "$w_starttime")            # Convert Start Time to Epoch Time
    epoch_end=$(sadm_date_to_epoch "$w_endtime")                # Convert End time to Epoch Time
    epoch_elapse=$(($epoch_end - $epoch_start))                 # Calculate Elepase time in Seconds

    if [ "$epoch_elapse" = "" ] ; then epoch_elapse=0 ; fi              # If nb Sec Greater than 1Hr
    whour=00 ; wmin=00 ; wsec=00

    #sadm_elapse=$(sadm_convert_sec2hms $epoch_elapse)

    # Calculate number of hours (1 hr = 3600 Seconds)
    if [ "$epoch_elapse" -gt 3599 ]                                     # If nb Sec Greater than 1Hr
        then whour=`echo "$epoch_elapse / 3600" | $SADM_BC`             # Calculate nb of Hours
             epoch_elapse=`echo "$epoch_elapse - ($whour * 3600)" | $SADM_BC` # Sub Hr*Sec from elapse
    fi
#
    # Calculate number of minutes 1 Min = 60 Seconds)
    if [ "$epoch_elapse" -gt 59 ]                                       # If more than 1 min left
       then  wmin=`echo "$epoch_elapse / 60" | $SADM_BC`                # Calc. Nb of minutes
             epoch_elapse=`echo  "$epoch_elapse - ($wmin * 60)" | $SADM_BC` # Sub Min*Sec from elapse
    fi
#
    wsec=$epoch_elapse                                                  # left is less than 60 sec
    sadm_elapse=`printf "%02d:%02d:%02d" ${whour} ${wmin} ${wsec}`      # Format Result
    echo "$sadm_elapse"                                                 # Return Result to caller
}



# Function Determine The O/S Version Number
sadm_get_osversion() {
    osver="0.0"                                                    # Default Value
    case "$(sadm_get_ostype)" in
        "LINUX")    fos_name=$(sadm_get_osname)
                    if [ "$SADM_LSB_RELEASE" != "" ] && [ -x "$SADM_LSB_RELEASE" ]
                       then osver=$($SADM_LSB_RELEASE -rs | tail -1)
                    fi 
                    if [ "$fos_name" = "UBUNTU" ] && [ -r "$OS_RELFILE" ]
                       then osver=$(grep "^VERSION=" $OS_RELFILE |cut -d'"' -f2 |cut -d' ' -f 1)
                    fi
                    if [ "$fos_name" = "DEBIAN" ] && [ -r /etc/debian_version ] 
                       then osver=$(cat /etc/debian_version) 
                    fi
                    if [ "$osver" = "0.0" ] 
                        then sadm_write_err "[ ERROR ] Couldn't get O/S version on '${fos_name}'."
                    fi 
                    ;;
        "AIX")      osver="$(uname -v).$(uname -r)"                  # Get Aix Version
                    ;;
        "DARWIN")   osver="$(sw_vers -productVersion)"               # Get O/S Version on MacOS
                    ;;
    esac
    echo "$osver"
}



# Return the os (distribution) major version
sadm_get_osmajorversion() {
    case "$(sadm_get_ostype)" in
        "LINUX")    wosmajorversion=`echo $(sadm_get_osversion) | awk -F. '{ print $1 }'| tr -d ' '`
                    ;;
        "AIX")      wosmajorversion=`uname -v`
                    ;;
        "DARWIN")   wosint=`sw_vers -productVersion | awk -F '.' '{print $1}'`
                    wosmajorversion=`sw_vers -productVersion | awk -F '.' '{print $1 "." $2}'`
                    if [ "$wosint" -gt 10 ] ; then wosmajorversion=$wosint ; fi
                    ;;
    esac
    echo "$wosmajorversion"
}



# Return the os (distribution) minor version
sadm_get_osminorversion() {
    case "$(sadm_get_ostype)" in
        "LINUX")  wosminorversion=$(echo $(sadm_get_osversion) | awk -F. '{ print $2 }'| tr -d ' ')
                  if [ -f /etc/debian_version ] 
                     then wosminorversion=$(head -1 /etc/debian_version | awk -F\. '{ print $2 }')
                  fi 
                  ;;
        "AIX")    wosminorversion=$(uname -r)
                  ;;
        "DARWIN") wosminorversion=$(sw_vers -productVersion | awk -F '.' '{print $3 }')
                  ;;
    esac
    echo "$wosminorversion"
}



# Return the os type (AIX/LINUX/DARWIN/SUNOS) -- Always returned in uppercase
sadm_get_ostype() {
    sadm_get_ostype=$(uname -s | tr '[:lower:]' '[:upper:]')
    echo "$sadm_get_ostype"
}


# Return The O/S Code Name
sadm_get_oscodename() {
    case "$(sadm_get_ostype)" in
        "DARWIN")   wver="$(sadm_get_osmajorversion)"                   # Default is OX Version
                    if [ "$wver"  = "10.0" ]  ; then oscode="Cheetah"       ;fi
                    if [ "$wver"  = "10.1" ]  ; then oscode="Puma"          ;fi
                    if [ "$wver"  = "10.2" ]  ; then oscode="Jaguar"        ;fi
                    if [ "$wver"  = "10.3" ]  ; then oscode="Panther"       ;fi
                    if [ "$wver"  = "10.4" ]  ; then oscode="Tiger"         ;fi
                    if [ "$wver"  = "10.5" ]  ; then oscode="Leopard"       ;fi
                    if [ "$wver"  = "10.6" ]  ; then oscode="Snow Leopard"  ;fi
                    if [ "$wver"  = "10.7" ]  ; then oscode="Lion"          ;fi
                    if [ "$wver"  = "10.8" ]  ; then oscode="Mountain Lion" ;fi
                    if [ "$wver"  = "10.9" ]  ; then oscode="Mavericks"     ;fi
                    if [ "$wver"  = "10.10" ] ; then oscode="Yosemite"      ;fi
                    if [ "$wver"  = "10.11" ] ; then oscode="El Capitan"    ;fi
                    if [ "$wver"  = "10.12" ] ; then oscode="Sierra"        ;fi
                    if [ "$wver"  = "10.13" ] ; then oscode="High Sierra"   ;fi
                    if [ "$wver"  = "10.14" ] ; then oscode="Mojave"        ;fi
                    if [ "$wver"  = "10.15" ] ; then oscode="Catalina"      ;fi
                    if [ "$wver"  = "11" ]    ; then oscode="Big Sur"       ;fi
                    if [ "$wver"  = "12" ]    ; then oscode="Monterey"      ;fi
                    if [ "$wver"  = "13" ]    ; then oscode="Ventura"       ;fi
                    if [ "$wver"  = "14" ]    ; then oscode="Sonoma"        ;fi
                    if [ "$wver"  = "15" ]    ; then oscode="Sequoia"       ;fi
                    if [ "$wver"  = "26" ]    ; then oscode="Tahoe"         ;fi
                    if [ "$wver"  = "27" ]    ; then oscode="Golden Gate"   ;fi
                    ;;
        "LINUX")    if [ "$SADM_LSB_RELEASE" != "" ] && [ -x "$SADM_LSB_RELEASE" ]
                       then oscode=$($SADM_LSB_RELEASE -sc)
                       else if [ -f "$OS_REL" ] 
                               then grep -q "^VERSION=" $OS_REL 
                                    if [ $? -eq 0 ]
                                       then grep '^VERSION=' $OS_REL | grep -q '('
                                            if [ $? -eq 0 ] 
                                                then oscode=$(grep '^VERSION=' $OS_REL | cut -d'(' -f2)
                                                     oscode=$(echo $oscode | cut -d')' -f1)
                                                else oscode=""
                                            fi
                                    fi 
                            fi 
                    fi 
                    ;;
        "AIX")      oscode="IBM_AIX"
                    ;;
    esac
    echo "$oscode"
}


#---------------------------------------------------------------------------------------------------
# sadm_get_osname()
# 
# Return : 
#   - The O/S name (Always returned in uppercase).
#     (REDHAT,ROCKY,ALMA,CENTOS,DEBIAN,UBUNTU,MACOS,FEDORA,RASPBIAN,AIX)
#
#---------------------------------------------------------------------------------------------------
sadm_get_osname() {
    case "$(sadm_get_ostype)" in
        "DARWIN")   wosname=$(sw_vers -productName | tr -d ' ')
                    wosname=$(echo $wosname | tr '[:lower:]' '[:upper:]')
                    ;;
        "LINUX")    if [ -f "$SADM_LSB_RELEASE" ] && [ -x "$SADM_LSB_RELEASE" ]
                       then wosname=$($SADM_LSB_RELEASE -si)
                       else if [ -f "$OS_REL" ]                         # /etc/os-release exist ?
                               then grep -q '^ID=' $OS_REL 
                                    if [ $? -eq 0 ]
                                       then wosname=$(awk -F= '/^ID=/ {print $2}' $OS_REL)
                                            wosname=$(echo $wosname | tr -d '"' )
                                       else wosname=""
                                    fi 
                            fi 
                    fi 
                    

                    wosname=$(echo "$wosname" | tr '[:lower:]' '[:upper:]') # O/S name in uppercase
                    # lsb_release return 'RockyLinux' & /etc/os-release ID='Rocky', make it ROCKY.
                    if [ "$wosname" = "ROCKYLINUX" ]             ; then wosname="ROCKY"    ;fi
                    if [ "$wosname" = "ALMALINUX"  ]             ; then wosname="ALMA"     ;fi
                    # Rename CENTOSSTREAM MAKING it CENTOS
                    if [ "$wosname" = "CENTOSSTREAM" ]           ; then wosname="CENTOS"   ;fi
                    # RedHat ID can be different accross time , making it REDHAT
                    if [ "$wosname" = "REDHATENTERPRISESERVER" ] ; then wosname="REDHAT"   ;fi
                    if [ "$wosname" = "REDHATENTERPRISEAS" ]     ; then wosname="REDHAT"   ;fi
                    if [ "$wosname" = "REDHATENTERPRISE" ]       ; then wosname="REDHAT"   ;fi
                    if [ "$wosname" = "RHEL" ]                   ; then wosname="REDHAT"   ;fi
                    if [ -f /etc/rpi-issue ]                     ; then wosname="RASPBIAN" ;fi
                    ;;
        "AIX")      wosname="AIX"
                    ;;
        *)          wosname="UNKNOWN"
                    ;;
    esac
    echo "$wosname"
}



# Return Sadmin Release Version Number
sadm_get_release() {
    if [ -r "$SADM_REL_FILE" ]
        then wrelease=$(cat $SADM_REL_FILE)
        else wrelease="00.00"
    fi
    echo "$wrelease"
}



# --------------------------------------------------------------------------------------------------
#                                 RETURN THE HOSTNAME (SHORT)
# --------------------------------------------------------------------------------------------------
sadm_get_hostname() {
    case "$(sadm_get_ostype)" in
        "AIX")      whostname=$(hostname | awk -F. '{ print $1 }')      # Get HostName
                    ;;
        *)          whostname=$(hostname -s)                            # Get rid of domain name
                    ;;
    esac
    echo "$whostname"
}


# --------------------------------------------------------------------------------------------------
#                                 RETURN THE DOMAINNAME (SHORT)
# --------------------------------------------------------------------------------------------------
sadm_get_domainname() {
    wdom=""
    case "$(sadm_get_ostype)" in
        "LINUX")   
            wdom=""                                                     # No Domain Default
            wdom=$(hostname -d)                                         # Get Hostname Domain
            if [ $? -ne 0 ] || [ "$wdom" = "" ]                         # If Domain Name Problem
                then host -4 ${SADM_HOSTNAME} >/dev/null 2>&1           # Try host Command
                     if [ $? -eq 0 ]                                    # Host Command worked ?
                        then wdom=$(host ${SADM_HOSTNAME} |head -1 |awk '{ print $1 }' |cut -d. -f2-3)
                             if [ $wdom = ${SADM_HOSTNAME} ] ; then wdom="" ;fi  
                     fi
            fi
            ;;
        "AIX")              
            wdom=$(namerslv -s | grep domain | awk '{ print $2 }')
            ;;
        "DARWIN")              
            wdom=`scutil --dns |grep 'search domain\[0\]' |head -1 |awk -F\: '{print $2}' |tr -d ' '`
            ;;            
    esac

    if [ "$wdom" = "" ] ; then wdom="$SADM_DOMAIN" ; fi                 # No Domain = Def DomainName
    echo "$wdom"

}



# --------------------------------------------------------------------------------------------------
#                        RETURN THE FULLY QUALIFIED NAME OF THE SYSTEM
# --------------------------------------------------------------------------------------------------
sadm_get_fqdn() {
    case "$(sadm_get_ostype)" in
        "LINUX")    echo "${SADM_HOSTNAME}.$(sadm_get_domainname)"
                    #echo "$(hostname --fqdn)"
                    ;;
        "DARWIN")   echo "${SADM_HOSTNAME}.$(sadm_get_domainname)"
                    ;;
        "AIX")      echo "${SADM_HOSTNAME}.$(sadm_get_domainname)"
                    ;;
    esac
}



# --------------------------------------------------------------------------------------------------
#                              RETURN THE IP OF THE CURRENT HOSTNAME
# --------------------------------------------------------------------------------------------------
sadm_get_host_ip() {
    case "$(sadm_get_ostype)" in
        "LINUX")    hostname -I > /dev/null 2>&1
                    if [ $? -eq 0 ] 
                        then whost_ip=$(hostname -I | awk '{ print $1 }')
                        else whost_ip=$(hostname -i | awk '{ print $1 }')
                    fi                     
                    #whost_ip=$(host ${SADM_HOSTNAME} |awk '{ print $4 }' |head -1)
                    ;;
        "AIX")      whost_ip=$(host ${SADM_HOSTNAME}.$(sadm_get_domainname) |head -1 |awk '{ print $3 }')
                    ;;
        "DARWIN")   whost_ip=$(host ${SADM_HOSTNAME} | awk '{ print $4 }' | head -1)
                    #whost_ip=`ifconfig |grep inet | grep broadcast | awk '{ print $2 }'`
                    ;;
    esac
    echo "$whost_ip"
}



# --------------------------------------------------------------------------------------------------
#                           Return The IPs of the current Hostname
# --------------------------------------------------------------------------------------------------
sadm_server_ips() {

    index=0 ; sadm_server_ips=""                                        # Init Variables at Start
    xfile="$SADM_TMP_DIR/sadm_ips_$$"                                   # IP Info Work File Name
    if [ -f "$xfile" ] ; then rm -f $xfile >/dev/null 2>&1 ;fi          # Make sure doesn't exist

    case "$(sadm_get_ostype)" in
        "LINUX")    ip addr |grep 'inet ' |grep -v '127.0.0' |awk '{ printf "%s %s\n",$2,$NF }'>$xfile
                    while read sadm_wip                                 # Read IP one per line
                        do
                        if [ "$index" -ne 0 ]                            # Don't add , for 1st IP
                            then sadm_servers_ips="${sadm_servers_ips}," # For others IP add ","
                        fi
                        SADM_IP=`echo $sadm_wip |awk -F/ '{ print $1 }'` # Get IP Address
                        SADM_MASK_NUM=`echo $sadm_wip |awk -F/ '{ print $2 }' |awk '{ print $1 }'`
                        SADM_IF=`echo $sadm_wip | awk '{ print $2 }'`   # Get Interface Name
                        if [ "$SADM_MASK_NUM" = "1"  ] ; then SADM_MASK="128.0.0.0"        ; fi
                        if [ "$SADM_MASK_NUM" = "2"  ] ; then SADM_MASK="192.0.0.0"        ; fi
                        if [ "$SADM_MASK_NUM" = "3"  ] ; then SADM_MASK="224.0.0.0"        ; fi
                        if [ "$SADM_MASK_NUM" = "4"  ] ; then SADM_MASK="240.0.0.0"        ; fi
                        if [ "$SADM_MASK_NUM" = "5"  ] ; then SADM_MASK="248.0.0.0"        ; fi
                        if [ "$SADM_MASK_NUM" = "6"  ] ; then SADM_MASK="252.0.0.0"        ; fi
                        if [ "$SADM_MASK_NUM" = "7"  ] ; then SADM_MASK="254.0.0.0"        ; fi
                        if [ "$SADM_MASK_NUM" = "8"  ] ; then SADM_MASK="255.0.0.0"        ; fi
                        if [ "$SADM_MASK_NUM" = "9"  ] ; then SADM_MASK="255.128.0.0"      ; fi
                        if [ "$SADM_MASK_NUM" = "10" ] ; then SADM_MASK="255.192.0.0"      ; fi
                        if [ "$SADM_MASK_NUM" = "11" ] ; then SADM_MASK="255.224.0.0"      ; fi
                        if [ "$SADM_MASK_NUM" = "12" ] ; then SADM_MASK="255.240.0.0"      ; fi
                        if [ "$SADM_MASK_NUM" = "13" ] ; then SADM_MASK="255.248.0.0"      ; fi
                        if [ "$SADM_MASK_NUM" = "14" ] ; then SADM_MASK="255.252.0.0"      ; fi
                        if [ "$SADM_MASK_NUM" = "15" ] ; then SADM_MASK="255.254.0.0"      ; fi
                        if [ "$SADM_MASK_NUM" = "16" ] ; then SADM_MASK="255.255.0.0"      ; fi
                        if [ "$SADM_MASK_NUM" = "17" ] ; then SADM_MASK="255.255.128.0"    ; fi
                        if [ "$SADM_MASK_NUM" = "18" ] ; then SADM_MASK="255.255.192.0"    ; fi
                        if [ "$SADM_MASK_NUM" = "19" ] ; then SADM_MASK="255.255.224.0"    ; fi
                        if [ "$SADM_MASK_NUM" = "20" ] ; then SADM_MASK="255.255.240.0"    ; fi
                        if [ "$SADM_MASK_NUM" = "21" ] ; then SADM_MASK="255.255.248.0"    ; fi
                        if [ "$SADM_MASK_NUM" = "22" ] ; then SADM_MASK="255.255.252.0"    ; fi
                        if [ "$SADM_MASK_NUM" = "23" ] ; then SADM_MASK="255.255.254.0"    ; fi
                        if [ "$SADM_MASK_NUM" = "24" ] ; then SADM_MASK="255.255.255.0"    ; fi
                        if [ "$SADM_MASK_NUM" = "25" ] ; then SADM_MASK="255.255.255.128"  ; fi
                        if [ "$SADM_MASK_NUM" = "26" ] ; then SADM_MASK="255.255.255.192"  ; fi
                        if [ "$SADM_MASK_NUM" = "27" ] ; then SADM_MASK="255.255.255.224"  ; fi
                        if [ "$SADM_MASK_NUM" = "28" ] ; then SADM_MASK="255.255.255.240"  ; fi
                        if [ "$SADM_MASK_NUM" = "29" ] ; then SADM_MASK="255.255.255.248"  ; fi
                        if [ "$SADM_MASK_NUM" = "30" ] ; then SADM_MASK="255.255.255.252"  ; fi
                        if [ "$SADM_MASK_NUM" = "31" ] ; then SADM_MASK="255.255.255.254"  ; fi
                        if [ "$SADM_MASK_NUM" = "32" ] ; then SADM_MASK="255.255.255.255"  ; fi
                        SADM_MAC=`ip addr show ${SADM_IF} | grep 'link' |head -1 | awk '{ print $2 }'`
                        sadm_servers_ips="${sadm_servers_ips}${SADM_IF}|${SADM_IP}|${SADM_MASK}|${SADM_MAC}"
                        index=`expr $index + 1`                         # Increment Index by 1
                        done < $xfile                                   # Read IP From Generated File
                    rm -f $xfile > /dev/null 2>&1    # Remove TMP IP File Output
                    ;;
        "AIX")      rm -f $xfile > /dev/null 2>&1    # Del TMP file - Make sure
                    ifconfig -a | grep 'flags' | grep -v 'lo0:' | awk -F: '{ print $1 }' >$xfile
                    while read sadm_wip                                 # Read IP one per line
                        do
                        if [ "$index" -ne 0 ]                           # Don't add ; for 1st IP
                            then sadm_servers_ips="${sadm_servers_ips},"# For others IP add ";"
                        fi
                        SADM_IP=`ifconfig $sadm_wip |grep inet |awk '{ print $2 }'` # Get IP Address
                        SADM_MASK=`lsattr -El $sadm_wip | grep -i netmask | awk '{ print $2 }'`
                        SADM_IF="$sadm_wip"                             # Get Interface Name
                        SADM_MAC=`entstat -d $sadm_wip | grep 'Hardware Address:' | awk  '{  print $3 }'`
                        sadm_servers_ips="${sadm_servers_ips}${SADM_IF}|${SADM_IP}|${SADM_MASK}|${SADM_MAC}"
                        index=`expr $index + 1`                         # Increment Index by 1
                        done < $xfile                                   # Read IP From Generated File
                    ;;
        "DARWIN")   FirstTime=0
                    while [ $index -le 10 ]                             # Process from en0 to en9
                        do
                        ipconfig getpacket en${index} >$xfile 2>&1      # Get Info about Interface
                        if [ $? -eq 0 ]                                 # If Device in use
                            then SADM_IP=`ipconfig getifaddr en${index} | tr -d '\n'`
                                 SADM_MASK=`ipconfig getpacket en${index} |grep subnet_mask |awk '{ print $3 }'`
                                 SADM_IF="en${index}"                   # Set Interface Name
                                 SADM_MAC=`ipconfig getpacket en${index} | grep chaddr | awk '{ print $3 }'`
                                 NEWIP="${SADM_IF}|${SADM_IP}|${SADM_MASK}|${SADM_MAC}"
                                 if [ "$FirstTime" -eq 0 ]              # If First IP to be Added
                                     then sadm_servers_ips="${NEWIP}"   # List of IP = New Ip
                                          FirstTime=1                   # No More the first Time
                                     else sadm_servers_ips="${sadm_servers_ips},${NEWIP}"
                                 fi
                        fi
                        index=$((index + 1))
                        done
                    ;;
    esac
    if [ -f "$xfile" ] ; then rm -f $xfile >/dev/null 2>&1  ; fi        # Del. WorkFile before exit
    echo "$sadm_servers_ips"
}



# Delete if file exist, rm -f force
sadm_silentremove() {
    if [ "$#" -ne 1 ] ; then return 1 ; fi
    fn=$1
    if [ -f "$fn" ] ; then rm -f "$fn" >/dev/null $2>&1 ; fi
    return 0 
}



# --------------------------------------------------------------------------------------------------
#                    Return a "P" if server is physical and "V" if it is Virtual
# --------------------------------------------------------------------------------------------------
sadm_server_type() {
    case "$(sadm_get_ostype)" in
        "LINUX")    if command -v systemd-detect-virt >/dev/null
                       then wout=$(systemd-detect-virt) 
                            if [ "$wout" == "none" ] 
                                then sadm_server_type="P"               # none = not a VM
                                else sadm_server_type="V"               # Not none then a VM
                            fi
#                       else if command -v hostnamectl >/dev/null
#                               then wout=$(hostnamectl status |awk -F: '/Chassis:/ {print $2}' |tr -d ' ')
#                                    if [ "$wout" == "vm" ]              # vm = virtual machine
#                                        then sadm_server_type="V"  
#                                        else sadm_server_type="P"  
#                                    fi
#                            fi
                    fi 
                    ;;
        "AIX")      sadm_server_type="P"                                # Default Assume Physical
                    ;;
        "DARWIN")   sadm_server_type="P"                                # Default Assume Physical
                    ;;
    esac
    echo "$sadm_server_type"
}




# --------------------------------------------------------------------------------------------------
#                               RETURN THE MODEL OF THE SERVER
# --------------------------------------------------------------------------------------------------
sadm_server_model() {
    
    # Linux on a Raspberry Pi 
    if [ "$(sadm_get_ostype)" = "LINUX" ] 
        then sarch=$(arch)
             if [ "${sarch:0:3}" = "arm" ] || [ "$(arch)" = "aarch64" ]
                then wmodel=$(awk -F\: '/^Model/ {print $2}' /proc/cpuinfo)
                     wmodel=$(echo "$wmodel" | awk '{$1=$1};1')
                     echo "$wmodel"
                     return 0 
             fi 
    fi

    # Linux on Virtual Machine
    if [ "$(sadm_get_ostype)" = "LINUX" ] && [ "$(sadm_server_type)" != "P" ]
        then wmodel="VM"
             A=$(${SADM_DMIDECODE} -s system-manufacturer | awk '{print $1}' |tr [A-Z] [a-z])
             if [ "$A" = "vmware," ]    ; then wmodel="VMWARE"     ; fi
             A=$(${SADM_DMIDECODE} -s bios-version | tr [A-Z] [a-z])
             if [ "$A" = "virtualbox" ] ; then wmodel="VIRTUALBOX" ; fi 
             echo "$wmodel"
             return 0 
    fi 

    # Linux on Physical Machine
    if [ "$(sadm_get_ostype)" = "LINUX" ] && [ "$(sadm_server_type)" = "P" ]
        then wmodel="" ; manufacturer=""
             manufacturer=$(${SADM_DMIDECODE} -s system-manufacturer) 
             if [ "${#manufacturer}" -ne 0 ] 
                then ${SADM_DMIDECODE} -q -t 1 | grep -iq "lenovo" 
                     if [ $? -eq 0 ] 
                        then wmodel=$(${SADM_DMIDECODE} -q -t 1 |grep 'Version:' |awk -F: '{print $2}')
                             echo "$wmodel"
                             return 0 
                     fi   
                     ${SADM_DMIDECODE} -q -t 1 | grep -iq "Dell" 
                     if [ $? -eq 0 ] 
                        then wmodel=$(${SADM_DMIDECODE} -q -t 1 |grep 'Product Name:' |awk -F: '{print $2}')
                             echo "$wmodel"
                             return 0 
                     fi   
             fi 
        else echo "$wmodel"
             return 0 
    fi 

    # On Aix
    if [ "$(sadm_get_ostype)" = "AIX" ] 
        then wmodel=$(uname -M | sed 's/IBM,//') 
             echo "$wmodel"
             return 0 
    fi

    # On MacOS
    if [ "$(sadm_get_ostype)" = "DARWIN" ] 
        then syspro="system_profiler SPHardwareDataType"
             wmodel=$($syspro |grep 'Ident' |awk -F: '{ print $2 }' |tr -d ' ')
             echo "$wmodel"
             return 0 
    fi 
}



# --------------------------------------------------------------------------------------------------
#                             RETURN THE SERVER SERIAL NUMBER
# --------------------------------------------------------------------------------------------------
sadm_server_serial() {
    case "$(sadm_get_ostype)" in
        "LINUX")  if [ "$(sadm_server_type)" = "V" ]                    # If Virtual Machine
                     then wserial=""                                    # VM as no serial
                     else wserial=`${SADM_DMIDECODE} |grep "Serial Number" |head -1 |awk '{print $3}'`
                          if [ "$wserial" = "Not" ] ; then wserial="" ; fi 
                          if [ -r /proc/cpuinfo ] && [ "$wserial" = "" ]                   
                             then grep -i serial /proc/cpuinfo > /dev/null 2>&1
                                  if [ $? -eq 0 ]                    
                                     then wserial="$(grep -i Serial /proc/cpuinfo |cut -d ':' -f 2)"
                                          wserial=`echo $wserial | sed -e 's/^[ \t]*//'`
                                  fi
                          fi
                          if [ "$wserial" = "" ]                   
                             then wserial=$(${SADM_DMIDECODE} |grep 'Serial Number' |cut -d':' -f2 |tail -1)
                                  wserial=$(echo "$wserial" | awk '{$1=$1;print}')
                          fi
                  fi
                  ;;
        "AIX")    wserial=$(uname -u | awk -F, '{ print $2 }')
                  ;;
        "DARWIN") wserial=$(system_profiler SPHardwareDataType |grep -i 'Serial' |awk -F: '{ print $2 }' |tr -d ' ')
                  ;;
    esac
    echo "$wserial"
}



# --------------------------------------------------------------------------------------------------
#                     RETURN THE SERVER AMOUNT OF PHYSICAL MEMORY IN MB
# --------------------------------------------------------------------------------------------------
sadm_server_memory() {
    case "$(sadm_get_ostype)" in
        "LINUX")    sadm_server_memory=`grep -i "memtotal:" /proc/meminfo | awk '{ print $2 }'`
                    sadm_server_memory=`echo "$sadm_server_memory / 1024" | $SADM_BC`
                    ;;
        "AIX")      sadm_server_memory=`bootinfo -r`
                    sadm_server_memory=`echo "${sadm_server_memory} /1024" | $SADM_BC`
                    ;;
        "DARWIN")   sadm_server_memory=`sysctl hw.memsize | awk '{ print $2 }'`
                    sadm_server_memory=`echo "${sadm_server_memory} /1048576" | $SADM_BC`
                    ;;
    esac
    echo "$sadm_server_memory"
}



# Return system Architecture string
# x86_64 | ia64 | s390x | ppc64 | ppc64le | armv7l | i386 | armv6l | i686 | aarch64
# --------------------------------------------------------------------------------------------------
sadm_server_arch() {
    case "$(sadm_get_ostype)" in
        "LINUX")    warch=$(arch)
                    ;;
        "AIX")      warch=$(uname -p)
                    ;;
        "DARWIN")   warch=$(uname -m)
                    ;;
    esac
    echo "$warch"
}



# --------------------------------------------------------------------------------------------------
#                             RETURN THE SERVER NUMBER OF PHYSICAL CPU
# --------------------------------------------------------------------------------------------------
sadm_server_nb_cpu() {
    case "$(sadm_get_ostype)" in
        "LINUX")    wnbcpu=`grep '^physical id' /proc/cpuinfo| sort -u | wc -l| tr -d ' '`
                    if [ $wnbcpu -eq 0 ] ; then wnbcpu=1 ; fi
                    ;;
        "AIX")      wnbcpu=`lsdev -C -c processor | wc -l | tr -d ' '`
                    ;;
        "DARWIN")   #syspro="system_profiler SPHardwareDataType"
                    #wnbcpu=`$syspro | grep "Number of Processors"| awk -F: '{print$2}' | tr -d ' '`
                    wnbcpu=`sysctl -n hw.ncpu`
                    ;;
    esac
    echo "$wnbcpu"
}



# --------------------------------------------------------------------------------------------------
#                             RETURN THE SERVER NUMBER OF LOGICAL CPU
# --------------------------------------------------------------------------------------------------
sadm_server_nb_logical_cpu() {
    case "$(sadm_get_ostype)" in
        "LINUX")    wlcpu=`nproc --all`
                    if [ $wlcpu -eq 0 ] ; then wlcpu=1 ; fi
                    ;;
        "AIX")      wlcpu=`lsdev -C -c processor | wc -l | tr -d ' '`
                    ;;
        "DARWIN")   wlcpu=`sysctl -n hw.logicalcpu`
                    ;;
    esac
    echo "$wlcpu"
}



# --------------------------------------------------------------------------------------------------
#                                   Return the CPU Speed in Mhz
# --------------------------------------------------------------------------------------------------
sadm_server_cpu_speed() {
    case "$(sadm_get_ostype)" in
        "LINUX")
                 if [ -f /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq ]
                    then freq=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq)
                         sadm_server_cpu_speed=`echo "$freq / 1000" | $SADM_BC `
                    else sadm_server_cpu_speed=`grep -i "cpu MHz" /proc/cpuinfo |tail -1 |awk -F: '{print $2}'`
                         sadm_server_cpu_speed=`echo "$sadm_server_cpu_speed / 1" | $SADM_BC`
                 fi
                 if [ -f /sys/devices/system/cpu/cpufreq/policy0/cpuinfo_max_freq ]
                    then freq=$(cat /sys/devices/system/cpu/cpufreq/policy0/cpuinfo_max_freq)
                         sadm_server_cpu_speed=`echo "$freq / 1000" | $SADM_BC `
                 fi 
                 ;;
        "AIX")   sadm_server_cpu_speed=`pmcycles -m | awk '{ print $5 }'`
                 ;;
        "DARWIN")   syspro="system_profiler SPHardwareDataType"
                    w=`$syspro | grep -i "Speed" |awk -F: '{print $2}'|awk '{print $1}' |tr ',' '.'`
                    sadm_server_cpu_speed=`echo "$w * 1000 / 1" | $SADM_BC`
                    ;;
    esac
    echo "$sadm_server_cpu_speed"
}



# --------------------------------------------------------------------------------------------------
#"N"" 
#    Return the Server Number of Core per Socket
#""" 
# --------------------------------------------------------------------------------------------------
sadm_server_core_per_socket() {
    case "$(sadm_get_ostype)" in
       "LINUX")     wcps=$(grep -Ei "core id|physical id" /proc/cpuinfo |tr -d "\n" |sed s/physical/\\nphysical/g |grep -v ^$ |sort |uniq |wc -l)
                    if [ "$SADM_LSCPU" != "" ]                          # If lscpu is available
                        then wcps=$($SADM_LSCPU | grep -iE "core\(s\) per socket|Core\(s\) per cluster" | cut -d ':' -f 2 | tr -d ' ')
                    fi
                    if [ $wcps -eq 0 ] ;then wcps=1 ; fi
                    ;;
        "AIX")      wcps=1
                    ;;
        "DARWIN")   #syspro="system_profiler SPHardwareDataType"
                    #wcps=`$syspro | grep -i "Number of Cores"| awk -F: '{print$2}' | tr -d ' '`
                    wcps=$(sysctl -n machdep.cpu.core_count)
                    ;;
    esac
    echo "$wcps"
}


# --------------------------------------------------------------------------------------------------
#                       RETURN THE SERVER NUMBER OF THREAD(S) PER CORE
# --------------------------------------------------------------------------------------------------
sadm_server_thread_per_core() {
    case "$(sadm_get_ostype)" in
        "LINUX")    sadm_wht=`grep -E "cpu cores|siblings|physical id" /proc/cpuinfo |xargs -n 11 echo |sort |uniq |head -1`
                    sadm_sibbling=`echo $sadm_wht | awk -F: '{ print $3 }' | awk '{ print $1 }'`
                    if [ -z "$sadm_sibbling" ] ; then sadm_sibbling=0 ; fi
                    sadm_cores=`echo $sadm_wht | awk -F: '{ print $4 }' | tr -d ' '`
                    if [ -z "$sadm_cores" ] ; then sadm_cores=0 ; fi
                    if [ "$sadm_sibbling" -gt 0 ] && [ "$sadm_cores" -gt 0 ]
                        then sadm_server_thread_per_core=`echo "$sadm_sibbling / $sadm_cores" | bc`
                        else sadm_server_thread_per_core=1
                    fi
                    if [ "$SADM_LSCPU" != "" ]
                        then wnbcpu=`$SADM_LSCPU | grep -i '^thread' | cut -d ':' -f 2 | tr -d ' '`
                    fi
                    ;;
        "AIX")      sadm_server_thread_per_core=1
                    ;;
        "DARWIN")   wlcpu=`sysctl -n hw.logicalcpu`
                    wnbcpu=`sysctl -n hw.ncpu`
                    sadm_server_thread_per_core=`echo "$wlcpu / $wnbcpu" | $SADM_BC | tr -d ' '`
                    #sadm_server_thread_per_core=`sysctl -n machdep.cpu.thread_count`
                    ;;
    esac
    echo "$sadm_server_thread_per_core"
}

# --------------------------------------------------------------------------------------------------
#                             RETURN THE SERVER NUMBER OF CPU SOCKET
# --------------------------------------------------------------------------------------------------
sadm_server_nb_socket() {
    case "$(sadm_get_ostype)" in
       "LINUX")     wns=`cat /proc/cpuinfo | grep "physical id" | sort | uniq | wc -l`
                    if [ "$SADM_LSCPU" != "" ]
                        then wns=`$SADM_LSCPU | grep -i '^Socket(s)' | cut -d ':' -f 2 | tr -d ' '`
                             if [ "$wns" == "-" ] ; then wns=1 ; fi
                    fi
                    ;;
        "AIX")      wns=`lscfg -vpl sysplanar0 | grep WAY | wc -l | tr -d ' '`
                    ;;
        "DARWIN")   wns=1
                    ;;
    esac
    if [ "$wns" -eq 0 ] ; then wns=1 ; fi
    echo "$wns"
}


# --------------------------------------------------------------------------------------------------
#                     Return 32 or 64 Bits Depending of CPU Hardware Capability
# --------------------------------------------------------------------------------------------------
sadm_server_hardware_bitmode() {
    case "$(sadm_get_ostype)" in
        "LINUX")   sadm_server_hardware_bitmode=`grep -o -w 'lm' /proc/cpuinfo | sort -u`
                   if [ "$sadm_server_hardware_bitmode" = "lm" ]
                       then sadm_server_hardware_bitmode=64
                       else sadm_server_hardware_bitmode=32
                   fi
                   if [ "SADM_LSCPU" != "" ] 
                      then $SADM_LSCPU | grep -i "cpu op-mode(s):" | grep -q 64
                           if [ $? -eq 0 ] ; then sadm_server_hardware_bitmode=64 ; fi
                   fi
                   ;;
        "AIX")     sadm_server_hardware_bitmode=`bootinfo -y`
                   ;;
        "DARWIN")  sadm_server_hardware_bitmode=64
                   ;;
    esac
    echo "$sadm_server_hardware_bitmode"
}


# --------------------------------------------------------------------------------------------------
#                     Return if running 32 or 64 Bits Kernel version
# --------------------------------------------------------------------------------------------------
sadm_get_kernel_bitmode() {
    case "$(sadm_get_ostype)" in
        "LINUX")   wkernel_bitmode=`getconf LONG_BIT`
                   ;;
        "AIX")     wkernel_bitmode=`getconf KERNEL_BITMODE`
                   ;;
        "DARWIN")  wkernel_bitmode=`getconf LONG_BIT`
                   ;;
    esac
    echo "$wkernel_bitmode"
}



# --------------------------------------------------------------------------------------------------
#                                 RETURN KERNEL RUNNING VERSION
# --------------------------------------------------------------------------------------------------
sadm_get_kernel_version() {
    case "$(sadm_get_ostype)" in
        "LINUX")    #wkernel_version=`uname -r | cut -d. -f1-3`
                    wkernel_version=`uname -r`
                    ;;
        "AIX")      wkernel_version=`uname -r`
                    ;;
        "DARWIN")   wkernel_version=`uname -r`
                    ;;
        *)          wkernel_version=`uname -r`
                    ;;
    esac
    echo "$wkernel_version"
}



# --------------------------------------------------------------------------------------------------
#    FUNCTION RETURN A STRING CONTAINING DISKS NAMES AND CAPACITY (MB) OF EACH DISKS
#
#    Example :  sda|65536,sdb|17408,sdc|17408,sdd|104
#        EACH DISK NAME IS FOLLOWED BY THE DISK CAPACITY IN MB,  SEPERATED BY A ":"
#        IF THEY ARE MULTIPLE DISKS ON THE SERVER EACH DISK INFO IS SEPARATED BY A ";"
# --------------------------------------------------------------------------------------------------
sadm_server_disks() {
    index=0 ; output_line=""                                            # Init Variables

    case "$(sadm_get_ostype)" in
        "LINUX") STMP="/tmp/sadm_server_disk_$$.txt"                    # Name TMP Working file
                 $LSBLK -dn -o NAME,SIZE | grep -vi 'zram'  >$STMP      # disk name, size, noheading
                 while read xline                                       # Read Each disks line
                    do
                    if [ "$index" -ne 0 ] ;then output_line="${output_line}," ; fi 
                    dname=$(echo "$xline" | awk '{print $1}' | xargs)   # Del Leading/Trailing space
                    dsize=$(echo "$xline" | awk '{print $2}' | xargs)   # Disk Size
                    output_line="${output_line}${dname}|${dsize}"       # Combine Disk Name & Size
                    ((index++))                                         # Increment Index by 1
                    done < $STMP
                 rm -f $STMP> /dev/null 2>&1                            # Remove Temp File
                 ;;

        "AIX")   for wdisk in $(find /dev -name "hdisk*")
                     do
                     if [ "$index" -ne 0 ] ; then output_line="${output_line}," ; fi
                     sadm_dname=$(basename $wdisk)
                     sadm_dsize=$(getconf DISK_SIZE ${wdisk})
                     output_line="${output_line}${sadm_dname}|${sadm_dsize}"
                     index=`expr $index + 1`
                     done
                 ;;
    esac
    echo "$output_line"
}




# --------------------------------------------------------------------------------------------------
#       Return  String containing all VG names, VG capacity and VG Free Spaces in (MB)
# --------------------------------------------------------------------------------------------------
#    Example :  datavg:16373:10250:6123;datavg_sdb:16373:4444:11929;rootvg:57088:49859:7229
#               Each VG name is followed by the VGSize, VGUsed and VGFree space in MB
#               If they are multiple disks on the server each disk info is separated by a ";"
# --------------------------------------------------------------------------------------------------
sadm_server_vg() {
    index=0 ; sadm_server_vg=""                                         # Init Variables at Start
    rm -f $SADM_TMP_DIR/sadm_vg_$$ > /dev/null 2>&1                          # Del TMP file - Make sure
    case "$(sadm_get_ostype)" in
        "LINUX") ${SADM_WHICH} vgs >/dev/null 2>&1
                 if [ $? -eq 0 ]
                    then vgs --noheadings --unit g -o vg_name,vg_size,vg_free | tr -d '<' >$SADM_TMP_DIR/sadm_vg_$$ 2>/dev/null
                         while read sadm_wvg                                                 # Read VG one per line
                            do
                            if [ "$index" -ne 0 ]                                 # Don't add ; for 1st VG
                                then sadm_server_vg="${sadm_server_vg},"          # For others VG add ";"
                            fi
                            sadm_vg_name=`echo ${sadm_wvg} | awk '{ print $1 }'`  # Save VG Name
                            sadm_vg_size=`echo ${sadm_wvg} | awk '{ print $2 }'`  # Get VGSize from vgs output

                            if $(echo $sadm_vg_size |grep -i 'g' >/dev/null 2>&1) # If Size Specified in GB
                                then sadm_vg_size=`echo $sadm_vg_size | sed 's/g//' |sed 's/G//'`        # Get rid of "g" in size
                                     sadm_vg_size=`echo "($sadm_vg_size * 1024) / 1" | $SADM_BC` # Convert in MB
                                else sadm_vg_size=`echo $sadm_vg_size | sed 's/m//'`        # Get rid of "m" in size
                                     sadm_vg_size=`echo "$sadm_vg_size / 1" | $SADM_BC`     # Get rid of decimal
                            fi

                            sadm_vg_free=`echo ${sadm_wvg} | awk '{ print $3 }'`  # Get VGFree from vgs ouput
                            if $(echo $sadm_vg_free |grep -i 'g' >/dev/null 2>&1) # If Size Specified in GB
                                then sadm_vg_free=`echo $sadm_vg_free | sed 's/g//' |sed 's/G//'|sed 's/M//'`        # Get rid of "g" in size
                                     sadm_vg_free=`echo "($sadm_vg_free * 1024) / 1" | $SADM_BC`  # Convert in MB
                                else sadm_vg_free=`echo $sadm_vg_free | sed 's/m//' |sed 's/M//'`        # Get rid of "m" in size
                                     sadm_vg_free=`echo "$sadm_vg_free / 1" | $SADM_BC`     # Get rid of decimal
                            fi

                            sadm_vg_used=`expr ${sadm_vg_size} - ${sadm_vg_free}` # Calculate VG Used MB
                            sadm_server_vg="${sadm_server_vg}${sadm_vg_name}|${sadm_vg_size}|${sadm_vg_used}|${sadm_vg_free}"
                            index=`expr $index + 1`                               # Increment Index by 1
                            done < $SADM_TMP_DIR/sadm_vg_$$                       # Read VG From Generated File
                 fi
                 ;;
        "AIX")   lsvg > $SADM_TMP_DIR/sadm_vg_$$
                 while read sadm_wvg
                    do
                    if [ "$index" -ne 0 ] ; then sadm_server_vg="${sadm_server_vg}," ;fi
                    sadm_vg_name="$sadm_wvg"
                    sadm_vg_size=`lsvg $sadm_wvg |grep 'TOTAL PPs:' |awk -F: '{print $3}' |awk -F"(" '{print $2}'|awk '{print $1}'`
                    sadm_vg_free=`lsvg $sadm_wvg |grep 'FREE PPs:'  |awk -F: '{print $3}' |awk -F"(" '{print $2}'|awk '{print $1}'`
                    sadm_vg_used=`lsvg $sadm_wvg |grep 'USED PPs:'  |awk -F: '{print $3}' |awk -F"(" '{print $2}'|awk '{print $1}'`
                    sadm_server_vg="${sadm_server_vg}${sadm_vg_name}|${sadm_vg_size}|${sadm_vg_used}|${sadm_vg_free}"
                    index=`expr $index + 1`                                         # Increment Index by 1
                    done < $SADM_TMP_DIR/sadm_vg_$$
                ;;
    esac

    rm -f $SADM_TMP_DIR/sadm_vg_$$ > /dev/null 2>&1                          # Remove TMP VG File Output
    echo "$sadm_server_vg"                                              # Return VGInfo to caller
}



#===================================================================================================
#                  Run the script received as parameter (Return 0=Success 1= Error)
#===================================================================================================
sadm_exec_script()
{
    RC=0                                                                # Set Error Flag at OFF
    SCRIPT="$*"                                                         # Gather all arguments
    SCMD="${SADM_BIN_DIR}/${SCRIPT}"                                    # Script full path name
    FLOG=$(echo $SCRIPT | awk -F\. '{print $1}')                        # Log name without extension
    SLOG="${SADM_LOG_DIR}/${SADM_HOSTNAME}_${FLOG}.log"                 # Log Name full path
    if [ ! -x $SCMD ]                                                   # Script not executable
        then sadm_write_err "[ ERROR ] Script $SCMD not executable or doesn't exist."
             RC=1                                                       # Raise Error Flag 
        else sadm_write_log "Running $SCMD ..."                         # Show Running Script Name
             $SCMD >/dev/null 2>&1                                      # Run the Script
             if [ $? -ne 0 ]                                            # If Error was encounter
                then sadm_write_err "[ WARNING ] Encounter while running $SCRIPT"   
                     sadm_write_err "For detail consult the log ($SLOG)" # Log for more detail
                else sadm_write_log "[ SUCCESS ] Running $SCMD"         # Advise user it's OK
             fi
    fi    
    return $RC
}



# --------------------------------------------------------------------------------------------------
#            LOAD SADMIN CONFIGURATION FILE AND SET GLOBAL VARIABLES ACCORDINGLY
#
# sed -i 's/\s*#.*$//' filename.txt
# sed -E 's/[[:space:]]*#.*$//; s/[[:space:]]+$//' $SADMIN/cfg/sadmin.cfg | grep -v "^$" > output.txt
#
# --------------------------------------------------------------------------------------------------
sadm_load_config_file() {

    if [ "$LIB_DEBUG" -gt 4 ] ; then printf "\nIn 'sadm_load_config_file'." ; fi

    # SADMIN Configuration file '$SADMIN/cfg/sadmin.cfg' MUST be present.
    # If not, then create one from the template '$SADMIN/cfg/.sadmin.cfg'.
    if [ ! -r "$SADM_CFG_FILE" ]                                        # Can't read sadmin.cfg
        then if [ ! -r "$SADM_CFG_HIDDEN" ]                             # Initial Cfg file not exist
                then echo "****************************************************************"
                     echo "SADMIN configuration file $SADM_CFG_FILE doesn't exist."
                     echo "Even the config template file '$SADM_CFG_HIDDEN' can't be found."
                     echo "Copy '$SADM_CFG_HIDDEN' from other system to this one."
                     echo "Job aborted."
                     echo "****************************************************************"
                     sadm_stop 1
                     exit 1
                else echo "****************************************************************"
                     echo "SADMIN configuration file $SADM_CFG_FILE doesn't exist."
                     echo "I'm recreating it from the template '$SADM_CFG_HIDDEN'."
                     echo "cp $SADM_CFG_HIDDEN $SADM_CFG_FILE" 
                     cp $SADM_CFG_HIDDEN $SADM_CFG_FILE 
                     echo "****************************************************************"
             fi
    fi


    # Loop for reading the sadmin configuration file
    while read wline
        do
        if [ "${wline:0:1}" = "#" ] || [ ${#wline} -eq 0 ]              # Skip comment & blank lines
            then continue
            else KEY=$(echo ${wline}   | cut -d " " -f1)
                 VALUE=$(echo ${wline} | cut -d= -f2 |tr -d ' ')
        fi 
        #
        case $KEY in
            "SADM_MAIL_ADDR")               SADM_MAIL_ADDR=$VALUE
                                            ;;
            "SADM_CFG_VERSION")             SADM_CFG_VERSION=$VALUE
                                            ;;
            "SADM_CIE_NAME")                SADM_CIE_NAME=$VALUE
                                            ;;
            "SADM_ALERT_TYPE")              SADM_ALERT_TYPE=$VALUE
                                            ;;
            "SADM_ALERT_GROUP")             SADM_ALERT_GROUP=$VALUE     # Err Grp in alert_group.cfg
                                            ;;
            "SADM_WARNING_GROUP")           SADM_WARNING_GROUP=$VALUE   # Warning (alert_group.cfg)
                                            ;;
            "SADM_INFO_GROUP")              SADM_INFO_GROUP=$VALUE      # Info Grp (alert_group.cfg)
                                            ;;
            "SADM_ALERT_TTL")               SADM_ALERT_TTL=$VALUE       # ALert valid time in seconds
                                            ;;
            "SADM_TEXTBELT_KEY")            SADM_TEXTBELT_KEY=$VALUE
                                            ;;
            "SADM_TEXTBELT_URL")            SADM_TEXTBELT_URL=$VALUE
                                            ;;
            "SADM_NTFY_EMAIL")              SADM_NTFY_EMAIL=$VALUE
                                            ;;
            "SADM_NTFY_PWD")                SADM_NTFY_PWD=$VALUE
                                            ;;
            "SADM_NTFY_TOKEN")              SADM_NTFY_TOKEN=$VALUE
                                            ;;
            "SADM_NTFY_TOPIC")              SADM_NTFY_TOPIC=$VALUE
                                            ;;
            "SADM_NTFY_URL")                SADM_NTFY_URL=$VALUE
                                            ;;
            "SADM_NTFY_USER")               SADM_NTFY_USER=$VALUE
                                            ;;
            "SADM_SERVER")                  SADM_SERVER=$VALUE
                                            ;;
            "SADM_HOST_TYPE")               SADM_HOST_TYPE=$(sadm_toupper "$VALUE")
                                            ;;
            "SADM_DOMAIN")                  SADM_DOMAIN=$VALUE
                                            ;;
            "SADM_USER")                    SADM_USER=$VALUE
                                            ;;
            "SADM_GROUP")                   SADM_GROUP=$VALUE
                                            ;;            
            "SADM_PWD_RANDOM" )             SADM_PWD_RANDOM=$(sadm_toupper "$VALUE")
                                            ;; 
            "SADM_WWW_USER")                SADM_WWW_USER=$VALUE
                                            ;;
            "SADM_WWW_GROUP")               SADM_WWW_GROUP=$VALUE
                                            ;;
            "SADM_MAX_LOGLINE")             SADM_MAX_LOGLINE=$VALUE
                                            ;;
            "SADM_MAX_RCHLINE")             SADM_MAX_RCHLINE=$VALUE
                                            ;;
            "SADM_NMON_KEEPDAYS")           SADM_NMON_KEEPDAYS=$VALUE
                                            ;;
            "SADM_RCH_KEEPDAYS")            SADM_RCH_KEEPDAYS=$VALUE
                                            ;;
            "SADM_LOG_KEEPDAYS")            SADM_LOG_KEEPDAYS=$VALUE
                                            ;;
            "SADM_DBNAME")                  SADM_DBNAME=$VALUE
                                            ;;
            "SADM_DBHOST")                  SADM_DBHOST=$VALUE
                                            ;;
            "SADM_DBPORT")                  SADM_DBPORT=$VALUE
                                            ;;
            "SADM_RW_DBUSER")               SADM_RW_DBUSER=$VALUE
                                            ;;
            "SADM_RW_DBPWD")                SADM_RW_DBPWD=$VALUE
                                            ;;
            "SADM_RO_DBUSER")               SADM_RO_DBUSER=$VALUE
                                            ;;
            "SADM_RO_DBPWD")                SADM_RO_DBPWD=$VALUE
                                            ;;
            "SADM_SSH_PORT")                SADM_SSH_PORT=$VALUE
                                            ;;

            # Load Backup Data from sadmin.cfg file into global variables
            "SADM_BACKUP_NFS_SERVER")       SADM_BACKUP_NFS_SERVER=$VALUE
                                            ;;
            "SADM_BACKUP_NFS_SERVER_VER")   SADM_BACKUP_NFS_SERVER_VER=$VALUE
                                            ;;
            "SADM_BACKUP_NFS_MOUNT_POINT")  SADM_BACKUP_NFS_MOUNT_POINT=$VALUE
                                            ;;
            "SADM_BACKUP_INTERVAL")         SADM_BACKUP_INTERVAL=$VALUE
                                            ;;
            "SADM_DAILY_BACKUP_TO_KEEP")    SADM_DAILY_BACKUP_TO_KEEP=$VALUE
                                            ;;
            "SADM_WEEKLY_BACKUP_TO_KEEP")   SADM_WEEKLY_BACKUP_TO_KEEP=$VALUE
                                            ;;
            "SADM_MONTHLY_BACKUP_TO_KEEP")  SADM_MONTHLY_BACKUP_TO_KEEP=$VALUE
                                            ;;
            "SADM_YEARLY_BACKUP_TO_KEEP")   SADM_YEARLY_BACKUP_TO_KEEP=$VALUE
                                            ;;
            "SADM_WEEKLY_BACKUP_DAY")       SADM_WEEKLY_BACKUP_DAY=$VALUE
                                            ;;
            "SADM_MONTHLY_BACKUP_DATE")     SADM_MONTHLY_BACKUP_DATE=$VALUE
                                            ;;
            "SADM_YEARLY_BACKUP_MONTH")     SADM_YEARLY_BACKUP_MONTH=$VALUE
                                            ;;
            "SADM_YEARLY_BACKUP_DATE")      SADM_YEARLY_BACKUP_DATE=$VALUE
                                            ;;
            "SADM_BACKUP_DIF")              SADM_BACKUP_DIF=$VALUE
                                            ;;
            "SADM_BACKUP_DAY2RUN")          SADM_BACKUP_DAY2RUN=$VALUE 
                                            ;;  
            "SADM_BACKUP_BATCH_MODE")       SADM_BACKUP_BATCH_MODE=$VALUE
                                            ;; 
            "SADM_BACKUP_BATCH_START_TIME") SADM_BACKUP_BATCH_START_TIME=$VALUE
                                            ;; 
            "SADM_BACKUP_BATCH_CONCURRENT") SADM_BACKUP_BATCH_CONCURRENT=$VALUE
                                            ;; 
            "SADM_BACKUP_BATCH_DAY2RUN")    SADM_BACKUP_BATCH_DAY2RUN=$VALUE
                                            ;; 
            "SADM_BACKUP_BATCH_MTH2RUN")    SADM_BACKUP_BATCH_MTH2RUN=$VALUE
                                            ;; 
            "SADM_BACKUP_BATCH_DATE2RUN")   SADM_BACKUP_BATCH_DATE2RUN=$VALUE
                                            ;; 
            "SADM_BACKUP_FILE_CHANGE_ERROR") SADM_BACKUP_FILE_CHANGE_ERROR=$VALUE
                                            ;;
            "SADM_BACKUP_TOP10_MIN_SIZE")   SADM_BACKUP_TOP10_MIN_SIZE=$VALUE     
                                            ;; 

            # ReaR Backup Data from sadmin.cfg file into global variables
            "SADM_REAR_NFS_SERVER")         SADM_REAR_NFS_SERVER=$VALUE
                                            ;;
            "SADM_REAR_NFS_SERVER_VER")     SADM_REAR_NFS_SERVER_VER=$VALUE
                                            ;;
            "SADM_REAR_NFS_MOUNT_POINT")    SADM_REAR_NFS_MOUNT_POINT=$VALUE
                                            ;;
            "SADM_REAR_BACKUP_TO_KEEP")     SADM_REAR_BACKUP_TO_KEEP=$VALUE
                                            ;;
            "SADM_REAR_BACKUP_DIF")         SADM_REAR_BACKUP_DIF=$VALUE
                                            ;;
            "SADM_REAR_BACKUP_INTERVAL")    SADM_REAR_BACKUP_INTERVAL=$VALUE
                                            ;;
            "SADM_REAR_BACKUP_SCRIPT")      SADM_REAR_BACKUP_SCRIPT=$VALUE
                                            ;;
            "SADM_REAR_DEL_FAILED_BACKUP")  SADM_REAR_DEL_FAILED_BACKUP=$(sadm_toupper "$VALUE")
                                            ;;
            "SADM_NETWORK1")                SADM_NETWORK1=$VALUE
                                            ;;
            "SADM_NETWORK2")                SADM_NETWORK2=$VALUE
                                            ;;
            "SADM_NETWORK3")                SADM_NETWORK3=$VALUE
                                            ;;
            "SADM_NETWORK4")                SADM_NETWORK4=$VALUE
                                            ;;
            "SADM_NETWORK5")                SADM_NETWORK5=$VALUE
                                            ;;
            "SADM_MONITOR_UPDATE_INTERVAL") SADM_MONITOR_UPDATE_INTERVAL=$VALUE
                                            ;;
            "SADM_MONITOR_RECENT_COUNT")    SADM_MONITOR_RECENT_COUNT=$VALUE
                                            ;;
            "SADM_MONITOR_RECENT_EXCLUDE")  SADM_MONITOR_RECENT_EXCLUDE=$VALUE
                                            ;;
            "SADM_PID_TIMEOUT")             SADM_PID_TIMEOUT=$VALUE
                                            ;;
            "SADM_LOCK_TIMEOUT")            SADM_LOCK_TIMEOUT=$VALUE
                                            ;;
            "SADM_SMTP_SERVER")             SADM_SMTP_SERVER=$VALUE
                                            ;;
            "SADM_SMTP_PORT")               SADM_SMTP_PORT=$VALUE
                                            ;;
            "SADM_SMTP_SENDER")             SADM_SMTP_SENDER=$VALUE
                                            ;;
            "SADM_EMAIL_STARTUP")           SADM_EMAIL_STARTUP=$VALUE     
                                            ;;
            "SADM_EMAIL_SHUTDOWN")          SADM_EMAIL_SHUTDOWN=$VALUE     
                                            ;;
            "SADM_VM_EXPORT_NFS_SERVER" )   SADM_VM_EXPORT_NFS_SERVER=$VALUE
                                            ;; 
            "SADM_VM_EXPORT_NFS_SERVER_VER" ) SADM_VM_EXPORT_NFS_SERVER_VER=$VALUE
                                            ;; 
            "SADM_VM_EXPORT_MOUNT_POINT" )  SADM_VM_EXPORT_MOUNT_POINT=$VALUE
                                            ;; 
            "SADM_VM_EXPORT_TO_KEEP" )      SADM_VM_EXPORT_TO_KEEP=$VALUE
                                            ;;
            "SADM_VM_EXPORT_INTERVAL" )     SADM_VM_EXPORT_INTERVAL=$VALUE
                                            ;; 
            "SADM_VM_EXPORT_ALERT" )        SADM_VM_EXPORT_ALERT=$(sadm_toupper "$VALUE")
                                            ;; 
            "SADM_VM_USER" )                SADM_VM_USER=$VALUE
                                            ;; 
            "SADM_VM_STOP_TIMEOUT" )        SADM_VM_STOP_TIMEOUT=$VALUE
                                            ;; 
            "SADM_VM_START_INTERVAL" )      SADM_VM_START_INTERVAL=$VALUE
                                            ;; 
            "SADM_VM_EXPORT_DIF" )          SADM_VM_EXPORT_DIF=$VALUE
                                            ;; 
            "SADM_VM_EXPORT_SCRIPT")        SADM_VM_EXPORT_SCRIPT=$VALUE
                                            ;;
            "SADM_DAYS_HISTORY" )           SADM_DAYS_HISTORY=$VALUE
                                            ;; 
            "SADM_MAX_ARC_LINE" )           SADM_MAX_ARC_LINE=$VALUE
                                            ;; 
            "SADM_OSUPDATE_INTERVAL" )      SADM_OSUPDATE_INTERVAL=$VALUE
                                            ;; 
            "SADM_OSUPDATE_SCRIPT" )        SADM_OSUPDATE_SCRIPT=$VALUE
                                            ;; 
            "SADM_OSUPDATE_AUTOREMOVE" )    SADM_OSUPDATE_AUTOREMOVE=$(sadm_toupper "$VALUE")
                                            ;; 
            "SADM_OSUPDATE_FLATPAK" )       SADM_OSUPDATE_FLATPAK=$(sadm_toupper "$VALUE")
                                            ;; 
            "SADM_OSUPDATE_SNAP" )          SADM_OSUPDATE_SNAP=$(sadm_toupper "$VALUE")
                                            ;; 
            "SADM_OSUPDATE_REBOOT_NEEDED" ) SADM_OSUPDATE_REBOOT_NEEDED=$(sadm_toupper "$VALUE")
                                            ;;
            "SADM_OSUPDATE_REBOOT_TIME" )   SADM_OSUPDATE_REBOOT_TIME=$VALUE
                                            ;;
            "SADM_OSUPDATE_LOCK" )          SADM_OSUPDATE_LOCK=$(sadm_toupper "$VALUE") 
                                            ;;

        esac
        done < "$SADM_CFG_FILE"



# Get Read/Write and Read/Only Database User Password from pasword file (Only on SADMIN Server)
    SADM_RW_DBPWD=""                                                    # Default Write Pwd is Blank
    SADM_RO_DBPWD=""                                                    # Default ReadOnly Pwd Blank
    if [[ -r "$DBPASSFILE" ]]                                           # If .dbpass readable
        then SADM_RW_DBPWD=$(grep "^${SADM_RW_DBUSER}," "$DBPASSFILE" |awk -F, '{ print $2 }') 
             SADM_RO_DBPWD=$(grep "^${SADM_RO_DBUSER}," "$DBPASSFILE" |awk -F, '{ print $2 }') 
    fi 

    # If we are on a sadmin client delete plain text email pwd file, if present.
    # On SADMIN Server recreate encrypted email pwd file from plaintext file.
    if [[ "$SADM_HOST_TYPE" == "S" ]] && [[ -r "$GMPW_FILE_TXT" ]]      # Admin Server & Pwd txtfile
       then base64 $GMPW_FILE_TXT >$GMPW_FILE_B64                       # Recreate encrypt pwd file
            if [[ $(id -u) -eq 0 ]]
               then chmod 0664 $GMPW_FILE_B64 >/dev/null 2>&1
                    chmod 0644 $GMPW_FILE_TXT >/dev/null 2>&1
                    chown ${SADM_USER}:${SADM_GROUP} $GMPW_FILE_B64 >/dev/null 2>&1
                    chown ${SADM_USER}:${SADM_GROUP} $GMPW_FILE_TXT >/dev/null 2>&1
            fi
       else # No Text Pwd on Client, except on development system.
            if [[ "$SADM_DEV_HOST" != "$SADM_HOSTNAME" ]] ;then rm -f $GMPW_FILE_TXT >>/dev/null ;fi
    fi

    # Set Email Account password from encrypted email account password file.
    SADM_GMPW=""
    if [ -r "$GMPW_FILE_B64" ] 
        then SADM_GMPW=$(base64 -d "$GMPW_FILE_B64")                    # Decrypt GM Password
             if [ $(id -u) -eq 0 ]
                then chmod 0664 "$GMPW_FILE_B64" >/dev/null 2>&1
                     chown "${SADM_USER}:${SADM_GROUP}" "$GMPW_FILE_B64" >/dev/null 2>&1
             fi 
    fi

    return 0
}



# --------------------------------------------------------------------------------------------------
# Setup SADMIN directories structure and permissions
# --------------------------------------------------------------------------------------------------
sadm_freshen_directories_structure() {

    # On MacOS this path is needed to perform NFS Backup (It doesn't exist by default on Mac)
    if [ "$SADM_OS_TYPE" = "DARWIN" ] && [ ! -d "/tmp/nfs2" ]           # NFS Mount Point not exist
        then mkdir -p -m 755 /tmp/nfs2                                  # Create NFS mount point
    fi

    if [ "$(id -u)" -eq 0 ]
       then chmod 0775 $SADMIN > /dev/null 2>&1 
            chown ${SADM_USER}:${SADM_GROUP} $SADMIN > /dev/null 2>&1
    fi 

    # $SADMIN directories creation (If do not exist and ignore error)
    mkdir -p ${SADMIN}/{bin,lib,cfg,sys,doc,pkg,setup,dat,usr,log,www,tmp} > /dev/null 2>&1

    # $SADMIN/dat directories creation (If do not exist and ignore error)
    mkdir -p ${SADM_DAT_DIR}/{dr,dbb,net,nmon,rch,rpt} > /dev/null 2>&1

    # $SADMIN/usr directories creation (If do not exist and ignore error)
    mkdir -p ${SADM_USR_DIR}/{bin,cfg,doc,lib,mon} > /dev/null 2>&1

    # $SADMIN/www directories creation (If do not exist and ignore error)
    mkdir -p ${SADM_WWW_DIR}/{dat/archive,crud,css,dat,doc,images,js,lib,rrd,tmp,view} >/dev/null 2>&1

    if [ "$(id -u)" -eq 0 ]
        then chmod 0775 $SADM_LIB_DIR       ; chown ${SADM_USER}:${SADM_GROUP} $SADM_LIB_DIR
             chmod 0775 $SADM_BIN_DIR       ; chown ${SADM_USER}:${SADM_GROUP} $SADM_BIN_DIR
             chmod 0775 $SADM_CFG_DIR       ; chown ${SADM_USER}:${SADM_GROUP} $SADM_CFG_DIR
             chmod 0775 $SADM_SYS_DIR       ; chown ${SADM_USER}:${SADM_GROUP} $SADM_SYS_DIR
             chmod 0775 $SADM_DOC_DIR       ; chown ${SADM_USER}:${SADM_GROUP} $SADM_DOC_DIR
             chmod 0775 $SADM_PKG_DIR       ; chown ${SADM_USER}:${SADM_GROUP} $SADM_PKG_DIR
             chmod 1777 $SADM_TMP_DIR       ; chown ${SADM_USER}:${SADM_GROUP} $SADM_TMP_DIR
             chmod 0775 $SADM_SETUP_DIR     ; chown ${SADM_USER}:${SADM_GROUP} $SADM_SETUP_DIR
             chmod 0775 $SADM_DAT_DIR       ; chown ${SADM_USER}:${SADM_GROUP} $SADM_DAT_DIR
             chmod 0775 $SADM_LOG_DIR       ; chown ${SADM_USER}:${SADM_GROUP} $SADM_LOG_DIR
             chmod 0775 $SADM_NMON_DIR      ; chown ${SADM_USER}:${SADM_GROUP} $SADM_NMON_DIR
             chmod 0775 $SADM_DR_DIR        ; chown ${SADM_USER}:${SADM_GROUP} $SADM_DR_DIR
             chmod 0775 $SADM_RPT_DIR       ; chown ${SADM_USER}:${SADM_GROUP} $SADM_RPT_DIR
             chmod 0775 $SADM_RCH_DIR       ; chown ${SADM_USER}:${SADM_GROUP} $SADM_RCH_DIR
             chmod 0775 $SADM_USR_DIR       ; chown ${SADM_USER}:${SADM_GROUP} $SADM_USR_DIR
             chmod 0775 $SADM_UBIN_DIR      ; chown ${SADM_USER}:${SADM_GROUP} $SADM_UBIN_DIR
             chmod 0775 $SADM_UCFG_DIR      ; chown ${SADM_USER}:${SADM_GROUP} $SADM_UCFG_DIR
             chmod 0775 $SADM_ULIB_DIR      ; chown ${SADM_USER}:${SADM_GROUP} $SADM_ULIB_DIR
             chmod 0775 $SADM_UDOC_DIR      ; chown ${SADM_USER}:${SADM_GROUP} $SADM_UDOC_DIR
             chmod 0775 $SADM_UMON_DIR      ; chown ${SADM_USER}:${SADM_GROUP} $SADM_UMON_DIR
             chmod 0775 $SADM_NET_DIR       ; chown ${SADM_USER}:${SADM_GROUP} $SADM_NET_DIR
             chmod 0775 $SADM_DBB_DIR       ; chown ${SADM_USER}:${SADM_GROUP} $SADM_DBB_DIR
    fi 

    # If on the SADMIN server
    if [ "$SADM_HOST_TYPE" = "S" ] &&  [ "$(id -u)" -eq 0 ]
        then chmod 0775 $SADM_WWW_DIR      ; chown ${SADM_WWW_USER}:${SADM_GROUP} $SADM_WWW_DIR 
             chmod 0775 $SADM_WWW_DAT_DIR  ; chown ${SADM_WWW_USER}:${SADM_GROUP} $SADM_WWW_DAT_DIR 
             chmod 0775 $SADM_WWW_ARC_DIR  ; chown ${SADM_WWW_USER}:${SADM_GROUP} $SADM_WWW_ARC_DIR 
             chmod 0775 $SADM_WWW_DOC_DIR  ; chown ${SADM_WWW_USER}:${SADM_GROUP} $SADM_WWW_DOC_DIR 
             chmod 0775 $SADM_WWW_LIB_DIR  ; chown ${SADM_WWW_USER}:${SADM_GROUP} $SADM_WWW_LIB_DIR 
             chmod 0775 $SADM_WWW_IMG_DIR  ; chown ${SADM_WWW_USER}:${SADM_GROUP} $SADM_WWW_IMG_DIR 
             chmod 1777 $SADM_WWW_TMP_DIR  ; chown ${SADM_WWW_USER}:${SADM_GROUP} $SADM_WWW_TMP_DIR 
             chmod 1777 $SADM_WWW_PERF_DIR ; chown ${SADM_WWW_USER}:${SADM_GROUP} $SADM_WWW_PERF_DIR
             chmod 0775 $SADM_WWW_CRUD_DIR ; chown ${SADM_WWW_USER}:${SADM_GROUP} $SADM_WWW_CRUD_DIR
             chmod 0775 $SADM_WWW_CSS_DIR  ; chown ${SADM_WWW_USER}:${SADM_GROUP} $SADM_WWW_CSS_DIR
             chmod 0775 $SADM_WWW_VIEW_DIR ; chown ${SADM_WWW_USER}:${SADM_GROUP} $SADM_WWW_VIEW_DIR
             chmod 0775 $SADM_WWW_RRD_DIR  ; chown ${SADM_WWW_USER}:${SADM_GROUP} $SADM_WWW_RRD_DIR
    fi
    return 0 
}

# --------------------------------------------------------------------------------------------------
# Make sure standard log, error log and rch file are ok for operations.
# --------------------------------------------------------------------------------------------------
make_log_ready() {

    # Validate Log Type '$SADM_LOG_TYPE' & make sure it's in upper case for later use.
    case "$SADM_LOG_TYPE" in                                            # Test for valid Log Type
            l|L|b|B|s|S)                                                # Various log type validation
                SADM_LOG_TYPE=$(sadm_toupper "$SADM_LOG_TYPE")          # Make sure in Uppercase 
                ;;
            *)  SADM_LOG_TYPE="B"                                       # Default Both Screen & Log
                printf "\n[ WARNING ] Invalid log type '$SADM_LOG_TYPE' specified in script."              
                printf "\n            Valid log type are: [S]screen, [L]og and [B]oth."
                printf "\n            Defaulting log type to [B]oth."
                ;;
    esac

    # If user don't want to append to existing log, removed them. 
    if [[ "$SADM_LOG_APPEND" == "N" ]] ; then rm -f "$SADM_LOG" "$SADM_ELOG" >/dev/null 2>&1 ; fi 

    # Makse sure log, elog and rch exist
    [[ ! -f "$SADM_RCH_FILE" ]] && touch "$SADM_RCH_FILE"            # Create RCH  If not exist
    [[ ! -f "$SADM_LOG" ]]      && touch "$SADM_LOG"                 # Create LOG  If not exist
    [[ ! -f "$SADM_ELOG" ]]     && touch "$SADM_ELOG"                # Create ELOG If not exist

    # Will work when running with root, otherwise don't report error.
    chmod 664 "$SADM_LOG" "$SADM_ELOG" "$SADM_RCH_FILE" >/dev/null 2>&1 # Logs & RCH Permission 
    chown "${SADM_USER}:${SADM_GROUP}"  "$SADM_LOG" "$SADM_ELOG" "$SADM_RCH_FILE" >/dev/null 2>&1 

    # Check if the log and the error log are writable.
    if [ ! -w "$SADM_LOG" ] || [ ! -w "$SADM_ELOG" ]                    # If can't write to log/elog
       then printf "\n[ ERROR] User '$SADM_USERNAME' don't have permission to write to:"
            printf "\n     - The script log '$SADM_LOG' or the script error log '$SADM_ELOG'."
            printf "\n     - Change permission to correct the situation.\n"
            ls -l "$SADM_LOG" "$SADM_ELOG" 
            printf "\nScript Aborted !\n"
            sadm_stop 1 
            exit 1
    fi 
    return 0 
}




#""""
# validate_alert_group() 
#
# Validate the group name received exist in the alert group file ($SADM_ALERT_FILE)
# 
# Args:            
#     $1 AGROUP (str)    : Alert Group Name to validate.
#
# Returns:
#     Return Code (Int)   : 0 Group is valid 
#                           1 Group is invalid
#
#""""
# --------------------------------------------------------------------------------------------------
sadm_validate_alert_group()
{
    AGROUP=$1                                                           # Save Alert Group 
    RESULT=$($SADM_JQ --arg grp "$AGROUP" '.[$grp]' $SADM_ALERT_FILE)
    if [[ "$RESULT" == "null" ]]                                    # If Group don't exist
        then if [[ $SADM_DEBUG -gt 4 ]] ; then sadm_write_log "Group '$AGROUP' don't exist." ; fi
             RC=1
        else if [[ $SADM_DEBUG -gt 4 ]] ; then sadm_write_log "Group '$AGROUP' is valid." ; fi 
             RC=0
    fi 
    return $RC
}




#"""" 
# sadm_get_alert_group_type() 
#
# Get the alert group type (m,t,s,n) for the group name received.
# Possible Alert Group Type :       
#   - 'M' Specify a Mail Group.
#   - 'S' Specify a Slack Group .
#   - 'T' Specify a SMS (Texto) Group. 
#   - 'N' Specify Notification group for ntfy
# 
# Args:            
#     $1 AGROUP (str)    : Alert Group Name to get the group type.
#
# Returns:
#     Return Code (Int)  :  0 : Indicate that variable $SADM_ALERT_GROUP_TYPE is set to [M,N,S,T].
#                           1 : Error could not get the group type
#                                 - Could be the group name is invalid
#                                 - Could not find the group type for the specified group.
#""""
# --------------------------------------------------------------------------------------------------
sadm_get_alert_group_type()
{
    AGROUP=$1                                                           # Save the Alert Group Name
    sadm_validate_alert_group "$AGROUP"                                 # Is Alert Group Name Valid?
    if [[ $? -ne 0 ]] ; then return 1 ; fi                              # No it's not valid

    if [[ $SADM_DEBUG -gt 4 ]] ; then sadm_write_log "Get alert group type of '$AGROUP'." ; fi 
    RESULT=$($SADM_JQ --arg grp "$AGROUP" '.[$grp]' $SADM_ALERT_FILE)

    SADM_ALERT_GROUP_TYPE=$($SADM_JQ ".${AGROUP}.type" "$SADM_ALERT_FILE" | tr 'a-z' 'A-Z' | tr -d "\"")
    if [[ "$SADM_ALERT_GROUP_TYPE" == "null" ]] 
        then if [[ $SADM_DEBUG -gt 4 ]] ;then sadm_write_log "Can't get type of group '$AGROUP'." ;fi
             SADM_ALERT_GROUP_TYPE=""
             RC=1
        else RC=0
             if [[ "$SADM_ALERT_GROUP_TYPE" != "M" ]] && [[ "$SADM_ALERT_GROUP_TYPE" != "S" ]] && 
                [[ "$SADM_ALERT_GROUP_TYPE" != "T" ]] && [[ "$SADM_ALERT_GROUP_TYPE" != "N" ]] 
                then if [[ "$SADM_QUIET" == "N" ]] 
                        then sadm_write_log "Invalid Alert Group Type '$SADM_ALERT_GROUP_TYPE'."
                     fi
                     RC=6                                               # Return Error 6 to caller
             fi
    fi 
    return $RC
}



#"""
# sadm_get_group_member() 
#
# Return the member(s) of the alert group receive.
# 
# Args:            
#     $1 AGROUP (str)   : Get the member(s) of the Alert Group Name receive.
#
# Returns:
#     Return Code (Int) : 0 : Global array name "SADM_ALERT_GROUP_MEMBERS" contains member data.
#                         1 : Error could not get the group member(s)
#                                 - Could be the name of the alert group is invalid
#                                 - The alert group name have no member.
#"""
# --------------------------------------------------------------------------------------------------
sadm_get_group_member()
{
    AGROUP=$1                                                           # Save the Alert Group Name
    sadm_validate_alert_group "$AGROUP"                                 # Is Alert Group Name Valid?
    if [[ $? -ne 0 ]] ; then return 1 ; fi                              # No it's not valid
    if [[ $SADM_DEBUG -gt 4 ]] ;then sadm_write_log "Get member of the alert group '$AGROUP'." ;fi 

    # Get the member of the Alert Group $AGROUP
    CMD="$SADM_JQ '.${AGROUP}.member' $SADM_ALERT_FILE"                 # Command we will execute
    if [[ $SADM_DEBUG -gt 4 ]] ;then sadm_write_log "CMD = $CMD" ; fi   # Show user jq command
    eval "$CMD" > $SADM_LIBTMP_FILE1                                    # Execute the jq command
    if [[ "$GMEMBERS" == "null" ]]                                      # If No Member ??
        then if [[ $SADM_DEBUG -gt 4 ]] ;then sadm_write_log "Can't get members of '$AGROUP' group." ;fi 
             SADM_ALERT_GROUP_MEMBERS=()                                # Empty Array no Member
             return 1                                                   # Return error to caller
    fi
    
    MEMBERS=$(grep ":" $SADM_LIBTMP_FILE1 | tr -d '"' |tr -d "\n" | tr -d ' ' | sed 's/,/ /g') 
    if [[ $SADM_DEBUG -gt 4 ]] ;then sadm_write_log "Alert Group Member $MEMBERS"; fi
    SADM_ALERT_GROUP_MEMBERS=($MEMBERS)                                 # Move MEMBERS into Array
    return 0
}



#"""
# sadm_get_alert_group_data() 
#
# - Validate the alert group name in global variable '$SADM_ALERT_GROUP'.
# - Set the alert group type Global Variable 'SADM_ALERT_GROUP_TYPE' (M,N,T,S).
# - Fill the global array 'SADM_ALERT_GROUP_MEMBERS' with members key:value.
# 
# Args: None : 
#    Using Global Variables: '$SADM_ALERT_GROUP','SADM_ALERT_GROUP_TYPE','SADM_ALERT_GROUP_MEMBERS'.
#
# Returns:
#     Return Code (Int) : 0 : Always return 0 (If Any error then the 'default' group name is used).
#
#"""
# --------------------------------------------------------------------------------------------------
sadm_get_alert_group_data()
{

    # Validate Alert Group Name and Determine group type
    sadm_validate_alert_group "$SADM_ALERT_GROUP"                       # Validate Alert Group Name
    if [[ $? -ne 0 ]] 
       then sadm_write_err " "
            sadm_write_err "[ WARNING ] Invalid alert group name '$SADM_ALERT_GROUP'." 
            sadm_write_err "    - Group name wasn't found in alert group file '$SADM_ALERT_FILE'." 
            msg="You may want to check any syntax error in the alert group file 'SADM_ALERT_FILE'."
            sadm_write_err "    - $msg"                                 # Advise User              
            SADM_ALERT_GROUP='default'
            sadm_write_err "    - Defaulting to '$SADM_ALERT_GROUP' group name." 
            sadm_write_err " "
    fi 

    # Get the alert group type (m,t,s,n) for the group name.
    sadm_get_alert_group_type "$SADM_ALERT_GROUP"                        # Get Group type (M,N,T,S)
    if [[ $? -ne 0 ]]                                                    # Error getting it 
        then msg="Invalid alert group type '$SADM_ALERT_GROUP_TYPE' for group '$SADM_ALERT_GROUP'." 
             sadm_write_err "[ ERROR ] $msg"                             # Advise User 
             msg="You may want to check any syntax error in the alert group file 'SADM_ALERT_FILE'."
             sadm_write_err "[ ERROR ] $msg"                             # Advise User              
             sadm_stop 1
             exit 1
    fi    

    # The 'sadm_get_group_member' function fill array '$SADM_ALERT_GROUP_MEMBERS' with the 
    # Member(s) of the group.
    # Will be empty if no member, the number of members in array is '${#SADM_ALERT_GROUP_MEMBERS[@]}'
    # Members in the array are separated by space, and key, value by a ':'.
    # Example of array content: (robin:robin@batcave.com batman:batman@batcave.com)
    sadm_get_group_member "$SADM_ALERT_GROUP"                            # Get member of the group
    if [[ $? -ne 0 ]]                                                    # Success getting it 
        then msg="Alert group '$SADM_ALERT_GROUP' have no member." 
             sadm_write_err "[ ERROR ] $msg"                             # Advise User 
             sadm_stop 1
             exit 1
    fi    

    # For debugging purpose
    if [[ $LIB_DEBUG -gt 4 ]] 
        then sadm_write_log "----- " 
             sadm_write_log "Alert group name is '$SADM_ALERT_GROUP'."
             sadm_write_log "Alert group type is '$SADM_ALERT_GROUP_TYPE'"
             sadm_write_log "Alert group have  ${#SADM_ALERT_GROUP_MEMBERS[@]} members."
             for (( i=0; i<${#SADM_ALERT_GROUP_MEMBERS[@]}; i++ ));
                do
                sadm_write_log "index: $i, value: ${SADM_ALERT_GROUP_MEMBERS[$i]}"
                done
             sadm_write_log "----- " 
    fi 
    return 0 

}



#"""
# sadm_write_log_header() 
#
# - Print the script log header with information about the environment.
# 
# Args: None : 
#    Using Global Variables: '$SADM_ALERT_GROUP','SADM_ALERT_GROUP_TYPE','SADM_ALERT_GROUP_MEMBERS'.
#
# Returns:
#     Return Code (Int) : 0 If Everything went OK.
#                       : 1 When something went wrong.
#
#"""
# --------------------------------------------------------------------------------------------------
sadm_write_log_header() 
{
    # Either $SADM_LOG_HEADER is not defined or empty
    if [ ! -z "$SADM_LOG_HEADER" ]                                      # Either not defined or empty
        then SADM_LOG_HEADER="Y"                                        # If not defined Default=Y 
    fi 
    
    if [ "$SADM_LOG_HEADER" = "Y" ]                                     # User Want Log Header
        then sadm_write_log "${SADM_80_DASH}"                           # Write 80 Dashes Line
             hline="$(date +"%a %d %b %Y %T") - ${SADM_PN} v${SADM_VER} - Library v${SADM_LIB_VER}"
             sadm_write_log "$hline" 

             # If $SADM_DESC ia define and contain something (Script Description) write to log.
             if [[ ! -z "$SADM_DESC" ]] ; then sadm_write_log "$SADM_DESC" ; fi 

             hline="$(sadm_get_fqdn), User '$SADM_USERNAME', Umask $(umask), "
             hline+="AlertGroup '${SADM_ALERT_GROUP}' type '$SADM_ALERT_GROUP_TYPE'"
             sadm_write_log "$hline"
             hline="$(sadm_capitalize $(sadm_get_osname)) $(sadm_capitalize $(sadm_get_ostype)) "
             hline+="v$(sadm_get_osversion), Kernel $(sadm_get_kernel_version), "
             hline+="SADMIN($SADM_HOST_TYPE) $SADMIN"
             sadm_write_log "$hline"
             sadm_write_log "${SADM_FIFTY_DASH}"                         # Write 50 Dashes Line
             sadm_write_log " "                                         
    fi
    return 0 
}




# --------------------------------------------------------------------------------------------------
#                   SADMIN INITIALIZE FUNCTION - EXECUTE BEFORE DOING ANYTHING
# What this function do.
#   1) Make sure All SADM Directories and sub-directories exist and they have proper permission
#   2) Make sure the log file exist with proper permission ($SADM_LOG)
#   3) Make sure the Return Code History Log exist and have the right permission
#   4) Create script PID file - If it exist and user want to run only 1 copy of script, then abort
#   5) Add line in the [R]eturn [C]ode [H]istory file stating script is started (Code 2 = Running)
#   6) Write HostName - Script name and version - O/S Name and version to the Log file ($SADM_LOG)
# --------------------------------------------------------------------------------------------------
sadm_start() {

    sadm_freshen_directories_structure                                  # Chk Dir. Structure & Perm.
    make_log_ready                                                      # Make log,elog,rch ready

    # Update the RCH file if it is writable, if it doesn't advise user and abort script.
    if [ "$SADM_USE_RCH" = "Y" ]                                        # Want a Result Code History
        then if [ -w "$SADM_RCH_FILE" ]                                 # RCH file is writable
                then WDOT=".......... ........ ........"                # End Time & Elapse = Dot
                     RCHLINE="${SADM_HOSTNAME} $SADM_STIME $WDOT $SADM_INST" # Format Part1 RCH File
                     RCHLINE="$RCHLINE $SADM_ALERT_GROUP $SADM_ALERT_TYPE 2" # Format Part2 RCH File
                     echo "$RCHLINE" >>$SADM_RCH_FILE                   # Append Line to RCH File
                else printf "\nUser '$SADM_USERNAME' don't have permission to write to '$SADM_RCH_FILE':"
                     printf "\n    - Change permission of '$SADM_RCH_FILE'.\n"
                     ls -l "$SADM_RCH_FILE"
                     printf "\nScript Aborted !\n"
                     sadm_stop 1                                        # clean up before exit
                     exit 1
             fi
    fi

    # Validate Alert Group and : 
    #   - Set Alert Group Type '$SADM_ALERT_GROUP_TYPE' to : 
    #      - 'M' Specify a eMail Group.
    #      - 'S' Specify a Slack Group .
    #      - 'T' Specify a SMS (Texto) Group. 
    #      - 'N' Specify Notification group for ntfy
    #   - Set Alert Group Member(s) in the array '$SADM_ALERT_GROUP_MEMBERS'.
    #     - Member name and value are separated by a ':'.
    #     - Example of items in the array : 'robin:robin@batcave.com batman:batman@batcave.com' 
    # If error detected during this validation, the user is advise and script abort and exit 1.
    sadm_get_alert_group_data "$SADM_ALERT_GROUP"                       # Gather info of alert Group

    sadm_write_log_header                                               # Go write log header
    

    # Make sure 'SADM_ROOT_ONLY' exist and not empty, if not set to default value "N" NO restriction
    # Check if this script is to be run only by root user
    if [[ -z "$SADM_ROOT_ONLY" ]] ; then export SADM_ROOT_ONLY="N" ; fi # Default can run everywhere
    if [[ "$SADM_ROOT_ONLY" == "Y" ]] &&  [[ $(id -u) -ne 0 ]]  
        then sadm_write_err " "
             sadm_write_err "Script can only be run by the 'root' user."
             sadm_write_err "Try 'sudo ${0##*/}'."                      # Suggest using sudo
             sadm_write_err "Process aborted."                          # Abort advise message
             sadm_write_err " "
             sadm_stop 1                                                # clean up before exit
             exit 1                                                     # Exit To O/S with Error
    fi


    # Make sure 'SADM_GROUP_ONLY' exist & not empty, if not, set to default value "N".
    # Check if this script is to be run only by root user or a user part of $SADM_GROUP group
    if [[ -z "$SADM_GROUP_ONLY" ]]; then SADM_GROUP_ONLY="N" ; fi       # Default can run everywhere
    if  [ $(id -u) -ne 0 ] && [ "$SADM_GROUP_ONLY" = "Y" ]              # Restricted to $SADM_GROUP
        then id -nG "$SADM_USERNAME" | grep -qw "$SADM_GROUP"           # User  part of $SADM_GROUP?
             if [ $? -ne 0 ]                                            # If not part of $SADM_GROUP
                then sadm_write_err " "
                     sadm_write_err "Only user part of the '$SADM_GROUP' group can run this program."
                     sadm_write_err "Or you can try sudo ${0##*/}'."    # Suggest using sudo
                     sadm_write_err "Process aborted."                  # Abort advise message
                     sadm_write_err " "
                     sadm_stop 1                                        # clean up before exit
                     exit 1                                             # Exit To O/S with Error
             fi 
    fi        


    # Check if this script to be run only on the SADMIN server.
    if [[ -z "$SADM_SERVER_ONLY" ]] ; then SADM_SERVER_ONLY="N" ; fi    # Default can run everywhere
    if [[ "$SADM_SERVER_ONLY" == "Y" ]] && [[ "$SADM_HOST_TYPE" != "S" ]]
        then sadm_write_err "[ ERROR ] This script will only run on the SADMIN server '$SADM_SERVER'."
             sadm_write_err "The variable 'SADM_SERVER_ONLY' is set to 'Y' in '$SADM_PN'."
             sadm_write_err "Process aborted."                          # Abort advise message
             sadm_stop 1                                                # clean up before exit
             exit 1                                                     # Exit To O/S
    fi


    # User got to be part of the SADMIN Group specified in $SADMIN/cfg/sadmin.cfg
    if [ -r $SADM_CFG_FILE ] && [ "$SADM_GROUP_ONLY" = "Y" ]
       then SADM_GROUP=`awk -F= '/^SADM_GROUP/ {print $2}' $SADMIN/cfg/sadmin.cfg | tr -d ' '` 
            if [ $(id -u) -ne 0 ]                                       # If user is not 'root' user
               then usrname=$(id -un)                                   # Get Current User Name
                    if ! id -nG "$usrname" | grep -qw "$SADM_GROUP"     # User part of sadmin group?
                       then printf "\nUser '$(id -un)' doesn't belong to the '$SADM_GROUP' group." 
                            printf "\nNon 'root' user MUST be part of the '$SADM_GROUP' group."
                            printf "\nThe '$SADM_GROUP' group is specified in $SADM_CFG_FILE file."
                            printf "\nMore info at https://sadmin.ca/sadmin-cfg/#sadmin-default-user-and-group-name"
                            printf "\nAdd '$usrname' to '$SADM_GROUP' group (sudo usermod -a -G $SADM_GROUP $usrname)." 
                            printf "\nScript aborted ...\n\n"
                            sadm_stop 1                                 # Close normally, clean up 
                            exit 1                                      # Exit with Error
                    fi 
            fi
    fi 

    # If PID File exist and user want to run only one instance of the script - Abort Script
    if [ -e "${SADM_PID_FILE}" ] && [ "$SADM_MULTIPLE_EXEC" = "N" ]     # PID file exist & Run Only1  
       then scount=$(ps -ef | grep "$SADM_PN" | grep -v grep | grep -v "$$" | wc -l)
            if [ "$scount" -eq 0 ] 
                then sadm_write_err "[ ERROR ] Script '$SADM_PN' ran but PID file still exist ..."
                else sadm_write_err "[ ERROR ] Script '$SADM_PN' is already running ..."
            fi
            sadm_write_err " "
            ps -ef |grep -v grep |grep "$SADM_PN" |while read wline ; do sadm_write_log "    - $wline"; done

            # If $SADM_PID_TIMEOUT isn't define in sadmin.cfg or in your script (in SADMIN section).
            if [ -z "$SADM_PID_TIMEOUT" ] ;then SADM_PID_TIMEOUT=0 ;fi  # Set to default, no timeout

            # If the timeout is set to zero then refuse to run second copy of the script & exit
            if [ "$SADM_PID_TIMEOUT" -eq 0 ] ; then DELETE_PID="N" ; sadm_stop 1 ; exit 1 ; fi 
            
            # Calculate elapse time based of PID file time stamp, and compare it with current epoch.
            pepoch=$(stat --format="%Y" $SADM_PID_FILE)                 # Epoch time of PID File
            cepoch=$(sadm_get_epoch_time)                               # Current Epoch Time
            pelapse=$(( $cepoch - $pepoch ))                            # Nb Sec since PID created
            runsec=$(printf "%'d\n" $pelapse)                           # Insert comma in Sec.Elapse
            ptimeout=$(printf "%'d\n" $SADM_PID_TIMEOUT)                # Insert comma in PIDTimeout
            pid_TimeLeft=$(( $SADM_PID_TIMEOUT - $pelapse ))            # Nb Sec Till PID times out

            sadm_write_err " "
            sadm_write_err "  - Can't run multiple copy of this script (\$SADM_MULTIPLE_EXEC='N')." 
            sadm_write_err "  - The PID file ('$SADM_PID_FILE'), was created $(sadm_convert_sec2hms $pelapse) ($runsec sec.) ago."
            sadm_write_err "  - The PID timeout ('\$SADM_PID_TIMEOUT') is set to $ptimeout seconds, meaning $(sadm_convert_sec2hms $SADM_PID_TIMEOUT)."
            if [ $pid_TimeLeft -gt 0 ] 
                then sadm_write_err "  - So the PID file will automatically be remove in $(sadm_convert_sec2hms $pid_TimeLeft)."
            fi 

            # If run elapse time is less than timeout limit in seconds and timeout is not 0
            if [ $pelapse -lt $SADM_PID_TIMEOUT ] && [ "$SADM_PID_TIMEOUT" -ne 0 ]
                then #sadm_write_err " " 
                     sadm_write_err "  - Current script will continue to run until it finished or it reach the PID timeout."
                     #ps -ef | grep -v grep | grep "$SADM_PN" | while read wline ; do sadm_write_log "    - $wline"; done
                     DELETE_PID="N"                                     # No Del PID Since running
                     sadm_stop 1                                        # Close,Clean up before exit
                     exit 1                                             # Exit with Error
            fi
            
            # If the variable $SADM_PID_TIMEOUT = 0, then the script can run indefinitly 
            # Otherwise use variable $SADM_PID_TIMEOUT & set max. number of seconds a script can run
            if [ $pelapse -ge $SADM_PID_TIMEOUT ]  && [ "$SADM_PID_TIMEOUT" -ne 0 ] 
               then sadm_write_err " " 
                    sadm_write_err "  - The PID file is now expired."
                    ps -ef | grep "$SADM_PN" | grep -v grep | grep -v "$$" | nl | while read wline ; do sadm_write_log "$wline"; done

                    rm -f "$SADM_PID_FILE" > /dev/null 2>&1
                    sadm_write_err "  - The PID file ('$SADM_PID_FILE') is now removed." 
                    sadm_write_err "  - The script will continue as normal, with a new PID file."                      
                    echo "$SADM_TPID" > ${SADM_PID_FILE} >/dev/null 2>&1  
                    DELETE_PID="Y"                                      # Del PID Since running
            fi
       else echo "$SADM_TPID" > $SADM_PID_FILE                          # Create the PID File
            DELETE_PID="Y"                                              # Del PID at end, by stop
    fi 

    # Alert Group File ($SADMIN/cfg/alert_group.json) MUST be present.
    # If it doesn't exist, create it from initial file ($SADMIN/cfg/.alert_group.cfg)
    if [ ! -f "$SADM_ALERT_FILE" ]                                      # alert_group.cfg not Exist
       then if [ ! -f "$SADM_ALERT_INIT" ]                              # .alert_group.cfg not Exist
               then sadm_write_err " " 
                    sadm_write_err "********************************************************"
                    sadm_write_err "[ ERROR ] SADMIN Alert Group file not found '$SADM_ALERT_FILE'."
                    sadm_write_err "   - Alert Group Template file is also missing '$SADM_ALERT_INIT'."
                    sadm_write_err "   - SADMIN need a valid alert group file."
                    sadm_write_err "   - Copy template '$SADM_ALERT_INIT' from another system."
                    sadm_write_err "********************************************************"
                    sadm_write_err " " 
                    sadm_stop 1                                         # Exit to O/S with Error
                    exit 1
               else sadm_write_log "New Alert Group file '$SADM_ALERT_FILE' created from the template."
                    cp $SADM_ALERT_INIT $SADM_ALERT_FILE                # Copy Template as initial
                    chmod 664 $SADM_ALERT_FILE
            fi
    fi



    # Check Files that are present ONLY ON SADMIN SERVER
    if [ "$SADM_HOST_TYPE" = "S" ]                                      # If we're on  SADMIN server
        then if [ ! -r "$SADM_ALERT_HIST" ]                             # If Alert History Missing
                then if [ ! -r "$SADM_ALERT_HINI" ]                     # If Alert Init File not Fnd
                        then touch $SADM_ALERT_HIST                     # Create a Blank One
                        else cp $SADM_ALERT_HINI $SADM_ALERT_HIST       # Copy Initial Hist. File
                     fi
                     chmod 666 $SADM_ALERT_HIST                         # Make sure it's writable
             fi
    fi
    return 0
}




#"""
# sadm_stop()
# 
# END OF PROCESS FUNCTION (RECEIVE 1 PARAMETER = EXIT CODE OF SCRIPT)
# What this function do.
#   1) If Exit Code is not zero, change it to 1.
#   2) Get Actual Time and Calculate the Execution Time.
#   3) Writing the Script Footer in the Log (Script Return code, Execution Time, ...)
#   4) Update the RCH File (Start/End/Elapse Time and the Result Code)
#   5) Trim The RCH File Based on User choice in sadmin.cfg
#   6) Write to Log the user mail alerting type choose by user (sadmin.cfg)
#   7) Trim the Log based on user selection in sadmin.cfg
#   8) Send Email to sysadmin (if user selected that option in sadmin.cfg)
#   9) Delete the PID File of the script (SADM_PID_FILE)
#  10) Delete the Uers 3 TMP Files (SADM_TMP_FILE1, SADM_TMP_FILE2, SADM_TMP_FILE3)
#"""
# --------------------------------------------------------------------------------------------------
sadm_stop() {

    if [ $# -eq 0 ]                                                     # If No status Code Received
        then sadm_write_log "'${FUNCNAME[0]}' expected one parameter (exit code)."
             sadm_write_log "[ ERROR ] No parameter received, assuming received a 1 (Error)."
             SADM_EXIT_CODE=1                                           # Assume Error if none given
        else SADM_EXIT_CODE=$1                                          # Save Exit Code Received
    fi
    if [ "$SADM_EXIT_CODE" -ne 0 ] ; then SADM_EXIT_CODE=1 ; fi         # Result Code must be 0 or 1

    # Get End time and Calculate Elapse Time
    export sadm_end_time=$(date "+%C%y.%m.%d %H:%M:%S")                 # Get & Format End Time
    sadm_elapse=$(sadm_elapse "$sadm_end_time" "$SADM_STIME")           # Calculate Elapse Time Sec.

    # Write script exit code and execution time to log (If user ask for a log footer) 
    if [ -n "$SADM_LOG_FOOTER" ] && [ "$SADM_LOG_FOOTER" = "Y" ]        # Want to Produce Log Footer
        then sadm_write_log " "                                         # Blank Line
             sadm_write_log "${SADM_FIFTY_DASH}"                        # Dash Line
             if [ $SADM_EXIT_CODE -eq 0 ]                               # If script succeeded
                then foot1="Script exit code is ${SADM_EXIT_CODE} (Success)" # Success 
                else foot1="Script exit code is ${SADM_EXIT_CODE} (Failed)"  # Failed 
             fi 
             sadm_write_log "$foot1 and execution time was ${sadm_elapse}." # Write the Elapse Time
    fi

    # Update RCH File and Trim it to 'SADM_MAX_RCHLINE' lines define in sadmin.cfg
    if [ "$SADM_USE_RCH" = "Y" ]                                        # User Want to use RCH File
        then if [ -s "$SADM_RCH_FILE" ]                                 # RCH file exist & size > 0
                then XCODE=`tail -1 "$SADM_RCH_FILE" |awk '{ print $NF }'` # Last Field of last line
                     if [ "$XCODE" != "0" ] && [ "$XCODE" != "1" ] && [ "$XCODE" != "2" ]
                        then XCODE="0"                                  # If ResultCode Invalid = 0 
                     fi 
                     if [ "$XCODE" == "2" ]                             # last Line code is 2
                        then if [ "$(sadm_get_ostype)" = "DARWIN" ] 
                                then sed -i '' -e '$ d'  "$SADM_RCH_FILE"
                                else sed -i '$d' "$SADM_RCH_FILE"       # Delete last line of rch
                             fi 
                     fi 
             fi 
             RCHLINE="${SADM_HOSTNAME} $SADM_STIME $sadm_end_time"      # Format Part1 of RCH File
             RCHLINE="$RCHLINE $sadm_elapse $SADM_INST"                 # Format Part2 RCH File
             RCHLINE="$RCHLINE $SADM_ALERT_GROUP $SADM_ALERT_TYPE"      # Format Part3 of RCH File
             RCHLINE="$RCHLINE $SADM_EXIT_CODE"                         # Format Part4 of RCH File
             if [ -w "$SADM_RCH_FILE" ] 
                then echo "$RCHLINE" >> $SADM_RCH_FILE                  # Append to RCH File
                else sadm_write_err "Permission denied to write to $SADM_RCH_FILE"
             fi
    fi 


    # If variable "$SADM_LOG_FOOTER" is either unset or empty, define it & set it to default 'Y'.
    if [[ -z "$SADM_LOG_FOOTER" ]] ; then  "$SADM_LOG_FOOTER" = "Y" ;fi # Then default incl. footer

    # If user want to produce a script log.
    if [[ "$SADM_LOG_FOOTER" = "Y" ]] || [[ -z "$SADM_LOG_FOOTER" ]]    # User Want the Log Footer
        then case "$SADM_ALERT_GROUP_TYPE" in                           # Case on Default Alert Group
                m|M )   GRP_DESC="by email to '$SADM_ALERT_GROUP'"      # Alert Sent by Email
                        ;; 
                n|N )   GRP_DESC="(to ntfy '$SADM_ALERT_GROUP' topic)"  # Alert Send ntfy topic
                        ;; 
                s|S )   GRP_DESC="(Slack '$SADM_ALERT_GROUP' channel)"  # Alert Send using Slack App
                        ;; 
                c|C )   GRP_DESC="to Cell. '$SADM_ALERT_GROUP'"         # Alert send to Cell. Number
                        ;; 
                t|T )   GRP_DESC="by SMS to '$SADM_ALERT_GROUP'"        # Alert send to SMS Group
                        ;; 
                *   )   GRP_DESC="Grp. $SADM_ALERT_GROUP_TYPE ?"        # Invalid Type Code Desc
                        ;;
             esac

             case $SADM_ALERT_TYPE in
                0)  sadm_write_log "Regardless of it termination status, this script is set to never send alert."
                    ;;
                1)  sadm_write_log "Script is set to only send an alert when it terminate with error."
                    if [ "$SADM_EXIT_CODE" -ne 0 ]
                        then sadm_write_log "Script failed, a notification is sent to '$SADM_ALERT_GROUP' alert group '$GRP_DESC'."
                        else sadm_write_log "Script succeeded, no alert will be send (\$SADM_ALERT_TYPE=1)."
                    fi
                    ;;
                2)  sadm_write_log "Script is set to send a notification only when it terminate with success."
                    if [ "$SADM_EXIT_CODE" -eq 0 ]
                        then sadm_write_log "Script succeeded, alert will be send to '$SADM_ALERT_GROUP' alert group '$GRP_DESC'."
                        else sadm_write_log "Script failed, no alert will be send to '$SADM_ALERT_GROUP' alert group."
                    fi
                    ;;
                3)  sadm_write_log "This script is set to always send a notification when it terminate."
                    sadm_write_log "Alert will be send to '$SADM_ALERT_GROUP' alert group '$GRP_DESC'."
                    ;;
                *)  sadm_write_log "Invalid '\$SADM_ALERT_TYPE' value, should be between 0 and 3."
                    sadm_write_log "It's set to '$SADM_ALERT_TYPE', changing it to 3."
                    SADM_ALERT_TYPE=3
                    ;;
             esac

             # Logging the log file creation and trimming information to the log file.      
             if [[ "$SADM_LOG_APPEND" == "N" ]]                         # If New log Every Execution
                then if [[ "$SADM_MAX_LOGLINE" -eq 0 ]]                 # No log trimming required
                        then sadm_write_log "New untrimmed log '\$SADMIN/log/${SADM_HOSTNAME}_${SADM_INST}.log'."
                        else sadm_write_log "New log '\$SADMIN/log/${SADM_HOSTNAME}_${SADM_INST}.log' trim to ${SADM_MAX_LOGLINE} lines." 
                     fi 
                else if [ $SADM_MAX_LOGLINE -eq 0 ]                     # If MaxLogLine = 0 no Trim
                        then sadm_write_log "Appended log untrimmed \$SADMIN/log/${SADM_HOSTNAME}_${SADM_INST}.log."
                        else sadm_write_log "Appended log trimmed to ${SADM_MAX_LOGLINE} lines '\$SADMIN/log/${SADM_HOSTNAME}_${SADM_INST}.log'." 
                     fi 
             fi 

             sadm_write_log "End of ${SADM_PN} - `date`"                # Write End Time To Log
             sadm_write_log "${SADM_80_DASH}"                           # Write 80 Dash Line
             sadm_write_log " "                                         
             sadm_write_log " "                                         
             sadm_write_log " "                                         
             cat $SADM_LOG > /dev/null ; sync; sync; sleep 1            # Force buffer to flush
    fi 

    # Trim the log and RCH file to $SADM_MAX_LOGLINE and $SADM_MAX_RCHLINE lines (0=No Trim)
    if [ "$SADM_MAX_LOGLINE" -ne 0 ] ; then sadm_trimfile "$SADM_LOG"      "$SADM_MAX_LOGLINE" ; fi 
    if [ "$SADM_MAX_RCHLINE" -ne 0 ] ; then sadm_trimfile "$SADM_RCH_FILE" "$SADM_MAX_RCHLINE" ; fi 
    
    # Remove ANSI Color Code from Log File
    sed -i -E 's/\x1b\[[0-9;]*m//g' $SADM_LOG                           
    
    # Make sure the log file is writable and readable by the SADMIN user and group (Ignore error).
    chmod 664 "$SADM_LOG"                 >/dev/null 2>&1               # Change Log Permissions 
    chgrp "$SADM_GROUP" "$SADM_LOG"       >/dev/null 2>&1               # Change Log to SADMIN Group
    chmod 664 "$SADM_RCH_FILE"            >/dev/null 2>&1               # RCH file permissions
    chgrp "$SADM_GROUP" "$SADM_RCH_FILE"  >/dev/null 2>&1               # RCH File to SADMIN Group


    # Normally we Delete the PID File when exiting the script.
    # But when script is already running, then we are the second instance of the script
    # we don't want to delete PID file. 
    # When this situation happend (DELETE_PID is set to "N") in sadm_start function. 
    if ( [ -e "$SADM_PID_FILE"  ] && [ "$DELETE_PID" = "Y" ] )          # PID Exist & Only Running 1
        then rm -f $SADM_PID_FILE  >/dev/null 2>&1                      # Delete the PID File
    fi

    # Delete Temporary files used
    if [ -e "$SADM_TMP_FILE1" ]     ; then rm -f $SADM_TMP_FILE1    >/dev/null 2>&1 ; fi
    if [ -e "$SADM_TMP_FILE2" ]     ; then rm -f $SADM_TMP_FILE2    >/dev/null 2>&1 ; fi
    if [ -e "$SADM_TMP_FILE3" ]     ; then rm -f $SADM_TMP_FILE3    >/dev/null 2>&1 ; fi
    if [ -e "$SADM_LIBTMP_FILE1" ]  ; then rm -f $SADM_LIBTMP_FILE1 >/dev/null 2>&1 ; fi
    
    # If error log or the RCH file are empty, we can delete them
    if [ ! -s "$SADM_ELOG" ]     ; then rm -f $SADM_ELOG     >/dev/null 2>&1 ; fi
    if [ ! -s "$SADM_RCH_FILE" ] ; then rm -f $SADM_RCH_FILE >/dev/null 2>&1 ; fi

    # If script is running on the SADMIN server, rsync log and rch immediatly to global web dir.
    if [[ "$SADM_HOST_TYPE" == "S" ]] && [[ $(id -u) -eq 0 ]]           # Only run on SADMIN server
       then 
            # Rsync Local 'log' directory ($SADMIN/log) to $SADMIN/www/dat/$SADM_HOSTNAME/log.
            WLOGDIR="${SADM_WWW_DAT_DIR}/${SADM_HOSTNAME}/log"          # Dest. Main log Directory
            if [ ! -d "${WLOGDIR}" ] ;then mkdir -p -m 775 $WLOGDIR ;fi # Create Dir if not exist
            CMD="rsync -ar --delete ${SADM_LOG_DIR}/ ${WLOGDIR}/" 
            eval "$CMD" >>$SADM_LOG 2>&1
            if [ $? -ne 0 ] ; then sadm_write_err "[ ERROR ] Running : $CMD" ; fi
            if [[ $(id -u) -eq 0 ]] ; then chown -R $SADM_WWW_USER:$SADM_GROUP "$WLOGDIR"  ;fi 

            # Rsync system Local 'rch' directory to ($SADMIN/www/dat/$SADM_HOSTNAME)/rch)
            WRCHDIR="${SADM_WWW_DAT_DIR}/${SADM_HOSTNAME}/rch"          # Host Main RCH Directory
            if [ ! -d "${WRCHDIR}" ] ;then mkdir -p -m 775 $WRCHDIR ;fi # Create Dir if not exist
            CMD="rsync -ar --delete  ${SADM_RCH_DIR}/ ${WRCHDIR}/" 
            eval "$CMD" >>$SADM_LOG 2>&1
            if [ $? -ne 0 ] ; then sadm_write_err "[ ERROR ] Running : $CMD" ; fi
            if [[ $(id -u) -eq 0 ]] ; then chown -R $SADM_WWW_USER:$SADM_GROUP "$WRCHDIR"  ;fi 
    fi
    return $SADM_EXIT_CODE
}





#"""" 
#   sadm_send2ntfy() 
#
#   Send the message to the ntfy topic received.
# 
# Args:            
#     $1 ntfy topic (str) : Message will be send to this topic.
#     $2 ntfy_url (str)   : URL for ntfy
#     $3 ntfy_msg (str)   : Notification to send 
#     $4 attachment (str) : Attachement files (Separated by comma)
#
# Returns:
#     Return Code (Int)   : 0 Successfully sent the message
#                           1 Error while sending the email (Parameters may be wrong)
#sadm_ntfy2group "SADM_NTFY_TOPIC" "$ws"   "$SADM_NTFY_URL" # Send Notification
#""""
# --------------------------------------------------------------------------------------------------
sadm_ntfy2group() {

    # Validate number of arguments 
    if [[ $# -lt 1 ]] || [[ $# -gt 4 ]] 
        then sadm_write_err "[ ERROR ] ${FUNCNAME[0]} receive incorrect number of elements ($#)."
             sadm_write_err "          Should have receive 3 or 4 arguments, we received $#."
             sadm_write_err "          Arguments received : '$*'"
             return 1 
    fi 


    ntfy_topic="$1"                                                     # ntfy Topic (AlertGroup)
    ntfy_mess="$2"                                                      # Save notification
    if [[ $# -eq 3 ]] ;then ntfy_attachments="$3" ;else ntfy_attachments="" ;fi # Attachment files
    ntfy_url="$SADM_NTFY_URL"                                           # URL from sadmin.cfg


    # Calling 'sadm_get_alert_group_data()' does :  
    #   - Validate if the topic exist in the alert group file '$SADMIN/cfg/alert_group.json'.
    #   - Set Global Variables: 'SADM_ALERT_GROUP_TYPE', to the one specified in alert group file.
    #   - Set the member of the topic in array ${SADM_ALERT_GROUP_MEMBERS[@]}.
    #   - If errors occurs during this process, user is advise and notification can't be send.    
    sadm_get_group_member "$ntfy_topic"                                
    if [[ $? -ne 0 ]] 
        then sadm_write_err "[ ERROR ] Couldn't get topic '$email_group' members." 
             return 1 
    fi


    # Notify Alert Group type should 'N' nothing else, if not advise user & return error to caller.
    if [[ "$SADM_ALERT_GROUP_TYPE" != 'N' ]]                            # If group type is not ntfy
        then msg="AlertGroupType of '$ntfy_topic' group should be 'N' not '$SADM_ALERT_GROUP_TYPE'."
             sadm_write_err "[ ERROR ] $msg"
             return 1 
    fi


    # Check in member array is empty, then don't have any member to advise.
    if [[ "${#SADM_ALERT_GROUP_MEMBERS[@]}" -eq 0 ]]
        then msg="Alert Group '$ntfy_topic' have no members, no notification sent."
             sadm_write_err "[ ERROR ] $msg"
             return 1 
    fi

    CMD="$SADM_CURL -d "$ntfy_mess" ${ntfy_url}/${ntfy_topic}"          # Command use to ntfy send
    eval "$CMD" >>$SADM_LOG 2>&1                                        # Execute command ntfy 
    RC=$?                                                               # Save Return Code
    if [ $? -ne 0 ]                                                     # Problem Mounting NFS Dir.
        then ERRMSG="[ ERROR ] Doing $CMD"                              # Show command that failed.
             if [[ "$SADM_QUIET" == "N" ]]                              # Don't want to be quiet
                then sadm_write_err "$ERRMSG"                           # Show command that failed.
             fi 
             return $RC
    fi 
    return $RC
} 






#"""" 
#   sadm_send2slack() 
#
#   Send the message to the Alert Group (Channel) Receive 
# 
# Args:            
#     $1 alert group name (str) : Message will be send to channel.
#     $2 slack_url (str)        : URL for contacting Slack Server
#     $3 slack message (str)    : Message to send
#
# Returns:
#     Return Code (Int)   : 0 Successfully sent the message
#                           1 Error while sending the email (Parameters may be wrong)
#
#""""
# --------------------------------------------------------------------------------------------------
sadm_send2slack()
{
    # Validate number of arguments 
    if [[ $# -lt 1 ]] || [[ $# -gt 3 ]] 
        then sadm_write_err "[ ERROR ] ${FUNCNAME[0]} receive incorrect number of element ($#)."
             sadm_write_err "          Arguments received : $*"
             return 1 
    fi 

    slack_channel="$1"                                                  # Email Group to send email
    slack_msg="$2"                                                      # slack_msg fileName
    if [[ $# -eq 3 ]] ;then slack_attachments="$3" ;else slack_attachments="" ;fi # Attachment files


    # Calling 'sadm_get_alert_group_data()' does :  
    #   - Validate if the alert group exist in the alert group file '$SADMIN/cfg/alert_group.json'.
    #   - Set Global Variables: 'SADM_ALERT_GROUP_TYPE', to the one specified in alert group file.
    #   - Set the member of the group in array ${SADM_ALERT_GROUP_MEMBERS[@]}.
    #   - If errors occurs during this process, user is advise and notification can't be send.
    sadm_get_alert_group_data "$slack_channel"                          # Get slack channel info 
    if [[ $? -ne 0 ]]                                                   # If Error getting info
        then sadm_write_err "[ ERROR ] Gathering info about channel '$slack_channel'"
             sadm_write_err "          Notification cannot be send."
             return 1 
    fi


    # Notify Alert Group type should 'S' nothing else, if not advise user & return error to caller.
    if [[ "$SADM_ALERT_GROUP_TYPE" != 'S' ]]                            # If group type is not ntfy
        then msg="AlertGroupType of '$slack_channel' group should be 'S' not '$SADM_ALERT_GROUP_TYPE'."
             sadm_write_err "[ ERROR ] $msg"
             return 1 
    fi


    # Check in member array is empty, then don't have any member to advise.
    if [[ "${#SADM_ALERT_GROUP_MEMBERS[@]}" -eq 0 ]]
        then msg="Alert Group '$slack_channel' have no members, no notification sent."
             sadm_write_err "[ ERROR ] $msg"
             return 1 
    fi


    # Add attachement (if any) at the end of the notification.
    if [ "$slack_attachments" != "" ]                                   # If Attachment Specified
        then logtail=`tail -20 ${slack_attachments}`                    # Attach file last 20 line
             slack_msg="${slack_msg}\n\n*---Attachment---*\n${logtail}" # Add them To Notification
    fi
    
    slack_error=0 
    for MEMBER in "${SADM_ALERT_GROUP_MEMBERS[@]}"
        do    
        wname=$( echo $MEMBER | awk -F: '{print $1}')                   # URL Name reference
        wvalue=$(echo $MEMBER | awk -F: '{print $2}')                   # URL 
        sadm_write_log "Member name is '$MEMBER'."

        s_text="$slack_msg"                                                 # Set Final Alert Text
        escaped_msg=$(echo "${s_text}" |sed 's/\"/\\"/g' |sed "s/'/\'/g" |sed 's/`/\`/g')
        s_text="\"text\": \"${escaped_msg}\""                               # Set Final Text Message
        s_icon="warning"                                                    # Message Slack Icon
        s_md="\"mrkdwn\": true,"                                            # s_md format to true
        json="{\"channel\": \"${slack_channel}\", \"icon_emoji\": \":${s_icon}:\", ${s_md} ${s_text}}"
        if [ "$SADM_DEBUG" -gt 4 ] 
            then sadm_write_log "$SADM_CURL -s -d \"payload=$json\" ${slack_url}"
        fi
        SRC=`$SADM_CURL -s -d "payload=$json" $slack_url`                   # Send Slack Message
        if [ "$SADM_DEBUG" -gt 4 ] ; then sadm_write_log "Status after send to Slack is ${SRC}" ;fi
        if [[ "$SRC" == "ok" ]]                                             # If Sent Successfully
            then sent_status=0                                              # Set Return code to 0
                 wstatus="[ OK ] Slack message sent with success to $agroup ($SRC)" 
                 sadm_write_log "${wstatus}"                                # Advise User
            else wstatus="[ ERROR ] Sending Slack message to $agroup ($SRC)"
                 sadm_write_log "${wstatus}"                                # Advise User
                 sent_status=1                                              # When Error Return Code 1
                 ((slack_error++))
        fi 

        done
    return $slack_error
}





#"""
# sadm_sms2group (sms_alert_group, sms_msg)
#
# Return the member(s) of the alert group received in global array "${SADM_ALERT_GROUP_MEMBERS[@]}".
# Each member information is presented by the 'name:value' separated by a ':'.
# Example,  "john_doe": "5147577706", "app_support": "5147570068"
# 
# Args:            
#     $1 sms_group (str)    : Name of the alert group to get the member(s) information.
#     $2 sms_msg (str)      : Contain the message we want to send.
#
# Returns:
#     Return Code (Int) : 0 : OK    Global array name "SADM_ALERT_GROUP_MEMBERS" contains member data.
#                         1 : ERROR could not get the group member(s)
#                                       - Could be the name of the alert group is invalid
#                                       - The alert group name have no member.
#
# Example : 
#   Excerpt of $SADMIN/cfg/alert_group.json :
#
#    "sms": {
#        "type": "t",
#        "desc": "Texto SMS Message",
#        "member": [
#            {
#                "john_doe": "5147577706",
#                "app_support": "5147570068"
#            }
#        ]
#    },
#
#"""
# --------------------------------------------------------------------------------------------------
sadm_sms2group()
{
    if [[ $# -lt 1 ]] || [[ $# -gt 2 ]]                                 # Validate nb. of arguments
        then sadm_write_err "[ ERROR ] ${FUNCNAME[0]} receive incorrect number of element ($#)."
             sadm_write_err "          Arguments received : $*"
             return 1 
    fi 
    sms_group="$1"                                                      # SMS Group to send texto
    sms_msg="$2"                                                        # SMS Message 


    # Calling 'sadm_get_alert_group_data()' does :  
    #   - Validate if the alert group exist in the alert group file '$SADMIN/cfg/alert_group.json'.
    #   - Set Global Variables: 'SADM_ALERT_GROUP_TYPE', to the one specified in alert group file.
    #   - Set the member of the group in array ${SADM_ALERT_GROUP_MEMBERS[@]}.
    #   - If errors occurs during this process, user is advise and notification can't be send.
    sadm_get_alert_group_data "$sms_group"                              # Get SMS/Texto info 
    if [[ $? -ne 0 ]]                                                   # If Error getting info
        then sadm_write_err "[ ERROR ] Gathering info about sms group '$sms_group'"
             sadm_write_err "          SMS Notification cannot be send."
             return 1 
    fi

    # Notify Alert Group type should 'S' nothing else, if not advise user & return error to caller.
    if [[ "$SADM_ALERT_GROUP_TYPE" != 'T' ]]                            # If group type is not 'T'
        then msg="The type of the alert group '$sms_group' group, should be 'T' not '$SADM_ALERT_GROUP_TYPE'."
             sadm_write_err "[ ERROR ] $msg"
             sadm_write_err "          You should check the json file '$SADM_ALERT_GROUP_FILE'"
             return 1 
    fi

    # Check in member array is empty, then don't have any member to advise.
    if [[ "${#SADM_ALERT_GROUP_MEMBERS[@]}" -eq 0 ]]
        then msg="Alert Group '$sms_group' have no members, no notification sent."
             sadm_write_err "[ ERROR ] $msg"
             return 1 
    fi


    sadm_write_log "Info about the group '$sms_group' : '$sms_name'."      
    for MEMBER in "${SADM_ALERT_GROUP_MEMBERS[@]}"                      # Loop every sms no in array
        do    
        if [ "$SADM_DEBUG" -gt 4 ] ;then printf "\nTreating $sms_group group, member '$MEMBER'" ;fi 
        sms_name=$( echo $MEMBER | awk -F: '{print $1}')                # SMS reference Name
        sms_phone=$(echo $MEMBER | awk -F: '{print $2}')                # Telephone Nb. of user
        sadm_write_log "Processing '$sms_name'."                        # For debug
        T_URL=$SADM_TEXTBELT_URL                                        # Text Belt URL
        T_KEY=$SADM_TEXTBELT_KEY                                        # Text Belt User Key
        reponse=`${SADM_CURL} -s -X POST $T_URL -d phone=$sms_phone -d "message=$sms_msg" -d key=$T_KEY`
        echo "$reponse" | grep -i "\"success\":true," >/dev/null 2>&1   # Success Response ?
        RC=$?                                                           # Save Error Number
        if [[ $RC -eq 0 ]]                                              # Texto successfully sent
            then wstatus="[ OK ] SMS message sent to group $agroup, '$sms_phone'." 
            else wstatus="[ ERROR #$RC ] Sending SMS message to '$sms_name', 'sms_group', '$sms_phone'"
                 sadm_write_log "$wstatus"                              # Advise USer
                 sadm_write_log "$reponse"                              # Error msg from Textbelt
                 ((RC++))                                               # Increase Return Code
        fi
        done

    return $RC
}




#"""
# sadm_email2group (email_group, email_subject, email_body_file, email_attachment(s))
#
# Return the member(s) of the alert group received in Global array "${SADM_ALERT_GROUP_MEMBERS[@]}".
# Each member information is presented by the name and the value separated by a ':'.
# Example, 'batman:batman@batcave.com'
# 
# Args:            
#     $1 AGROUP (str)   : Name of the alert group to get the member(s) information.
#
# Returns:
#     Return Code (Int) : 0 : Global array name "SADM_ALERT_GROUP_MEMBERS" contains member data.
#                         1 : Error could not get the group member(s)
#                                 - Could be the name of the alert group is invalid
#                                 - The alert group name have no member.
#"""
# --------------------------------------------------------------------------------------------------
sadm_email2group()
{
    # Validate number of arguments 
    if [[ $# -lt 1 ]] || [[ $# -gt 4 ]] 
        then sadm_write_err "[ ERROR ] ${FUNCNAME[0]} receive incorrect number of element ($#)."
             sadm_write_err "          Arguments received : $*"
             return 1 
    fi 

    email_group="$1"                                                    # Email Group to send email
    email_subject="$2"                                                  # Subject of email
    email_body="$3"                                                     # Body fileName
    if [[ $# -eq 4 ]] ;then email_attachments="$4" ;else email_attachments="" ;fi # Attachment files

                                                
    # Calling 'sadm_get_alert_group_data()' does :  
    #   - Validate if the alert group exist in the alert group file '$SADMIN/cfg/alert_group.json'.
    #   - Set Global Variables: 'SADM_ALERT_GROUP_TYPE', to the one specified in alert group file.
    #   - Set the member of the group in array ${SADM_ALERT_GROUP_MEMBERS[@]}.
    #   - If errors occurs during this process, user is advise and notification can't be send.
    sadm_get_alert_group_data "$email_group"                            # Get slack channel info                              
    if [[ $? -ne 0 ]] ; then sadm_write_err "Couldn't get alert group '$email_group' members." ;return 1 ;fi


    # Notify Alert Group type should 'S' nothing else, if not advise user & return error to caller.
    if [[ "$SADM_ALERT_GROUP_TYPE" != 'M' ]]                            # If group type is not Mail
        then msg="AlertGroupType of '$email_group' group should be 'M' not '$SADM_ALERT_GROUP_TYPE'."
             sadm_write_err "[ ERROR ] $msg"
             return 1 
    fi


    # Check in member array is empty, then don't have any member to advise.
    if [[ "${#SADM_ALERT_GROUP_MEMBERS[@]}" -eq 0 ]]
        then msg="Alert Group '$email_group' have no members, no email sent."
             sadm_write_err "[ ERROR ] $msg"
             return 1 
    fi


    email_error=0 
    for MEMBER in "${SADM_ALERT_GROUP_MEMBERS[@]}"
       do    
       wname=$( echo $MEMBER | awk -F: '{print $1}')
       wvalue=$(echo $MEMBER | awk -F: '{print $2}')
       sadm_write_log "Member name is '$MEMBER'."
       sadm_sendmail "$wvalue" "$email_subject" "$email_body" "$email_attachments"
       if [[ $? -ne 0 ]] 
          then  ((email_error++))
                sadm_write_err "Couldn't get alert group member '$MEMBER'." 
                continue
       fi 
       done
}








# --------------------------------------------------------------------------------------------------
# sadm_sendmail() 
#
# Send email to email address received.
# 
# Args:            
#     $1 maddr (str)     : Email Address to which you want to send it
#     $2 msubject (str)  : Subject of your email
#     $3 mbody (str)     : Filename of the Text file containing the body of the email.
#                          If not a file, the $3 will be consider a string as the body.
#     $4 mfile (str)     : Attachments (Optional) Names of the files (MUST exist) to attach to email
#                           - If no attachment, leave blank "")
#                           - If you have multiple attachments, separate each file name with comma.
# Returns:
#     Return Code (Int)   : 0 Successfully sent the email
#                           1 Error while sending the email (Parameters may be wrong)
#
# --------------------------------------------------------------------------------------------------
sadm_sendmail() {

    if [ $# -lt 3 ] || [ $# -gt 4 ]                                     # Invalid No. of Parameter
        then sadm_write_err "[ ERROR ] Invalid number of argument, '$#' received by function ${FUNCNAME}."
             sadm_write_err "Should be 3 or 4 we received $# : $* "     # Show what received
             return 1                                                   # Return Error to caller
    fi
    RC=0                                                                # Function Return Code

    # Save Input Parameters Received (After Removing leading and trailing spaces).
    maddr=$(echo "$1" |awk '{$1=$1;print}')                             # Del Leading/Trailing space
    msubject="$2"                                                       # Subject of Email
    mbody="$3"                                                          # Body of the email.
    attachfile=""                                                       # Clear attachment field
    if [ $# -gt 3 ] ; then attachfile="$4" ; fi                         # Save attachments name(s)


    # Show Debug information if LIB_DEBUG is set to 5 or more
    if [ "$LIB_DEBUG" -gt 4 ] 
         then sadm_write_log "1- Email sent to : ${maddr}" 
              sadm_write_log "2- Email subject : ${msubject}" 
              sadm_write_log "3- Email body    : ${mbody}" 
              sadm_write_log "4- Attachment    : ${attachfile}" 
    fi

    # Check if the '$mbody' is a : 
    #   - Filename that exist', if so it's ok, continue.
    #   - If it's not a file, write the text in '$mbody" to a file, will become the body of email
    if [[ ! -f "$mbody" || ! -r "$mbody" ]]                             # Body not a readable file 
        then EMAIL_BODY=$(mktemp -q "${SADM_TMP_DIR}/$SADM_INST}_XXX")  # Temp file for email body
             echo -e "$mbody" > $EMAIL_BODY                             # Create $EMAIL_BODY file
             mbody=$EMAIL_BODY                                          # $mbody is now a filename
    fi                                                                  


    # Body File ($3) can be a file containing the body or a string containing the body text.
    # If not a file, move the text to a file and make that file the body of the email.
    if [[ ! -f "$mbody" ]]                                              # if Body is not a file 
        then wb="${SADM_TMP_DIR}/${SADM_INST}.$$"                       # Work Email body file
             if [[ -f "$wb" ]] ; then rm -f "$wb" ;fi                   # If file exist remove it
             echo -e "$mbody" > $wb                                     # Output string to file
             mbody=$wb                                                  # mbody name is now workfile
    fi                                                                  
                                                             
    # Verify if file attachment specified exist and prepare to send (-a attachfile -a attachfile) 
    # Mail with more than one attachment must have comma to separate them.
    opt_a=""                                                            # Clear attachment option 
    if [[ -n "$attachfile" ]]                                           # Field empty ?
        then if [ $(expr index "$attachfile" ,) -ne 0 ]                 # Comma=Multiple attachments
                then for file in ${attachfile//,/ }                     # Process all Attachments
                        do                              
                        if [[ -f "$file" ]]                             # If attachment exist
                            then opt_a+=" -a $file "                    # Add option -a with attach.    
                            else emsg="Attachment file '$file' doesn't exist."
                                 echo "[ WARNING ] $emsg" >> $mbody
                        fi
                        done
                        cat "$mbody" | $SADM_MUTT -e "set from=$maddr" -s "$msubject" $opt_a \-\- "$maddr"  >>$SADM_LOG 2>&1
                        RC=$?
                else if [[ -f "$attachfile" ]] 
                        then opt_a=" -a $attachfile " 
                        else emsg="Attachment file '$attachfile' doesn't exist."
                             echo "[ WARNING ] $emsg" >> $mbody
                     fi 
                     cat "$mbody" | $SADM_MUTT -e "set from=$maddr" -s "$msubject" "$maddr" -a "$attachfile" >>$SADM_LOG 2>&1 
                     RC=$?
             fi
        else cat "$mbody" | $SADM_MUTT -e "set from=$maddr" -s "$msubject" "$maddr" >>$SADM_LOG 2>&1
             RC=$?
    fi 
                
    return $RC
} 





# --------------------------------------------------------------------------------------------------
# Create a system lock file for the received system name.
# This function is used to create a ($LOCK_FILE) for the system received as a parameter.
# When the lock file exist "${SADMIN}/tmp/$(hostname -s).lock" for a system, no error or warning is 
# reported (No alert, No notification) to the user (on monitor screen) until the lock file is 
# deleted, either by calling the "sadm_unlock_system" function or if the lock file time stamp 
# exceed the number of seconds set by $SADM_LOCK_TIMEOUT then then ($LOCK_FILE) would be 
# automatically by "sadm_check_system_lock" function.
#
# Input Parameters :
#   1) Name of the system to lock (Required)
#   2) Description of why, you want to lock the system (Optional) 
#      If not specified, the script name ($SADM_INST) is used.
#
# Return Value : 
#   0) System Lock file was created successfully
#   1) System Lock file could not be created or updated
# --------------------------------------------------------------------------------------------------
sadm_lock_system()
{    
    if [ $# -lt 1 ] || [ $# -gt 2 ] 
        then sadm_write_err "[ ERROR ] Function '$FUNCNAME' invalid number of argument(s)."
             sadm_write_err "Should be 1 or 2 but we received $# : $* " # Show what received
             return 1                                                   # Return Error to caller
    fi

    # Manage parmeter(s) received.
    SNAME="$1"                                                          # Name of system to lock
    if [ $# -eq 2 ]                                                     # Second parameter specified
        then LOCK_MESS="$2"                                             # Mesg receive as parameter
        else LOCK_MESS="System '$SNAME' lock while '$SADM_INST' is running."
    fi 

    # Refuse to lock if already lock or create the system lock file
    LOCK_FILE="${SADM_BASE_DIR}/${SNAME}.lock"                          # System Lock file name
    if [ -f "$LOCK_FILE" ]                                              # If lock file present
        then sadm_write_err "[ ERROR ] System '$SNAME' is already lock."
             sadm_write_err "  - Lock file already exist '$LOCK_FILE'."
             sadm_write_err "  - Lock file content : $(sadm_show_lock "$SNAME")."
             return 1
        else echo "$LOCK_MESS" > "$LOCK_FILE"                           # Write reason why to lock  
             if [ $? -ne 0 ]                                            # Error while writing to file
                then sadm_write_err "[ ERROR ] Can't write to lock file '$LOCK_FILE'."
                     return 1                                           # Return Error to caller
             fi
             sadm_write_log "[ OK ] System '$SNAME' is now lock."  
    fi 
    if [ $(id -u) -eq 0 ] 
        then chown ${SADM_USER}:${SADM_GROUP} ${LOCK_FILE} 
             chmod 0664 "$LOCK_FILE" 
    fi

    return 0
} 



# --------------------------------------------------------------------------------------------------
#
# sadm_show_lock()
#
#   String=$(sadm_show_lock "hostname") 
#
# Show the content of the system lock file for the received system name.
#
# Input Parameter :
#   1) Name of the system locked.
#
# Return Value : 
#  The content of the log file is echo to standard output
#   0) Show system Lock file content was successfully
#   1) Lock file is not present or could not be shown.
# --------------------------------------------------------------------------------------------------
sadm_show_lock()
{
    if [ $# -ne 1 ] 
        then sadm_write_err "[ ERROR ] Function '${FUNCNAME}' received an invalid number of argument."
             sadm_write_err "Should be 1 but we received $# : $* "      # Show what received
             return 1                                                   # Return Error to caller
    fi

    SNAME=$1                                                            # Save System Name to verify
    LOCK_FILE="${SADM_BASE_DIR}/${SNAME}.lock"                          # System Lock file name
 
    if [ -r "$LOCK_FILE" ]
        then LOCK_MSG=$(cat $LOCK_FILE)
             echo "$LOCK_MSG"
             return 0
        else #echo "" 
             return 1
    fi 
} 





# --------------------------------------------------------------------------------------------------
# sadm_unlock_system()
#
# Remove the lock file for the received system name.
#
# This function is used to remove a ($LOCK_FILE) for the system received as a parameter.
# When the lock file exist "${SADMIN}/tmp/$(hostname -s).lock" for a system, no error or warning is 
# reported (No alert, No notification) to the user (on monitor screen) until the lock file is 
# deleted, either by calling the "sadm_unlock_system" function or if the lock file time stamp 
# exceed the number of seconds set by $SADM_LOCK_TIMEOUT then then ($LOCK_FILE) would be 
# automatically by "sadm_check_system_lock" function.
#
# Input Parameters :
#   1) Name of the system to remove the lock file ("${SADMIN}/tmp/$(hostname -s).lock") 
#
# Return Value : 
#   0) System Lock file was remove successfully
#   1) System Lock file could not be removed 
# --------------------------------------------------------------------------------------------------
sadm_unlock_system() {

    if [ $# -ne 1 ] 
        then sadm_write_err "[ ERROR ] Function ${FUNCNAME} invalid number of argument."
             sadm_write_err "  - Should be 1 but it received $# : '$*'" # Show what received
             return 1                                                   # Return Error to caller
    fi

    SNAME=$1                                                            # Save System Name to unlock
    LOCK_FILE="${SADM_BASE_DIR}/${SNAME}.lock"                          # System Lock file name

    if [ -f "$LOCK_FILE" ]                                              # Lock file exist ?
        then rm -f ${LOCK_FILE} >/dev/null 2>&1                         # Delete Lock file 
             if [ $? -eq 0 ]                                            # no error while updating
                then sadm_write_log "[ OK ] System '$SNAME' is now unlock."
                else sadm_write_err "[ ERROR ] Unlocking '${SNAME}' - Can't remove '${LOCK_FILE}'" 
                     return 1                                            # Set Return Value (Error)
             fi
        else sadm_write_log "[ OK ] System '$SNAME' unlocked (wasn't lock)."
    fi 


    # We can need to remove the (.rpt) files that will remove lock mnessage in web monitor page.
    RPT_LOCAL="${SADM_RPT_DIR}/${SNAME}_${SADM_INST}.rpt"               # SADMIN Server Local RPT
    if [ -f "$RPT_LOCAL" ] ;then rm -f "$RPT_LOCAL" >/dev/null 2>&1 ;fi # Remove Local RPT file

    RPT_GLOBAL="${SADM_WWW_RPT_DIR}/${SNAME}_${SADM_INST}.rpt" 
    if [ -f "$RPT_GLOBAL" ] ;then rm -f "$RPT_GLOBAL" >/dev/null 2>&1 ;fi # Remove Global RPT file

    return 0                                                            # Return to caller 
} 




# This function is used to check if a ($LOCK_FILE) exist for the system received as a parameter.
# When the lock file exist "${SADMIN}/tmp/$(hostname -s).lock" for a system, no monitoring error 
# or warning is reported (No alert, No notification) to the user (on monitor screen) until the 
# lock file is deleted.
# 
# If the lock file exist, this function also check the creation date & time of it.
# SADMIN Global variable ($SADM_LOCK_TIMEOUT) set the maximum number of seconds a lock file can 
# exist. If the lock file time stamp exceed the number of seconds set by $SADM_LOCK_TIMEOUT the 
# ($LOCK_FILE) is deleted and a return value of 0 is returned to the caller.
#
# When we start the O/S Update is started on a remote system and we want to 
# stop monitoring that server while the script is running (It could reboot), we create a 
# ($LOCK_FILE) on the SADMIN Server. 
# This suspend monitoring of the system while the O/S update is running.
#
# Input Parameters :
#   1) Name of the system to verify 
#
# Return Value : 
#   0) System is not lock
#   1) System is Lock.
# --------------------------------------------------------------------------------------------------
#
sadm_lock_status() {

    if [ $# -ne 1 ] 
        then sadm_write_err "[ ERROR ] Function ${FUNCNAME} invalid number of argument."
             sadm_write_err "  - Should be 1 but we received $# : $* "
             return 1                                                   # Return Error to caller
    fi

    SNAME=$1                                                            # Save System Name to verify
    RC=0                                                                # Default Return Code
    LOCK_FILE="${SADM_BASE_DIR}/${SNAME}.lock"                          # System Lock file name

    if [ -r "$LOCK_FILE" ]                                              # Lock file exist ?
        then RC=1                                                       # When Lock Return Code to 1
        else RC=0                                                       # Not Lock Return Code to 0
    fi 
    return $RC                                                            # Return no lockfile
}  


# --------------------------------------------------------------------------------------------------
#
# sadm_upd_rpt(hostname,rpt_file)
#
#   String=$(sadm_show_lock "hostname") 
#
# Show the content of the system lock file for the received system name.
#
# Input Parameter :
#   1) Name of the system locked.
#
# Return Value : 
#  The content of the log file is echo to standard output
#   0) Show system Lock file content was successfully
#   1) Lock file is not present or could not be shown.
# --------------------------------------------------------------------------------------------------
sadm_upd_rpt()
{



#    # Create RPT line to inform user that the system is lock
#    RPT_OS="$(sadm_get_ostype)"                                        # Get the O/S type of remote
#    RPT_DATE=$(date "+%Y.%m.%d")                                       # Report Date in YYYY.MM.DD                              
#    RPT_TIME=$(date "+%H:%M:%S")                                       # Report Time in HH:MM
#    RPTLINE="Info;${SNAME};${RPT_DATE};${RPT_TIME};${RPT_OSNAME}"      # Build Report Line
#    RPTLINE="${RPTLINE};"SCRIPT";${LOCK_MESS};${SADM_WARNING_GROUP};${SADM_INFO_GROUP};"  
#
#    # Update the Local & Global (www) RPT files.
#    RPT_LOCAL="${SADM_RPT_DIR}/${SNAME}_${SADM_INST}.rpt"              # SADMIN Server Local RPT
#    echo "$RPTLINE" > "$RPT_LOCAL"                                     # Local $SADMIN/dat/rpt rpt
#    if [ $? -ne 0 ]                                                    # Error writing to file
#       then sadm_write_err "[ ERROR ] Couldn't write description to '$RPT_LOCAL'."
#            SADM_EXIT_CODE=1                                           # Return Error to caller
#    fi
#
#    RPT_GLOBAL="${SADM_WWW_RPT_DIR}/${SNAME}_${SADM_INST}.rpt" 
#    echo "$RPTLINE" > "$RPT_GLOBAL"                                    # $SADMIN/www/dat/hostname/rpt
#    if [ $? -ne 0 ]                                                    # Error while writing to file
#       then sadm_write_err "[ ERROR ] Couldn't write description to '$RPT_GLOBAL'."
#            SADM_EXIT_CODE=1                                        # Return Error to caller
#    fi
#
    return 0 

}







# Check if new variables added with new version are in the sadmin.cfg file
# If they are not they will be added here.
# --------------------------------------------------------------------------------------------------
sadmin_cfg_update() {


    grep -q "SADM_VM_EXPORT_NFS_SERVER" $SADM_CFG_FILE
    if [ $? -ne 0 ] 
        then 
        ( cat <<'EOF'
#----------------------------------------------------------------------------
# Virtual Box Machine Backup (OVA) Options
#----------------------------------------------------------------------------
# SADM_VM_EXPORT_NFS_SERVER: 
#   NFS Server name where the Virtual Machine will be exported.
# SADM_VM_EXPORT_NFS_SERVER_VER: 
#   NFS version (3 or 4) to use to mount the export mount point (default 3).
# SADM_VM_EXPORT_MOUNT_POINT:
#   NFS mount point where the export files are stored on NFS Server.
# SADM_VM_EXPORT_TO_KEEP:
#   Number of export directory per VM to keep at all time.
#   The oldest export directory is deleted when this number is exceeded.
# SADM_VM_EXPORT_INTERVAL:
#   When no 'export' is done for more than 'SADM_VM_EXPORT_INTERVAL' days, 
#   the VM status page will highlight this fact with a different color.
#   (Default is 14 days).
# SADM_VM_EXPORT_ALERT:
#   Y = Issue an alert when export interval is exceeded.
#   N = Don't send an alert when export interval is exceeded (Default).
# SADM_VM_USER: 
#   Username that is assigned to the 'vboxusers' user group.
# SADM_VM_STOP_TIMEOUT: 
#   Seconds given to stop a VM using the acpi shutdown, before issuing a poweroff.
# SADM_VM_START_INTERVAL: 
#   When you decide start all VMs, this is the number of seconds we sleep 
#   before starting the next one.
# SADM_VM_EXPORT_DIF:
#   To catch your attention, when VM export size differ than the previous
#   one by more than 25% (for example) it will be hightlighted on the 
#   'Export Status' web page. Default is 25 (25%).
# SADM_VM_EXPORT_SCRIPT: 
#   Name of the script that will perform the Virtual Machine export.
#
#----------------------------------------------------------------------------
SADM_VM_EXPORT_NFS_SERVER      = batnas.maison.ca
SADM_VM_EXPORT_NFS_SERVER_VER  = 3 
SADM_VM_EXPORT_MOUNT_POINT     = /volume1/backup/backup_vm/virtualbox_exports
SADM_VM_EXPORT_TO_KEEP         = 2
SADM_VM_EXPORT_INTERVAL        = 21 
SADM_VM_EXPORT_ALERT           = Y 
SADM_VM_USER                   = jacques
SADM_VM_STOP_TIMEOUT           = 60
SADM_VM_START_INTERVAL         = 30
SADM_VM_EXPORT_DIF             = 25
SADM_VM_EXPORT_SCRIPT          = sadm_vm_export.sh

EOF
) >> $SADM_CFG_FILE
    fi 


# Add New variable 'SADM_DAYS_HISTORY' & 'SADM_MAX_ARC_LINE' to sadmin.cfg, if not in yet.
    grep -q "SADM_DAYS_HISTORY" $SADM_CFG_FILE
    if [ $? -ne 0 ] 
        then 
        ( cat <<'EOF'

#----------------------------------------------------------------------------
# Number of days to keep an alert in the History File ($SADM_ALERT_HIST).
# When alert become older the 'SADM_DAYS_HISTORY' they are moved to the alert
# archive file ($SADM_ALERT_ARC).
# (Default 14 days) 
#----------------------------------------------------------------------------
SADM_DAYS_HISTORY = 14



#----------------------------------------------------------------------------
# Maximum of lines to keep in the alert archive file ($SADM_ALERT_ARC).
# Default is 1000 lines
#----------------------------------------------------------------------------
SADM_MAX_ARC_LINE = 1000

EOF
) >> $SADM_CFG_FILE
    fi 



# Add New variable 'SADM_PWD_RANDOM' to sadmin.cfg, if not in yet.
    grep -q "SADM_PWD_RANDOM" $SADM_CFG_FILE
    if [ $? -ne 0 ] 
        then 
        ( cat <<'EOF'


#----------------------------------------------------------------------------
# SADM_PWD_RANDOM: 
# - If set to 'Y' and the SADM_USER password expire, it will automatically set a 
#   random password to SADM_USER, and change some of the 'SADM_USER' user setting :
#   'chage -m 5 -M 30 -W 10 -E -1 -I -1 $SADM_USER'
#
#   To unlock user, 5 days before change again, password is valid for 30 days, 
#   Warn 10 days before expire, set account expire and password inactive to 'never'. 
#   If set to 'N' then if the password expire or the account lock, an error
#   will be reported by sadm_housekeeping_client.sh' script.
#----------------------------------------------------------------------------
SADM_PWD_RANDOM = N

EOF
) >> $SADM_CFG_FILE
    fi 
    
}








# Things to do when the Library is source - Initialize SADMIN Library
# --------------------------------------------------------------------------------------------------
   
    SADM_STIME=`date "+%C%y.%m.%d %H:%M:%S"`                            # Save Startup Date & Time
    if [[ "${BASH_SOURCE[0]}" == "${0}" ]]                              # If invoke from cmdline
        then printf "\n$SADM_STIME Loading SADMIN Shell Library ..."    # Show reference point #1
    fi


    # Make Sure /etc/environment exist and is readable, if not we can't continue.
    if [ ! -r "$SADM_ETCENV" ]                                          # /etc/environment not there
        then printf "\n\n[ ERROR ] File '$SADM_ETCENV' is missing & required."
             printf "\nCan't continue, aborting."                       # We are aborting
             printf "\nFor more info: https://sadmin.ca/sadm-section/#environment \n"
             exit 1                                                     # Exit shell with error
    fi 


    # Make Sure 'SADMIN' Directory Declaration Exist In /etc/environment.
    grep "SADMIN=" $SADM_ETCENV >/dev/null 2>&1                         # Do Env.File include SADMIN
    if [ $? -ne 0 ] ; then echo "SADMIN=$SADMIN" >> $SADM_ETCENV ; fi   # Then add it to the file



    # Load the SADMIN configuration file $SADMIN/cfg/sadmin.cfg and set the SADMIN Global variables.
    if [[ "${BASH_SOURCE[0]}" == "${0}" ]]                              # If invoke from cmdline
        then printf "\n$(date "+%C%y.%m.%d %H:%M:%S") Loading $SADM_CFG_FILE ..."
    fi
    sadm_load_config_file                                               # Load sadmin.cfg file


    # Update SADMIN configuration if needed, when new variables are added with new version, 
    # they will be added to the sadmin.cfg file here.
    if [[ "${BASH_SOURCE[0]}" == "${0}" ]]                              # If invoke from cmdline
        then printf "\n$(date "+%C%y.%m.%d %H:%M:%S") Updating $SADM_CFG_FILE ..."
    fi
    sadmin_cfg_update                                                   # New Stuff was added to cfg


    # Load the path of commands used in SADMIN
    if [[ "${BASH_SOURCE[0]}" == "${0}" ]]                              # Library invoke directly
        then printf "\n$(date "+%C%y.%m.%d %H:%M:%S") Loading command path ..."
    fi
    sadm_load_cmd_path                                                  # Load Cmd Path Variables

    export SADM_OS_FAMILY="$(sadm_get_os_family)"                       # Uppercase DEBIAN or REDHAT

    # Build SSH command according to Path and Port used
    #export SADM_SSH_CMD="${SADM_SSH} -qnp ${SADM_SSH_PORT}"             # SSH Command to SSH CLient
    #if [[ "${BASH_SOURCE[0]}" == "${0}" ]]                              # Library invoke directly
    #    then printf "\n$(date "+%C%y.%m.%d %H:%M:%S") Library Loaded ...\n\n"
    #fi

