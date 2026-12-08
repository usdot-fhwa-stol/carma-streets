#!/bin/bash
set -e
# Get ubuntu distribution code name. All STOL APT debian packages are pushed to S3 bucket based on distribution codename.
# shellcheck source=/dev/null
source /etc/lsb-release
if ! command -v curl >/dev/null 2>&1; then
    apt-get update
    apt-get install -y curl
fi

# Download the STOL APT public key from the shared actions repository.
curl -fsSL https://raw.githubusercontent.com/usdot-fhwa-stol/actions/main/add-stol-apt-repository/stol-apt-repository.gpg \
    -o /usr/share/keyrings/stol-apt-repository.gpg
chmod a+r /usr/share/keyrings/stol-apt-repository.gpg

# add the STOL APT repository
echo "deb [signed-by=/usr/share/keyrings/stol-apt-repository.gpg] https://s3.amazonaws.com/stol-apt-repository ${DISTRIB_CODENAME} main" > /etc/apt/sources.list.d/stol-apt-repository.list
apt update
DEPENDENCIES=(
    libboost-all-dev 
    carma-clock-1
)

DEBIAN_FRONTEND=noninteractive apt install --no-install-recommends --yes --quiet "${DEPENDENCIES[@]}"

# Install librdkafka from instructions provided here https://github.com/confluentinc/librdkafka/tree/master/packaging/cmake
echo " ------> Install librdkafka..."
cd /tmp
git clone https://github.com/confluentinc/librdkafka.git -b v2.2.0
cd librdkafka/
cmake -H. -B_cmake_build
cmake --build _cmake_build
cmake --build _cmake_build --target install
cd ../
rm -r librdkafka

# Install rapidjson commit instead of release since there has been no new release since August 2016
# but repo is still under active development
echo " ------> Install rapidjson..."
cd /tmp
git clone https://github.com/Tencent/rapidjson
cd rapidjson/
git checkout a95e013b97ca6523f32da23f5095fcc9dd6067e5
cmake -Bbuild -DCMAKE_POSITION_INDEPENDENT_CODE=ON 
cmake --build build
cmake --install build
cd .. 
rm -r rapidjson

# Install spdlog
echo " ------> Install spdlog... "
cd /tmp
git clone https://github.com/gabime/spdlog.git -b v1.12.0
cd spdlog 
cmake -Bbuild -DCMAKE_POSITION_INDEPENDENT_CODE=ON 
cmake --build build
cmake --install build
cd .. 
rm -r spdlog
