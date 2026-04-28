#!/bin/bash

PSQL="psql --username=postgres --dbname=salon -t --no-align -c"

# SHOW SERVICES + VALIDATE SELECTION
while true
do
  echo -e "\n~~~~~ SALON SERVICES ~~~~~"
  echo "$($PSQL "SELECT service_id || ') ' || name FROM services ORDER BY service_id;")"

  echo "Enter a service_id:"
  read SERVICE_ID_SELECTED

  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")

  if [[ -z $SERVICE_NAME ]]
  then
    echo "Invalid service, try again."
  else
    break
  fi
done

# PHONE NUMBER
echo "Enter your phone number:"
read CUSTOMER_PHONE

# CHECK CUSTOMER
CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")

# IF NOT EXIST → INSERT CUSTOMER
if [[ -z $CUSTOMER_NAME ]]
then
  echo "I don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME

  INSERT_CUSTOMER=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
fi

# GET CUSTOMER ID
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")

# TIME
echo "Enter appointment time:"
read SERVICE_TIME

# INSERT APPOINTMENT
INSERT_APPOINTMENT=$($PSQL "
INSERT INTO appointments(customer_id, service_id, time)
VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')
")

# CLEAN OUTPUT (important for tests)
SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED" | xargs)

CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'" | xargs)

# FINAL MESSAGE
echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."