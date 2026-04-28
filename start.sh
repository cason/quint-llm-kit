#/bin/bash

set -ex

# Where quint-llm-kit resides
TOOLKIT_DIR=$(dirname "$0")

# The directory that will become /workdir inside docker
# Files within this directory will be shared with it.
if [ "$1" ] ; then
	WORKING_DIR=$(readlink -f $1)
	shift
else
	WORKING_DIR=$(readlink -f .)
fi

# Don't allow some unsafe workdirs
[ "$WORKING_DIR" != "$HOME" ]

# Start docker image, if not already present
DOCKER_NAME="${DOCKER_NAME-claude-code-dev}"
docker ps --filter "name=${DOCKER_NAME}"
if ! [ "$(docker ps -q --filter "name=${DOCKER_NAME}")" ] ; then
	$TOOLKIT_DIR/code.sh $WORKING_DIR
fi

# Run the authentication script in background
BACKGROUND=true $TOOLKIT_DIR/circle-auth.sh &> /dev/null &

# Run claude inside the docker
docker exec -it claude-code-dev claude $@

# Kill background processes
while [ "$(jobs -r -l)" ]
do
	kill %%
done
