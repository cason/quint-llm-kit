# Setup for Circle users


## Build

Building the docker image used in this repository requires Zscaler's certificate:

    $ security find-certificate -p -c 'Zscaler Root CA' > extra_cert.crt
    $ make build

The following lines were added to the Docker file to use the certificate and
ensure that `curl` and `npm` commands work as expected:

    # Additional certificates (e.g., when running behind a VPN)
    ARG CERT_FILE="extra_cert.crt"
    # Required by curl
    COPY ${CERT_FILE} /usr/local/share/ca-certificates/
    RUN update-ca-certificates -v
    # Required by npm
    ENV NODE_EXTRA_CA_CERTS=/usr/local/share/ca-certificates/${CERT_FILE}
