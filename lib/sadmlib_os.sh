#!/usr/bin/env bash
# --------------------------------------------------------------------------------------------------
#  Author:    Jacques Duplessis
#  Title      sadmlib_os.sh
#  Date:      December 2023
#  Synopsis:  Include functions to interact with the O/S and its package manager.
#
# --------------------------------------------------------------------------------------------------
# Description
# This file is not a stand-alone shell script, it provides functions to your script that source it.
#
# Note : All scripts (Shell,Python,php), configuration file and screen output are formatted to 
#        have and use a 100 characters per line. Comments in script always begin at column 73. 
#        You will have a better experience, if you set screen width to have at least 100 Characters.
# 
# --------------------------------------------------------------------------------------------------
# CHANGE LOG
# 
#@2026_12_01 lib v0.01.01 Initial working version
#@2026_12_01 lib v0.01.01 Add function 'sadm_refresh_apt_cache()', refresh Debian apt Cache
# --------------------------------------------------------------------------------------------------




# Script Global Variables Definitions
# --------------------------------------------------------------------------------------------------
export sadmlib_os_ver="00.01.01"                                               # This Library Version




# --------------------------------------------------------------------------------------------------
# On System that are running an O/S that is Part on the Debian Family, with update 'apt' cache.
# --------------------------------------------------------------------------------------------------
sadm_refresh_apt_cache()
{
    package_bin=$(basename $(for cmd in dpkg rpm pacman apk xbps-install; do command -v $cmd && break; done))
    if [[ "$SADM_QUIET" != "N" ]]; then
        printf "${YELLOW}${BOLD}Refreshing list of available '$package_bin' packages.${NORMAL}"
    fi 
    if [[ "$package_bin" == "apt" ]]                                    # Only on Debian Family
        then printf "   - Running 'apt update'"
             apt update >> $SADM_LOG 2>&1                               # Get Package List From Rep
             RC=$?                                                      # Save Exit Return Code
             if [[ "$RC" -eq 0 ]]                                       # atp cache was refresh OK
                 then msg="[ OK ] The 'apt' cache is now refreshed."    # Show user
                 else msg="[ ERROR ] When running 'apt update' we got some error(s)."
             fi
             printf "$msg"
    fi 
    return $RC
}


#===================================================================================================
# Add EPEL Repository on Redhat / CentOS 8 (but do not enable it)
#===================================================================================================
add_epel_8_repo()
{

    if [ "$SADM_OSNAME" = "REDHAT" ] 
        then printf "Enable 'codeready-builder' EPEL repository ...\n" |tee -a $SLOG
             printf "subscription-manager repos --enable codeready-builder-for-rhel-8-$(arch)-rpms " |tee -a $SLOG 
             subscription-manager repos --enable codeready-builder-for-rhel-8-$(arch)-rpms >>$SLOG 2>&1 
             if [ $? -ne 0 ]
                then printf "[ ERROR ] Couldn't enable 'codeready-builder' EPEL repository." |tee -a $SLOG
                     return 1 
                else printf " [ OK ]" |tee -a $SLOG
             fi 
        else printf "Enable 'powertools' repository ...\n" |tee -a $SLOG
             printf "    - dnf config-manager --set-enabled powertools " | tee -a $SLOG 
             dnf config-manager --set-enabled powertools   >>$SLOG 2>&1 
             if [ $? -ne 0 ]
                then printf "[ ERROR ] Couldn't enable 'powertools' repository." | tee -a $SLOG
                     return 1 
                else printf " [ OK ]" |tee -a $SLOG
             fi 
    fi 

    if [ "$SADM_OSNAME" = "REDHAT" ] 
       then printf "dnf -y install https://dl.fedoraproject.org/pub/epel/epel-release-latest-8.noarch.rpm\n" >>$SLOG 2>&1
            dnf -y install https://dl.fedoraproject.org/pub/epel/epel-release-latest-8.noarch.rpm >>$SLOG 2>&1
            if [ $? -ne 0 ]
               then printf "[ WARNING ] Couldn't enable EPEL 8 repository" |tee -a $SLOG
                    return 1
               else printf "[ OK ]" |tee -a $SLOG
            fi 
    fi

    if [ "$SADM_OSNAME" = "CENTOS" ] 
       then printf "dnf -y install dnf install epel-release epel-next-release\n"  >>$SLOG 2>&1
            dnf -y install dnf install epel-release epel-next-release >>$SLOG 2>&1 
            if [ $? -ne 0 ]
               then printf "[ WARNING ] Couldn't enable EPEL 8 repositories" |tee -a $SLOG
                    return 1
               else printf "[ OK ] Enable EPEL 8 repositories" |tee -a $SLOG
            fi 
    fi

    if [ "$SADM_OSNAME" = "ALMA" ] || [ "$SADM_OSNAME" = "ROCKY" ]
       then printf "dnf -y install epel-release"
            dnf -y install epel-release >>$SLOG 2>&1 
            if [ $? -ne 0 ]
               then printf "[ WARNING ] Couldn't enable EPEL 8 repository" |tee -a $SLOG
                    return 1
               else printf "Enable EPEL 8 repository [ OK ]" |tee -a $SLOG
            fi 
    fi

    #printf "Disabling EPEL Repository (yum-config-manager --disable epel) " |tee -a $SLOG
    #dnf config-manager --disable epel >/dev/null 2>&1
    #if [ $? -ne 0 ]
    #   then printf "Couldn't disable EPEL for version $W_OSVERSION" | tee -a $SLOG
    #        return 1
    #   else printf "[ OK ]" |tee -a $SLOG
    #fi 
}


#===================================================================================================
# Add EPEL Repository on Redhat / CentOS 9 (but do not enable it)
#===================================================================================================
add_epel_9_repo()
{

    case "$SADM_OS_NAME" in 
        "ROCKY" | "ALMA" | "CENTOS" )

            # Install 'crb' (Code Ready Builder) 
             dnf repolist enabled | grep -q "^crd "                     # Check crb already enable
             if [ $? -ne 0 ]                                            # If not enable
                then write_log "Enable 'crb' EPEL repository on $OS_NAME ..."
                     dnf config-manager --set-enabled crb 
                     if [ $? -ne 0 ]
                        then write_err "[ ERROR ] Couldn't enable 'crb' repository."
                             return 1 
                        else write_log "[ OK ] Repository 'crb' is now enable."
                     fi
                else write_log "Repository 'crb' already enable."
             fi 
             
            # Install epel repository 
            dnf repolist enabled | grep -q "^epel "                    # Check epel already enable
            if [ $? -ne 0 ]  
                then write_log "Install epel-release on $OS_NAME v${SADM_OS_VERSION} ..." 
                     dnf -y install epel-release
                     if [ $? -ne 0 ]
                        then write_err "[ ERROR ] Adding epel-release v${SADM_OS_VERSION} repository."
                             return 1 
                        else write_log "[ OK ] Repository 'epel-release' v${SADM_OS_VERSION} is now enable."
                             dnf config-manager --enable epel
                     fi
                else write_log "Repository 'epel' v${SADM_OS_VERSION} already enable."
            fi
            ;;

        # Install epel-next repository only on CentOS 
        "CENTOS" ) 
                dnf repolist enabled | grep -q "^epel-next "               # epel-next already enable?
                if [ $? -ne 0 ]  
                   then write_log "Install epel-next-release on $OS_NAME v${SADM_OS_VERSION} ..." 
                        dnf -y install epel-next-release
                        if [ $? -ne 0 ]
                           then write_err "[ ERROR ] Adding 'epel-next' v${SADM_OS_VERSION} repository."
                                return 1 
                           else write_log "[ OK ] Repository 'epel-next' v${SADM_OS_VERSION} is now enable."
                        fi
                        dnf config-manager --enable epel-next              # Make sure it's enable
                   else write_log "Repository 'epel-next' v${SADM_OS_VERSION} already enable."
                fi
                return 0 
                ;;

        # Install codeready-builder & epel-release-latest repositories
        "REDHAT" ) 
                dnf repolist enabled | grep -q "^codeready-builder-for-rhel-9" # Repo already configure
                if [ $? -ne 0 ]  
                   then subscription-manager repos --enable codeready-builder-for-rhel-9-$(arch)-rpms >>$SLOG 2>&1 
                        if [ $? -ne 0 ]
                           then write_err "[ ERROR ] Subscribing to 'codeready-builder-for-rhel-9-$(arch)-rpms'."
                                return 1 
                           else write_log "[ OK ] Repository 'codeready-builder-for-rhel-9-$(arch)-rpms' is now enable."
                        fi
                   else write_log "[ OK ] Repository 'codeready-builder-for-rhel-9-$(arch)-rpms' is already installed."
                        return 0
                fi 

                dnf repolist enabled | grep -q "^rhel-9-for-x86_64-baseos" # Repo already configure
                if [ $? -ne 0 ]  
                   then write_log "Installing 'epel-release-latest-9.noarch.rpm' CentOS/Redhat v9 ..." 
                        dnf -y install https://dl.fedoraproject.org/pub/epel/epel-release-latest-9.noarch.rpm >>$SLOG 2>&1
                        if [ $? -ne 0 ]
                           then write_err "[ ERROR ] Adding 'epel-release-latest-9.noarch.rpm' v9 repository."
                                return 1 
                           else write_log"[ OK ] Repository 'rhel-9-for-x86_64-baseos' installed." 
                        fi
                   else write_log "Repository 'rhel-9-for-x86_64-baseos' is already enable."
                sadm write_log "Repository 'rhel-9-for-x86_64-baseos' is already enable."
                fi
                ;;
    esac
    return 0
}



#===================================================================================================
# Install EPEL Repository on / Redhat / CentOS / Rocky / Alma 
# Install Fusion repository on Fedora 
#
#===================================================================================================
add_epel_repo()
{
        set -x 
    SADM_OS_FAMILY=$(sadm_get_os_family)                                # Return DEBIAN or REDHAT
    if [[ "$SADM_OS_FAMILY" != "REDHAT" ]] 
        then write_log "No Repository for '$SADM_OS_NAME' of '$SADM_OS_FAMILY' family." 
             return 1
    fi
    
    sadm_write_log "${YELLOW}${BOLD}Checking for EPEL V$SADM_OS_MAJORVER repository for '$SADM_OS_NAME'.${NORMAL}"
    
#    # If not Red Hat or CentOS, just return to caller 
#    if [ "$OS_NAME" != "REDHAT" ] && [ "$OS_NAME" != "CENTOS" ] && \
#       [ "$OS_NAME" != "ALMA"   ] && [ "$OS_NAME" != "ROCKY"  ]
#        then write_log "No EPEL repository for '$OS_NAME'." 
#             return 1
#    fi
    error_count=0

    # Add EPEL repository on Redhat, CentOS, Rocky and Alma Linux 
    case "$SADM_OS_MAJORVER" in 

        8)  add_epel_8_repo 
            if [ $? -ne 0 ]
               then sadm_write_err "[Error] Adding EPEL $W_OSVERSION repository."
                    ((error_count++))
            fi 
                    ;;
        9)  add_epel_9_repo 
            if [ $? -ne 0 ]
                then sadm_write_err "[Error] Adding EPEL $W_OSVERSION repository."
                     ((error_count++))
            fi
            ;;
        *)  sadm_write_err "[Error] EPEL $W_OSVERSION is not supported yet."
            ((error_count++))
            ;;
    esac

    # On Fedora install rpmfusion repositories (free and non-free release)
    if [ "$SADM_OS_NAME" = "FEDORA"] 
        then dnf install https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm
             if [ $? -ne 0 ]
                 then sadm_write_err "[Error] Adding EPEL $W_OSVERSION repository."
                      ((error_count++))
                      break
             fi
             dnf install https://download1.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
             if [ $? -ne 0 ]
                 then sadm_write_err "[Error] Adding EPEL $W_OSVERSION repository."
                      ((error_count++))
                      break
             fi
    fi 

    return "$error_count"
}





# --------------------------------------------------------------------------------------------------
# Things to do when first called
# --------------------------------------------------------------------------------------------------
    if [[ "${BASH_SOURCE[0]}" == "${0}" ]]                              # Library invoke directly
       then printf "\n$(date "+%C%y.%m.%d %H:%M:%S") Loading Library\n" # Show reference point #1
    fi
