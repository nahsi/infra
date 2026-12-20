# syntax=docker/dockerfile:1.29
FROM scratch AS hindsight
ADD https://github.com/vectorize-io/hindsight.git#0aca9f80ec87237756c445ac27bf9e5affdc67fe /src/

FROM scratch AS mnemosyne
ADD https://github.com/mnemosyne-oss/mnemosyne.git#7106311a95683cbb908b1f4f0f9f4df034aad50b /src/

FROM scratch AS langfuse
ADD https://github.com/NousResearch/hermes-official-plugins.git#a42a3b2208a9ea3ab20e9a48b9878ed18a51f9d2 /src/

FROM scratch AS humanizer
ADD https://github.com/ilyautov/humanizer-ru.git#193f4b845e58effe56418da468b73a9e682ad240 /src/

FROM busybox:1.38.0@sha256:850f8d5ddea5167d5818f023fbbf809d9dcffc9d3c844e597e26b27b401ab7d5
COPY --from=hindsight /src/hindsight-integrations/hermes/ /bundle/plugins/hindsight/
COPY --from=mnemosyne /src/integrations/hermes-catalog/ /bundle/plugins/mnemosyne/
COPY --from=langfuse /src/langfuse/ /bundle/plugins/langfuse/
COPY --from=humanizer /src/skills/humanizer-ru/ /bundle/skills/humanizer-ru/
COPY skills/ /bundle/skills/
USER 10000:10000
