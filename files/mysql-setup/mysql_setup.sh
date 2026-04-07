#!/bin/bash
# A lot of scope in this script. User can modify.

# Define log file location
LOG_FILE="/var/log/mysql_setup.log"

# Redirect stdout and stderr to the log file
exec > >(tee -a "$LOG_FILE") 2>&1

# Log the start of the script
echo "Starting MySQL setup script at $(date)"

user_input(){
    # Ask for MySQL root password, new user, and new user password
    read -p "Enter MySQL root password: " MYSQL_ROOT_PASSWORD
    read -p "Enter new MySQL user: " MYSQL_NEW_USER
    read -p "Enter password for new MySQL user: " MYSQL_NEW_PASSWORD

    # Check if MySQL root password is provided
    if [ -z "$MYSQL_ROOT_PASSWORD" ]; then
        echo "No MySQL root password provided! Exiting..."
        exit 1
    fi
}

service_start(){
    # Start MySQL service
    # starts Nginx as a background process, causing the container to stop when the shell process finishes.
    echo "Starting MySQL service..."
    service mysql start
    # Wait for MySQL to start
    sleep 5
}

add_user(){
    # Set root password using the provided root password
    echo "Setting MySQL root password..."
    mysql -u root -e "ALTER USER 'root'@'localhost' IDENTIFIED WITH 'mysql_native_password' BY '$MYSQL_ROOT_PASSWORD'; FLUSH PRIVILEGES;" -p"$MYSQL_ROOT_PASSWORD"

    # Check if new user and password are provided
    if [ -n "$MYSQL_NEW_USER" ] && [ -n "$MYSQL_NEW_PASSWORD" ]; then
        echo "Creating new user '$MYSQL_NEW_USER' and assigning admin privileges..."
        
        # Create the new user and assign privileges
        mysql -u root -p"$MYSQL_ROOT_PASSWORD" -e "CREATE USER '$MYSQL_NEW_USER'@'%' IDENTIFIED BY '$MYSQL_NEW_PASSWORD';"
        mysql -u root -p"$MYSQL_ROOT_PASSWORD" -e "GRANT ALL PRIVILEGES ON *.* TO '$MYSQL_NEW_USER'@'%' WITH GRANT OPTION;"
        mysql -u root -p"$MYSQL_ROOT_PASSWORD" -e "FLUSH PRIVILEGES;"
    fi

    # Create file .mysql_service
    touch $mysql_service
    # Log script completion
    echo "MySQL setup script completed at $(date)"
}

###Main###
mysql_service="/root/.mysql_service"
# Check if /root/.mysql_service exist or not.
if [ ! -f "$mysql_service" ]; then
    echo "MySQL data directory not found, running setup script..."
    user_input
    service_start
    add_user
    echo "MySQL setup completed."
    # Keep the container running
    tail -f /dev/null
else
    echo "MySQL data directory already exists, skipping setup."
fi

# Ensure the correct permissions for MySQL directories
chown -R mysql:mysql /var/lib/mysql /var/run/mysqld

# Start MySQL server
# starts MySQL as the main process, ensuring the container stays running as long as MySQL is running.
exec mysqld --user=mysql