# syntax=docker/dockerfile:1
FROM ubuntu:20.04@sha256:8feb4d8ca5354def3d8fce243717141ce31e2c428701f6682bd2fafe15388214

ARG DEBIAN_FRONTEND=noninteractive
ARG REPO_URL=https://github.com/numpy/numpy.git
ARG BASE_COMMIT=99953e494aa3be5ae8385d8461b9e4dfbeec43ec
ARG INSTANCE_ID=numpy__numpy-12805

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV OPENBLAS_NUM_THREADS=1 \
    OMP_NUM_THREADS=1 \
    PYTHONUNBUFFERED=1 \
    LC_ALL=C.UTF-8 \
    LANG=C.UTF-8

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       build-essential ca-certificates gfortran git libopenblas-dev \
       pkg-config python3.8-dbg python3.8-dev python3-pip python3-setuptools \
    && rm -rf /var/lib/apt/lists/*

RUN python3.8-dbg -m pip install --no-cache-dir \
    pip==24.0 setuptools==59.8.0 wheel==0.41.3 \
    Cython==0.29.36 hypothesis==5.14.0 pytz==2020.1 \
    pytest==5.4.2 pytest-env==0.6.2 pytest-leaks==0.3.1

RUN git init /testbed \
    && cd /testbed \
    && git remote add origin "${REPO_URL}" \
    && git fetch --depth=1 origin "${BASE_COMMIT}" \
    && git checkout --detach FETCH_HEAD \
    && git remote remove origin \
    && git config core.autocrlf false \
    && git reflog expire --expire=now --all \
    && git gc --prune=now \
    && test "$(git rev-parse HEAD)" = "${BASE_COMMIT}" \
    && mkdir -p /benchmark /inputs /results

WORKDIR /testbed

RUN python3.8-dbg runtests.py -j 4 --build-only \
    && test -z "$(git status --porcelain)"

CMD ["/bin/bash"]
