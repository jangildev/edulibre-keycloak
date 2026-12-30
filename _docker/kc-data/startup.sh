#!/bin/bash

INITED=/data/initialized
LOG_FILE=/opt/keycloak/kc.log
KCADM=/opt/keycloak/bin/kcadm.sh

KCADM_AUTH=(
    --server http://localhost:8080
    --realm master
    --user "$KC_BOOTSTRAP_ADMIN_USERNAME"
    --password "$KC_BOOTSTRAP_ADMIN_PASSWORD"
)

/opt/keycloak/bin/kc.sh start-dev --import-realm > "$LOG_FILE" 2>&1 &

grep -q 'Listening on: http://0.0.0.0:8080' <(tail -f "$LOG_FILE")

# setup
if [ ! -e "$INITED" ]; then
    # create persistent admin account
    if ! "$KCADM" get users \
        -r master \
        -q username="$ADMIN_USERNAME" \
        -q exact=true \
        --fields username \
        "${KCADM_AUTH[@]}" 2>/dev/null | grep -q '"username"'; then
        "$KCADM" create users \
            -r master \
            -s username="$ADMIN_USERNAME" \
            -s enabled=true \
            -s emailVerified=true \
            "${KCADM_AUTH[@]}" || exit 1
    fi

    "$KCADM" set-password \
        -r master \
        --username "$ADMIN_USERNAME" \
        --new-password "$ADMIN_PASSWORD" \
        "${KCADM_AUTH[@]}" || exit 1

    "$KCADM" add-roles \
        --uusername "$ADMIN_USERNAME" \
        --rolename admin \
        "${KCADM_AUTH[@]}" || exit 1

    # add edulibre client roles
    "$KCADM" add-roles \
        -r "$REALM" \
        --uusername service-account-edulibre-graph \
        --cclientid realm-management \
        --rolename manage-users \
        "${KCADM_AUTH[@]}" || exit 1

    # create edulibre realm admin
    EDULIBRE_ADMIN_ID=$("$KCADM" create users \
        -r "$REALM" \
        -s username="$EDULIBRE_ADMIN_USERNAME" \
        -s enabled=true \
        -s emailVerified=true \
        -s firstName=Admin \
        -s lastName=Admin \
        -s email="$EDULIBRE_ADMIN_EMAIL" \
        -i \
        "${KCADM_AUTH[@]}") || exit 1

    "$KCADM" set-password \
        -r "$REALM" \
        --userid "$EDULIBRE_ADMIN_ID" \
        --new-password "$EDULIBRE_ADMIN_PASSWORD" \
        "${KCADM_AUTH[@]}" || exit 1

    "$KCADM" add-roles \
        -r "$REALM" \
        --uid "$EDULIBRE_ADMIN_ID" \
        --cclientid realm-management \
        --rolename realm-admin \
        "${KCADM_AUTH[@]}" || exit 1

    if [[ -z $EDULIBRE_TEST ]]; then
        touch "$INITED"
    fi
fi

echo "Keycloak ready"

tail -f "$LOG_FILE"
