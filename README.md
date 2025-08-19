# "Bare" minimum kubectl container with bash/curl/jq/coreutils

kubernetes docker images with essential tools

## Notes

**There is no `latest` tag for this image**

## Installed tools

- [kubectl](https://kubernetes.io/docs/tasks/tools/install-kubectl/) (latest minor versions: <https://kubernetes.io/releases/>)
- bash
- jq
- coreutils (better date)

## Github Repo

<https://github.com/sverigesradio/k8s-container>

```
export REBUILD=true
# comment the line in file "build.sh" to stop image push:  docker push ${image}:${tag}
bash ./build.sh
```
