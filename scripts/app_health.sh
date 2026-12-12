#!/bin/bash

URL="http://wisecow.local"

STATUS_CODE=$(curl -o /dev/null -s -w "%{http_code}" $URL)

if [ "$STATUS_CODE" -eq 200 ]; then
    echo "Application Status: UP"
    echo "HTTP Status Code: $STATUS_CODE"
else
    echo "Application Status: DOWN"
    echo "HTTP Status Code: $STATUS_CODE"
fi


