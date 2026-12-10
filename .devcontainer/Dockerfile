FROM mambaorg/micromamba:2.10.0

USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    git curl wget less tree nano procps unzip bsdextrautils && \
    rm -rf /var/lib/apt/lists/*

USER $MAMBA_USER

COPY --chown=$MAMBA_USER:$MAMBA_USER \
    environment.yml /tmp/environment.yml

RUN micromamba install \
    --yes \
    --name base \
    --strict-channel-priority \
    --file /tmp/environment.yml && \
    micromamba clean --all --yes

ENV PATH="/opt/conda/bin:${PATH}"