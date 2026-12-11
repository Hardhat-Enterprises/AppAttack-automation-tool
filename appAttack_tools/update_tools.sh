#!/bin/bash

# Function to check for updates
check_updates() {
    while true; do
        read -p "Do you want to check for updates? (y/n): " check_updates
        case "$check_updates" in
            [Yy])         
                log_message "Checking for updates..."
                local tool_directory=$(pwd)

                #apt managed updates
                if sudo apt update -qq --error-on=any > /dev/null 2>&1; then
                    log_message "apt package list updated successfully."

                    update_tool_dpkg metasploit-framework
                    update_tool_dpkg john
                    update_tool_dpkg sqlmap
                    update_tool_dpkg bandit
                    update_tool_dpkg nmap
                    update_tool_dpkg nikto
                    update_tool_dpkg legion
                    update_tool_dpkg wapiti
                    update_tool_dpkg zaproxy
                    #update_tool_dpkg miranda
                    update_tool_dpkg subfinder
                    update_tool_dpkg httpx-toolkit
                    update_tool_dpkg hydra
                    update_tool_dpkg enum4linux
                    update_tool_dpkg whatweb
                    update_tool_dpkg reaver
                    update_tool_dpkg gobuster
                    update_tool_dpkg ncrack
                    update_tool_dpkg aircrack-ng
                else
                    log_message "apt package list failed to update. Skipping apt managed updates."
                fi         

                # Independently managed updates
                update_brakeman

                cd "$tool_directory"

            # Display success message
                echo -e "${GREEN}Update check complete. See log for details.${NC}"
                return 0 ;;
            
            [Nn]) 
                echo -e "${YELLOW}Skipping updates check.${NC}"
                return 1 ;;
            *)
                echo "Please answer 'y' or 'n'."
                ;;
        esac
    done
}

update_tool_dpkg() {
    local name="$1"
    local current_version
    local latest_version
    local package_status

    # Check whether the apt package is installed
    package_status=$(dpkg-query -W -f='${Status}' "$name" 2>/dev/null) || package_status=

    if [[ "$package_status" != "install ok installed" ]]; then
        echo -e "${MAGENTA}Installing ${name}...${NC}"

        if sudo apt install -y "$name" > /dev/null 2>&1; then
            log_message "${name} installed successfully!"
        else
            log_message "Failed to install ${name}"
            return 1
        fi

    else
        current_version=$(dpkg-query -W -f='${Version}' "$name")
        latest_version=$(apt-cache policy "$name" | awk '/Candidate:/ {print $2}')

        if [[ "$latest_version" == "(none)" ]]; then
            log_message "No available repository version found for ${name}"
            return 1
        fi

        if [[ "$current_version" != "$latest_version" ]]; then
            echo -e "${MAGENTA}Updating ${name}...${NC}"

            if sudo apt install -y "$name" > /dev/null 2>&1; then
                log_message "${name} updated from ${current_version} to ${latest_version}"
            else
                log_message "Failed to update ${name}"
                return 1
            fi
        else
            log_message "${name} is up-to-date (version ${current_version})"
        fi
    fi
}

# Function to update Brakeman (a security scanner for Ruby on Rails applications)
update_brakeman() {
    sudo gem update brakeman > /dev/null 2>&1
    if [ $? -eq 0 ]; then
        log_message "Gems already up-to-date: brakeman"
    else
        log_message "Failed to update brakeman"
    fi
}

# Function to update bettercap
update_bettercap() {
    if ! command -v bettercap &> /dev/null; then
        echo -e "${MAGENTA}Installing Bettercap...${NC}"
        sudo apt update > /dev/null 2>&1
        sudo apt install -y bettercap > /dev/null 2>&1
        log_message "Bettercap installed"
    else
        current_version=$(bettercap --version | awk '{print $2}')
        latest_version=$(curl -s https://github.com/bettercap/bettercap/releases/latest | grep -oP 'v\K[0-9.]+')
        
        if [ "$current_version" != "$latest_version" ]; then
            echo -e "${MAGENTA}Updating Bettercap...${NC}"
            sudo apt remove -y bettercap > /dev/null 2>&1
            curl -L https://github.com/bettercap/bettercap/releases/download/v$latest_version/bettercap_linux_amd64 -o /tmp/bettercap > /dev/null 2>&1
            sudo mv /tmp/bettercap /usr/local/bin/bettercap
            sudo chmod +x /usr/local/bin/bettercap
            log_message "Bettercap updated to version $latest_version"
        else
            log_message "Bettercap is up-to-date (version $current_version)"
        fi
    fi
}

# Function to update scapy
update_scapy() {
    if ! command -v scapy &> /dev/null; then
        echo -e "${MAGENTA}Installing Scapy...${NC}"
        sudo apt update > /dev/null 2>&1
        sudo apt install -y python3-scapy > /dev/null 2>&1
        log_message "Scapy installed"
    else
        current_version=$(scapy --version | awk '{print $2}')
        latest_version=$(pip search scapy | grep -oP '^scapy \(\K[0-9.]+' | head -n 1)

        if [ "$current_version" != "$latest_version" ]; then
            echo -e "${MAGENTA}Updating Scapy...${NC}"
            sudo pip install --upgrade scapy > /dev/null 2>&1
            log_message "Scapy updated to version $latest_version"
        else
            log_message "Scapy is up-to-date (version $current_version)"
        fi
    fi
}

# Function to update Wifiphisher
update_wifiphisher() {
    if ! command -v wifiphisher &> /dev/null; then
        echo -e "${MAGENTA}Installing Wifiphisher...${NC}"
        sudo apt update > /dev/null 2>&1
        sudo apt install -y wifiphisher > /dev/null 2>&1
        log_message "Wifiphisher installed"
    else
        current_version=$(wifiphisher --version 2>&1 | awk '{print $NF}')
        latest_version=$(curl -s https://github.com/wifiphisher/wifiphisher/releases/latest | grep -oP 'v\K[0-9.]+' | head -n 1)

        if [ "$current_version" != "$latest_version" ]; then
            echo -e "${MAGENTA}Updating Wifiphisher...${NC}"
            sudo apt remove -y wifiphisher > /dev/null 2>&1
            git clone https://github.com/wifiphisher/wifiphisher.git /tmp/wifiphisher > /dev/null 2>&1
            cd /tmp/wifiphisher || return 1
            sudo python3 setup.py install > /dev/null 2>&1
            cd ~ || return 1
            sudo rm -rf /tmp/wifiphisher
            log_message "Wifiphisher updated to version $latest_version"
        else
            log_message "Wifiphisher is up-to-date (version $current_version)"
        fi
    fi
}
