# syntax=docker/dockerfile:1.7
# Multi-stage Blood 0.0.26 + Android API 35 APK build & test environment.
# No secrets are baked into this image; pass signing keys at runtime only.

ARG UBUNTU_VERSION=24.04
FROM ubuntu:${UBUNTU_VERSION} AS toolchain

ARG BLOOD_VERSION=0.0.26
ARG BLOOD_INSTALL_SHA256=274a4dcb8b763c0f565110f77aa764f26b1d46dd071cbed569ecf195ede8adb3
ARG CMDLINE_TOOLS_ZIP=commandlinetools-linux-17093898_latest.zip
ARG CMDLINE_TOOLS_SHA1=004febf4fc1c08a429c3a8bb9811ce5b48c69652
ARG ANDROID_PLATFORM=platforms;android-35
ARG ANDROID_BUILD_TOOLS=build-tools;35.0.0
ARG ANDROID_NDK_VERSION=27.3.13750724

ENV DEBIAN_FRONTEND=noninteractive \
    ANDROID_HOME=/opt/android-sdk \
    ANDROID_SDK_ROOT=/opt/android-sdk \
    ANDROID_NDK_HOME=/opt/android-sdk/ndk/${ANDROID_NDK_VERSION} \
    BLOOD_HOME=/opt/blood \
    PATH=/opt/blood/bin:/opt/android-sdk/cmdline-tools/latest/bin:/opt/android-sdk/build-tools/35.0.0:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        clang \
        curl \
        git \
        openjdk-21-jdk-headless \
        unzip \
        zip \
    && rm -rf /var/lib/apt/lists/*

# Install Blood toolchain with pinned version and verified installer checksum.
RUN curl -fsSL "https://raw.githubusercontent.com/anomalyco/blood/v${BLOOD_VERSION}/tools/install/install.sh" -o /tmp/install.sh \
    && echo "${BLOOD_INSTALL_SHA256}  /tmp/install.sh" | sha256sum -c - \
    && sh /tmp/install.sh --version "${BLOOD_VERSION}" --root "${BLOOD_HOME}" \
    && rm -f /tmp/install.sh

# Install Android SDK command-line tools (verified SHA-1), API 35, build-tools 35.0.0, and NDK.
RUN mkdir -p "${ANDROID_HOME}/cmdline-tools" \
    && curl -fsSL "https://dl.google.com/android/repository/${CMDLINE_TOOLS_ZIP}" -o /tmp/cmdline-tools.zip \
    && echo "${CMDLINE_TOOLS_SHA1}  /tmp/cmdline-tools.zip" | sha1sum -c - \
    && unzip -q /tmp/cmdline-tools.zip -d "${ANDROID_HOME}/cmdline-tools" \
    && mv "${ANDROID_HOME}/cmdline-tools/cmdline-tools" "${ANDROID_HOME}/cmdline-tools/latest" \
    && rm -f /tmp/cmdline-tools.zip \
    && yes | sdkmanager --licenses >/dev/null \
    && sdkmanager --install "${ANDROID_PLATFORM}" "${ANDROID_BUILD_TOOLS}" "ndk;${ANDROID_NDK_VERSION}" >/dev/null

# Runtime build stage runs as an unprivileged user.
FROM ubuntu:${UBUNTU_VERSION} AS builder

ARG ANDROID_NDK_VERSION=27.3.13750724
ARG APP_UID=10001
ARG APP_GID=10001

ENV DEBIAN_FRONTEND=noninteractive \
    HOME=/home/builder \
    ANDROID_HOME=/opt/android-sdk \
    ANDROID_SDK_ROOT=/opt/android-sdk \
    ANDROID_NDK_HOME=/opt/android-sdk/ndk/${ANDROID_NDK_VERSION} \
    BLOOD_HOME=/opt/blood \
    PATH=/opt/blood/bin:/opt/android-sdk/cmdline-tools/latest/bin:/opt/android-sdk/build-tools/35.0.0:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        clang \
        git \
        openjdk-21-jdk-headless \
        zip \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid "${APP_GID}" builder \
    && useradd --uid "${APP_UID}" --gid "${APP_GID}" --create-home --shell /usr/sbin/nologin builder \
    && mkdir -p /workspace /out /home/builder/.blood \
    && chown -R "${APP_UID}:${APP_GID}" /workspace /out /home/builder

COPY --from=toolchain /opt/blood /opt/blood
COPY --from=toolchain /opt/android-sdk /opt/android-sdk

WORKDIR /workspace
COPY --chown=${APP_UID}:${APP_GID} . .

USER builder

HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD ["blood", "--version"]

# Runs check, unit tests, builds the arm64 APK, and writes it + checksum to /out.
CMD ["sh", "-c", "set -eu && blood pkg lock && blood check && blood test && ./examples/habits-android/build-apk.sh && cp examples/habits-android/build/habits-debug.apk /out/habits-debug.apk && (cd /out && sha256sum habits-debug.apk > checksums.txt && cat checksums.txt)"]
