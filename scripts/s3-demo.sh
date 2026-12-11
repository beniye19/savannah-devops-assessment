#!/bin/bash
# Task 4: upload, check access, retrieve. Usage: s3-demo.sh <bucket>
set -euo pipefail
echo "hello from task 4" > sample.txt
aws s3 cp sample.txt "s3://$1/demo/sample.txt"
aws s3api get-public-access-block --bucket "$1"
echo "Anonymous request (expect 403):"
curl -s -o /dev/null -w "%{http_code}\n" "https://$1.s3.${AWS_REGION:-eu-west-1}.amazonaws.com/demo/sample.txt"
aws s3 cp "s3://$1/demo/sample.txt" retrieved.txt
diff sample.txt retrieved.txt && echo "retrieved file matches"
rm sample.txt retrieved.txt
