#!/bin/sh
set -eu

apt-get update
apt-get install -y --no-install-recommends ca-certificates curl git clang-16 gcc libc6-dev
curl -fsSL https://github.com/anomalyco/blood/releases/download/v0.0.19/blood-0.0.19-linux-arm64.tar.gz -o /tmp/blood.tar.gz
echo '248d179c4d42c238a05ab8508b5de2c9ee32782290532274e8056393e46d1e90  /tmp/blood.tar.gz' | sha256sum -c -
mkdir /tmp/sdk
tar xzf /tmp/blood.tar.gz -C /tmp/sdk
export PATH=/usr/lib/llvm-16/bin:/tmp/sdk:$PATH BLOOD_CPU=generic

# Compile the shared assets into the executable. Only the host varies per request.
{
    echo 'namespace hello'
    echo 'pub fn page() -> str { """'
    sed -e 's/{{LANGUAGE}}/Blood/g' -e 's/{{BRANCH}}/blood/g' \
        -e 's|{{BRANCH_URL}}|https://github.com/artisan-build/hello_cloud/tree/blood|g' \
        -e "s|{{INDEX_URL}}|$(cat shared/index-url.txt)|g" -e 's/{{EXTRA}}//g' \
        -e 's|{{OG_IMAGE}}|https://{{HOST}}/og.png|g' -e 's|{{PAGE_URL}}|https://{{HOST}}/|g' shared/page.html
    echo '""" }'
    printf 'pub fn card() -> str { "'
    base64 -w0 og.png
    echo '" }'
} > assets.blood
blood pkg fetch
blood build -o app
