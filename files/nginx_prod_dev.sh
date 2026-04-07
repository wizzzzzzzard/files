#!/bin/bash


usage(){
    local environment_state=$1
    if [ -z "$environment_state" ]; then
       echo "Provide the environment prod or dev"
       echo "Usage: bash $0 <environment_state>"
       exit 1
    fi
}

nginx_files(){
    local HTML_SOURCE=$1
    local NGINX_CONF_SOURCE=$2
    local NGINX_CONF_NAME=$3
    local my_site="mysite"
    local my_site_path="/var/www/$my_site"
    local nginx_site_available="/etc/nginx/sites-available/$my_site"
    local nginx_enable="/etc/nginx/sites-enabled/"
    local conf_file=$(basename "$NGINX_CONF_SOURCE")
    # Copy website files to the Nginx web root
    cp $HTML_SOURCE/* $my_site_path

    # Rename html file to index.html
    mv $my_site_path/*_index.html $my_site_path/index.html 

    # Copy the Nginx configuration file to the 'sites-available' directory
    cp $NGINX_CONF_SOURCE $nginx_site_available/my-site

    # Create a symbolic link in 'sites-enabled'
    ln -s $nginx_site_available/my-site $nginx_enable 
    #ln -s $NGINX_CONF_NAME $nginx_enable
    rm $nginx_enable/default
}

nginx_env(){
    local environment_state="$1"
    local copy_path=$(dirname "$0")
    local html_path="$copy_path/html"
    local nginx_config_path="$copy_path/nginx-config"
    local nginx_site_available="/etc/nginx/sites-available"
    local NGINX_CONF_NAME="$nginx_site_available/mysite"
    local html_www="/var/www/mysite"
    mkdir $NGINX_CONF_NAME
    mkdir $html_www
    
    if [ "$environment_state" == "prod" ]; then
       local HTML_SOURCE="$html_path/prod/"
       local NGINX_CONF_SOURCE="$nginx_config_path/my-site-prod.conf"
       nginx_files $HTML_SOURCE $NGINX_CONF_SOURCE $NGINX_CONF_NAME
    elif [ "$environment_state" == "dev" ]; then
       local HTML_SOURCE="$html_path/dev/"
       local NGINX_CONF_SOURCE="$nginx_config_path/my-site-dev.conf"
       nginx_files $HTML_SOURCE $NGINX_CONF_SOURCE $NGINX_CONF_NAME
    else
       echo "Provide proper environment"
       exit 1    
    fi
}


#####Main#####
user_input=$1
usage $user_input
nginx_env $user_input