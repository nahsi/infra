# syntax=docker/dockerfile:1.29
ARG DLE_IMAGE=intel/deep-learning-essentials:2026.2.0-devel-ubuntu26.04@sha256:dcd67421f7716c7f1d7384d975d8002ef47ebdfbfd8c086609cbd44d3e671c6c
ARG AUDIOCPP_REPO=https://github.com/0xShug0/audio.cpp.git
ARG AUDIOCPP_REV=c9cdba296130a9e214416ef28d81ed79f1c5a87b
ARG FRONTENDS_REPO=https://github.com/0xShug0/audio.cpp-server-frontends.git
ARG FRONTENDS_REV=45506f2bdd734cb69d00af213f130d7128dd9724
ARG TINI_PACKAGE_VERSION=0.19.0-6
ARG LAME_PACKAGE_VERSION=3.101~svn6525+dfsg-2ubuntu0.1
ARG OPUSENC_PACKAGE_VERSION=0.3-1
ARG ENGINE_NATIVE_CPU=OFF

FROM ${DLE_IMAGE} AS build
ARG AUDIOCPP_REPO
ARG AUDIOCPP_REV
ARG FRONTENDS_REPO
ARG FRONTENDS_REV
ARG LAME_PACKAGE_VERSION
ARG OPUSENC_PACKAGE_VERSION
ARG ENGINE_NATIVE_CPU

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install --yes --no-install-recommends \
      libmp3lame-dev=${LAME_PACKAGE_VERSION} \
      libopusenc-dev=${OPUSENC_PACKAGE_VERSION} \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /src/audio.cpp
RUN git init . \
 && git remote add origin "${AUDIOCPP_REPO}" \
 && git fetch --depth=1 origin "${AUDIOCPP_REV}" \
 && git checkout --detach FETCH_HEAD \
 && test "$(git rev-parse HEAD)" = "${AUDIOCPP_REV}"

WORKDIR /src/frontends
RUN git init . \
 && git remote add origin "${FRONTENDS_REPO}" \
 && git fetch --depth=1 origin "${FRONTENDS_REV}" \
 && git checkout --detach FETCH_HEAD \
 && test "$(git rev-parse HEAD)" = "${FRONTENDS_REV}"

RUN --mount=type=bind,source=.,target=/patches \
    git apply /patches/*.patch

# opus_encode goes before mp3_encode, which rejects every response_format it does not know.
WORKDIR /src/audio.cpp
RUN cmake -S . -B /build \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_C_COMPILER=icx \
      -DCMAKE_CXX_COMPILER=icpx \
      -DENGINE_ENABLE_SYCL=ON \
      -DENGINE_ENABLE_NATIVE_CPU=${ENGINE_NATIVE_CPU} \
      -DAUDIOCPP_DEPLOYMENT_BUILD=ON \
      -DAUDIOCPP_BUILD_SERVER_FRONTENDS=ON \
      -DAUDIOCPP_SERVER_FRONTENDS_DIR=/src/frontends \
      "-DAUDIOCPP_SERVER_FRONTEND_MODULES=pcm_stream;opus_encode;mp3_encode" \
 && cmake --build /build --parallel "$(nproc)" --target audiocpp_server \
 && /build/bin/audiocpp_server --version

FROM ${DLE_IMAGE} AS runtime
ARG TINI_PACKAGE_VERSION
ARG LAME_PACKAGE_VERSION
ARG OPUSENC_PACKAGE_VERSION

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install --yes --no-install-recommends \
      tini=${TINI_PACKAGE_VERSION} \
      libmp3lame0=${LAME_PACKAGE_VERSION} \
      libopusenc0=${OPUSENC_PACKAGE_VERSION} \
 && rm -rf /var/lib/apt/lists/*

COPY --from=build /build/bin/audiocpp_server /app/audiocpp_server

RUN mkdir -p /models /voices \
 && chown 65532:65532 /models /voices

ARG DLE_IMAGE
ARG AUDIOCPP_REPO
ARG AUDIOCPP_REV
ARG FRONTENDS_REPO
ARG FRONTENDS_REV
ARG BUILD_DATE=unknown
ARG VCS_REF=unknown
LABEL org.opencontainers.image.title="audio.cpp Intel SYCL" \
      org.opencontainers.image.description="audio.cpp speech server with MP3 and Ogg Opus output" \
      org.opencontainers.image.source="https://github.com/nahsi/infra" \
      org.opencontainers.image.revision="${VCS_REF}" \
      org.opencontainers.image.created="${BUILD_DATE}" \
      org.opencontainers.image.base.name="${DLE_IMAGE}" \
      io.nahsilabs.audiocpp.repository="${AUDIOCPP_REPO}" \
      io.nahsilabs.audiocpp.revision="${AUDIOCPP_REV}" \
      io.nahsilabs.audiocpp.frontends.repository="${FRONTENDS_REPO}" \
      io.nahsilabs.audiocpp.frontends.revision="${FRONTENDS_REV}"

WORKDIR /app
USER 65532:65532
EXPOSE 8080
STOPSIGNAL SIGTERM
ENTRYPOINT ["/usr/bin/tini", "-g", "--", "/app/audiocpp_server"]
