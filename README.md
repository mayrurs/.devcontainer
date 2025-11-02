# Configuration guide 

## Setup docker volumes for cache 

`docker volume create devcontainer-local`   
`docker volume create devcontainer-cache`   

Set proper permissionss
`docker run --rm -v devcontainer-local:/v busybox sh -c 'chown -R 1000:1000 /v'`
`docker run --rm -v devcontainer-cache:/v busybox sh -c 'chown -R 1000:1000 /v'`
