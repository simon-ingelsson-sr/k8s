#!/usr/bin/env bash

# DOCKER_USERNAME
# DOCKER_PASSWORD

# set -ex

set -e

build() {
  tag="${2}"
  image="${1}"
  # docker build --no-cache --build-arg KUBECTL_VERSION=${tag} -t ${image}:${tag} .
  podman build --no-cache --build-arg KUBECTL_VERSION=${tag} -t ${image}:${tag} .

  if [[ "$CIRCLE_BRANCH" == "main" ]]; then
    docker login -u $DOCKER_USERNAME -p $DOCKER_PASSWORD
    docker buildx create --use
    docker buildx build --no-cache --push \
      --platform=linux/amd64,linux/arm64 \
      --build-arg KUBECTL_VERSION=${tag} \
      -t ${image}:${tag} .
  fi
}

image="sverigesradio/k8s"

# Get the list of all releases tags, excludes alpha, beta, rc tags
releases=$(curl -s https://api.github.com/repos/kubernetes/kubernetes/releases | jq -r '.[].tag_name | select(test("alpha|beta|rc") | not)')

# Loop through the releases and extract the minor version number
for release in $releases; do
  minor_version=$(echo $release | awk -F'.' '{print $1"."$2}')

  # Check if the minor version is already in the array of minor versions
  if [[ ! " ${minor_versions[@]} " =~ " ${minor_version} " ]]; then
    minor_versions+=($minor_version)
  fi
done

# Sort the unique minor versions in reverse order
sorted_minor_versions=($(echo "${minor_versions[@]}" | tr ' ' '\n' | sort -rV))

# Loop through the first 4 unique minor versions and get the latest version for each
for i in $(seq 0 3); do
  minor_version="${sorted_minor_versions[$i]}"
  latest_version=$(echo "$releases" | grep "^$minor_version\." | sort -rV | head -1 | sed 's/v//')
  latest_versions+=($latest_version)
done

echo "Found k8s latest versions: ${latest_versions[*]}"

for tag in "${latest_versions[@]}"; do
  echo ${tag}
  build "${image}" "${tag}"
  # status=$(curl -sL https://hub.docker.com/v2/repositories/${image}/tags/${tag})
  # echo $status
  # if [[ ("${status}" =~ "not found") || (${REBUILD} == "true") ]]; then
  #   echo "build image for ${tag}"
  #   build "${image}" "${tag}"
  # fi
done
