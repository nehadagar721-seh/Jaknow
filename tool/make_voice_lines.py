"""Makes Boojho's recorded lines with ElevenLabs (the user's chosen voice).

Run in a Claude cloud session: the ElevenLabs key is a network secret that
the proxy adds to requests to api.elevenlabs.io (no key in this file).

    python3 tool/make_voice_lines.py intro en "Namaste! I'm Boojho, ..."
    python3 tool/make_voice_lines.py read_first en-short "Read first."

writes assets/voice/<en|hi>/<name>.mp3. Use en-short for SHORT English
lines (a few words): steadier and a little slower, so they're clear (the
user's choice for "Read first"). Write "JaKnow" as "Jaano" in English
and "जा-नो" in Hindi (the spelling the voice says correctly). Then add the
line to BoojhoVoice.recordedLines (lib/services/boojho_voice.dart).
"""
import json
import sys
import urllib.request

VOICE_ID = "UQOBBQqsRQ5yluc18Lyi"  # voice 1, the user's choice (Dec 2026)

# Settings the user picked from samples. Hindi on eleven_multilingual_v2
# stressed the words too much, so Hindi uses eleven_v3.
SETTINGS = {
    "en": {"model_id": "eleven_multilingual_v2",
           "voice_settings": {"stability": 0.55, "similarity_boost": 0.75,
                              "style": 0.15, "use_speaker_boost": True}},
    "en-short": {"model_id": "eleven_multilingual_v2",
                 "voice_settings": {"stability": 0.8, "similarity_boost": 0.75,
                                    "style": 0.0, "use_speaker_boost": True,
                                    "speed": 0.9}},
    "hi": {"model_id": "eleven_v3", "language_code": "hi",
           "voice_settings": {"stability": 0.5, "similarity_boost": 0.75,
                              "style": 0.0, "use_speaker_boost": True}},
}


def main():
    name, language, text = sys.argv[1:4]
    body = dict(SETTINGS[language], text=text)
    request = urllib.request.Request(
        f"https://api.elevenlabs.io/v1/text-to-speech/{VOICE_ID}"
        "?output_format=mp3_44100_128",
        data=json.dumps(body).encode(),
        headers={"Content-Type": "application/json"},
    )
    with urllib.request.urlopen(request) as response:
        audio = response.read()
    path = f"assets/voice/{language.split('-')[0]}/{name}.mp3"
    with open(path, "wb") as f:
        f.write(audio)
    print(f"{path}: {len(audio)} bytes")


if __name__ == "__main__":
    main()
