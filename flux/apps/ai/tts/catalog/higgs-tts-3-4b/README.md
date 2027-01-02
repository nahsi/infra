# Manage persistent voices

Each voice lives on the retained voices PVC as:

- `<name>.wav`: 24 kHz mono reference audio.
- One line in `prompt_text`: `<name>|<the exact words spoken in the WAV>`.

Restart the Deployment after changing the files.

Requests without a `voice` get the default from the `voice` rule in `app/model.yml`. If you delete or rename that voice, update the rule too.

A request that names an unknown voice is not rejected: the model speaks in a voice of its own.

## Set the voice files

```bash
POD="$(kubectl -n ai get pod -l app.kubernetes.io/name=higgs-tts-3-4b -o jsonpath='{.items[0].metadata.name}')"
VOICE=example_voice
WAV=./example_voice.wav
TRANSCRIPT='The exact words spoken in the WAV.'
```

## Add or replace a voice

Copy the WAV under a temporary name and rename it once the copy has finished. Then replace the voice's line in `prompt_text`.

```bash
REMOTE_WAV="/voices/.${VOICE}.wav.$$.tmp"

kubectl -n ai exec "$POD" -- rm -f "$REMOTE_WAV"
kubectl -n ai cp "$WAV" "${POD}:${REMOTE_WAV}"
kubectl -n ai exec "$POD" -- sh -ceu '
  test -s "$1"
  mv "$1" "/voices/$2.wav"
  touch /voices/prompt_text
  { grep -v "^$2|" /voices/prompt_text || true; printf "%s|%s\n" "$2" "$3"; } > /voices/.prompt_text.tmp
  mv /voices/.prompt_text.tmp /voices/prompt_text
' sh "$REMOTE_WAV" "$VOICE" "$TRANSCRIPT"

kubectl -n ai rollout restart deployment/higgs-tts-3-4b
kubectl -n ai rollout status deployment/higgs-tts-3-4b --timeout=10m
```

## Delete a voice

```bash
kubectl -n ai exec "$POD" -- sh -ceu '
  rm -f "/voices/$1.wav"
  { grep -v "^$1|" /voices/prompt_text || true; } > /voices/.prompt_text.tmp
  mv /voices/.prompt_text.tmp /voices/prompt_text
' sh "$VOICE"

kubectl -n ai rollout restart deployment/higgs-tts-3-4b
kubectl -n ai rollout status deployment/higgs-tts-3-4b --timeout=10m
```
