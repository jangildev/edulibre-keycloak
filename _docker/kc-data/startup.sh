#!/bin/bash

INITED=/data/initialized
LOG_FILE=/opt/keycloak/kc.log

/opt/keycloak/bin/kc.sh start-dev --import-realm > $LOG_FILE 2>&1 &

grep -q 'Listening on: http://0.0.0.0:8080' <(tail -f $LOG_FILE)

# setup
if [ ! -e $INITED ]; then
    if [[ -z $EDULIBRE_TEST ]]; then
        touch $INITED
    fi 

    # create persistent admin account
    /opt/keycloak/bin/kcadm.sh \
        create users \
        -r master \
        -s username=$ADMIN_USERNAME \
        -s enabled=true \
        -s emailVerified=true \
        --server http://localhost:8080 \
        --realm master \
        --user $KC_BOOTSTRAP_ADMIN_USERNAME \
        --password $KC_BOOTSTRAP_ADMIN_PASSWORD || exit

    /opt/keycloak/bin/kcadm.sh \
        set-password \
        -r master \
        --username $ADMIN_USERNAME \
        --new-password $ADMIN_PASSWORD \
        --server http://localhost:8080 \
        --realm master \
        --user $KC_BOOTSTRAP_ADMIN_USERNAME \
        --password $KC_BOOTSTRAP_ADMIN_PASSWORD || exit

    /opt/keycloak/bin/kcadm.sh \
        add-roles \
        --uusername $ADMIN_USERNAME \
        --rolename admin \
        --server http://localhost:8080 \
        --realm master \
        --user $KC_BOOTSTRAP_ADMIN_USERNAME \
        --password $KC_BOOTSTRAP_ADMIN_PASSWORD || exit

    # add edulibre client roles

    /opt/keycloak/bin/kcadm.sh add-roles \
        -r $REALM \
        --uusername service-account-edulibre-graph  \
        --cclientid realm-management \
        --rolename manage-users \
        --server http://localhost:8080 \
        --realm master \
        --user $KC_BOOTSTRAP_ADMIN_USERNAME \
        --password $KC_BOOTSTRAP_ADMIN_PASSWORD || exit

fi

echo "Keycloak ready"

tail -f $LOG_FILE
