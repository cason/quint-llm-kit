#/bin/bash

set -ex

CLAUDE_SETTINGS="settings.json"
TOKEN_FILE=${TOKEN_FILE-token}
INTERVAL=${INTERVAL-5m}

if [ "$1" = "-f" ]
then
	rm -f ${CLAUDE_SETTINGS}
	rm -f ${TOKEN_FILE}
	rm -f ${TOKEN_FILE}-new
fi

# Claude setup inside the docker image
DOCKER_NAME="${DOCKER_NAME-claude-code-dev}"
DOCKER_CLAUDE_DIR="/home/dev/.claude"
DOCKER_CLAUDE_TOKEN="$DOCKER_CLAUDE_DIR/$(basename "$TOKEN_FILE")"

# Generate minimal Claude settings file
if ! [ -e $CLAUDE_SETTINGS ] ; then
	cat > settings.json << EOF
{
"apiKeyHelper": "cat $DOCKER_CLAUDE_TOKEN",
"env": $(cat ~/.claude/settings.json | jq -e .env)
}
EOF

	# Copy it to the docker
	docker cp ${CLAUDE_SETTINGS} ${DOCKER_NAME}:${DOCKER_CLAUDE_DIR}/${CLAUDE_SETTINGS}
	docker exec -u 0 ${DOCKER_NAME} chown dev:dev ${DOCKER_CLAUDE_DIR}/${CLAUDE_SETTINGS}
fi

# The authentication comes from the token file
[ -e "$TOKEN_FILE" ] || touch "${TOKEN_FILE}"

# Set BACKGROUND variable to run this forever
while true
do
	# Generate a new token
	circle-token token-only > "${TOKEN_FILE}-new"
	
	# If there is a new token, copy it to the docker
	if ! diff -q "${TOKEN_FILE}-new" "${TOKEN_FILE}"
	then
		cp "${TOKEN_FILE}-new" "${TOKEN_FILE}"

		docker cp "${TOKEN_FILE}" ${DOCKER_NAME}:${DOCKER_CLAUDE_TOKEN}
		docker exec -u 0 ${DOCKER_NAME} chown dev:dev ${DOCKER_CLAUDE_TOKEN}
	fi

	[ "$BACKGROUND" ] || break

	sleep $INTERVAL
done
