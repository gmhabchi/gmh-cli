#!/bin/bash

cognito_search() {
  local SEARCH_VALUE="$1"
  local ENVIRONMENT COUNTRY_CODE CLEAN_ENVIRONMENT USER_POOL PHONE_NUMBER RESULT

  if [ -z "$SEARCH_VALUE" ]; then
    error "Missing search value (phone number or custom:user_id)"
    return
  fi

  ENVIRONMENT="${2:-production}"

  case "$ENVIRONMENT" in
  production | staging)
    COUNTRY_CODE="+61"
    ;;
  production-us | staging-us | production-us-dev)
    COUNTRY_CODE="+1"
    ;;
  production-uk | staging-uk | production-uk-dev)
    COUNTRY_CODE="+44"
    ;;
  count)
    ENVIRONMENT="production"
    COUNTRY_CODE="+61"
    ;;
  *)
    echo "Invalid environment. Defaulting to production."
    ENVIRONMENT="production"
    COUNTRY_CODE="+61"
    ;;
  esac

  CLEAN_ENVIRONMENT=$(awk -v env="$ENVIRONMENT" 'BEGIN {
  split(env, parts, "-");
  if (index(env, "-us")) {
    print toupper(parts[1]) "-US";
  } else if (index(env, "-uk")) {
    print toupper(parts[1]) "-UK";
  } else {
    print toupper(parts[1]) "-AU";
  }
}')

  USER_POOL=$(aws cognito-idp list-user-pools --max-results 2 --profile "$ENVIRONMENT" | jq -r '.UserPools[].Id')

echo "Environment: ${GREEN}$ENVIRONMENT${NC}"

  echo User Pool ID: ${PURPLE}$USER_POOL${NC}

  # Detect search mode: phone number vs custom:user_id
  if [[ "$SEARCH_VALUE" =~ ^[+]?[0-9]+$ ]]; then
    PHONE_NUMBER="$SEARCH_VALUE"
    if [[ "${PHONE_NUMBER:0:1}" != "+" ]]; then
      PHONE_NUMBER="${PHONE_NUMBER/#0/}"
      PHONE_NUMBER="${COUNTRY_CODE}${PHONE_NUMBER}"
    fi
    echo "${GREEN}Searching for Phone Number: ${PURPLE}$PHONE_NUMBER${NC} in ${GREEN}$CLEAN_ENVIRONMENT${NC}"
    RESULT=$(aws cognito-idp list-users \
      --user-pool-id "$USER_POOL" \
      --profile "$ENVIRONMENT" \
      --limit 20 \
      --filter "phone_number=\"$PHONE_NUMBER\"" | jq '.Users')
  else
    echo "${GREEN}Searching for custom:user_id: ${PURPLE}$SEARCH_VALUE${NC} in ${GREEN}$CLEAN_ENVIRONMENT${NC}"
    echo "${YELLOW}Note: custom attributes aren't filterable server-side; scanning pool...${NC}"
    RESULT=$(aws cognito-idp list-users \
      --user-pool-id "$USER_POOL" \
      --profile "$ENVIRONMENT" \
      | jq --arg uid "$SEARCH_VALUE" \
        '[.Users[] | select(.Attributes[]? | (.Name == "custom:user_id" and .Value == $uid))]')
  fi

  if [[ "$3" == "count" || "$2" == "count" ]]; then
    echo "$RESULT" | jq 'length'
  else
    echo "$RESULT"
  fi
}

cognito_search "$@"
