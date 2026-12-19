ARG version="4.1.1"

FROM ubuntu:24.04 AS build

ARG version

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl

RUN mkdir -p /build && \
        curl -sSfL https://github.com/openssl/openssl/releases/download/openssl-${version}/openssl-${version}.tar.gz | tar -C /build -xzf - && \
        cd /build/openssl-${version} && \
        ./config \
        --prefix=/opt/openssl/openssl-${version} \
        --libdir=lib && \
        make -j"$(nproc)" && \
        make install_sw

FROM ubuntu:24.04

ARG version

COPY --from=build /opt/openssl /opt/openssl

ENV LD_LIBRARY_PATH=/opt/openssl/openssl-${version}/lib
ENV PATH=/opt/openssl/openssl-${version}/bin:$PATH

EXPOSE 4433
