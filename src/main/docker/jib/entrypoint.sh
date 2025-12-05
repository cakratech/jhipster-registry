#!/bin/sh

# Default sleep if empty
JHIPSTER_SLEEP="${JHIPSTER_SLEEP:-0}"

echo "JHipster Registry will start in ${JHIPSTER_SLEEP}s..."
sleep "${JHIPSTER_SLEEP}"

# Install gnutls (pastikan versi sesuai)
echo "Installing GnuTLS..."
apk update && apk add --no-cache gnutls=3.22.2

# usage: file_env VAR [DEFAULT]
file_env() {
    var="$1"
    fileVar="${var}_FILE"
    def="$2"

    # Get current values (POSIX way)
    varValue="$(eval echo \"\${$var}\")"
    fileVarValue="$(eval echo \"\${$fileVar}\")"

    # Both set? error
    if [ -n "$varValue" ] && [ -n "$fileVarValue" ]; then
        echo >&2 "error: both $var and $fileVar are set (but are exclusive)"
        exit 1
    fi

    # Start with default
    val="$def"

    # If normal env var is set → use it
    if [ -n "$varValue" ]; then
        val="$varValue"
    # Else if *_FILE is set → load content
    elif [ -n "$fileVarValue" ]; then
        val="$(cat "$fileVarValue")"
    fi

    # Export if non-empty
    if [ -n "$val" ]; then
        export "$var=$val"
    fi

    # Unset file variable name
    unset "$fileVar"
}

file_env 'JHIPSTER_REGISTRY_PASSWORD'



exec java ${JAVA_OPTS} \
  -noverify \
  -XX:+AlwaysPreTouch \
  -Djava.security.egd=file:/dev/./urandom \
  -cp /app/resources/:/app/classes/:/app/libs/* \
  tech.jhipster.registry.JHipsterRegistryApp "$@"
