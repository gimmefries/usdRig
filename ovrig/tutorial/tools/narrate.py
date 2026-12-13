#!/usr/bin/env python3
"""Speaks each narration cue to a WAV file with a text-to-speech engine that
runs on this machine. Nothing is sent anywhere.

    python tools/narrate.py --engine sapi   build/narration.json build/voice
    python tools/narrate.py --engine kokoro build/narration.json build/voice
    python tools/narrate.py --engine chatterbox build/narration.json build/voice
    python tools/narrate.py --engine piper --model en_US-lessac-medium.onnx \
        build/narration.json build/voice

sapi    Windows' built-in voice through PowerShell. Needs no install.
kokoro  Kokoro-82M on the GPU (pip package `kokoro` and `soundfile`).
chatterbox  Resemble AI's Chatterbox on the GPU (pip package `chatterbox-tts`,
        MIT licence; every file carries its inaudible watermark). The most
        human-sounding of the three. --ref takes a 10 s WAV of a voice to
        copy; --exaggeration (default 0.6) makes the delivery livelier.
piper   the Piper command line with a downloaded .onnx voice.

Writes VOICE_DIR/<cue id>.wav for every cue, skipping files already there,
so editing one line and running again redoes only that line (delete its WAV).
"""
import argparse
import json
import os
import subprocess
import sys
import tempfile


def sapi(text, out, voice, rate):
    with tempfile.NamedTemporaryFile("w", suffix=".txt", delete=False, encoding="utf-8") as f:
        f.write(text)
        src = f.name
    pick = f"$s.SelectVoice('{voice}');" if voice else ""
    ps = (
        "Add-Type -AssemblyName System.Speech;"
        "$s = New-Object System.Speech.Synthesis.SpeechSynthesizer;"
        f"{pick}$s.Rate = {rate};"
        f"$s.SetOutputToWaveFile('{os.path.abspath(out)}');"
        f"$s.Speak([IO.File]::ReadAllText('{src}'));$s.Dispose()"
    )
    subprocess.run(["powershell", "-NoProfile", "-Command", ps], check=True)
    os.unlink(src)


_kokoro = None


def kokoro(text, out, voice, rate):
    global _kokoro
    import soundfile as sf
    import numpy as np
    if _kokoro is None:
        from kokoro import KPipeline
        _kokoro = KPipeline(lang_code="a")
    parts = [audio for _, _, audio in _kokoro(text, voice=voice or "af_heart", speed=1.0 + rate / 10)]
    sf.write(out, np.concatenate(parts), 24000)


_chatterbox = None


def chatterbox(text, out, ref, exaggeration):
    global _chatterbox
    import torchaudio as ta
    if _chatterbox is None:
        from chatterbox.tts import ChatterboxTTS
        _chatterbox = ChatterboxTTS.from_pretrained(device="cuda")
    kw = {"exaggeration": exaggeration, "cfg_weight": 0.5}
    if ref:
        kw["audio_prompt_path"] = ref
    wav = _chatterbox.generate(text, **kw)
    ta.save(out, wav, _chatterbox.sr)


def piper(text, out, model, rate):
    if not model:
        sys.exit("piper needs --model VOICE.onnx")
    length = 1.0 - rate / 20
    subprocess.run(["piper", "--model", model, "--length_scale", f"{length:.2f}",
                    "--output_file", out], input=text.encode("utf-8"), check=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--engine", choices=["sapi", "kokoro", "chatterbox", "piper"], default="sapi")
    ap.add_argument("--voice", default="", help="sapi voice name or kokoro voice id")
    ap.add_argument("--model", default="", help="piper .onnx voice")
    ap.add_argument("--ref", default="", help="chatterbox: WAV of a voice to copy")
    ap.add_argument("--exaggeration", type=float, default=0.6, help="chatterbox: 0.5 calm .. 0.8 lively")
    ap.add_argument("--rate", type=int, default=0, help="-5 slower .. 5 faster")
    ap.add_argument("narration")
    ap.add_argument("voice_dir")
    a = ap.parse_args()
    os.makedirs(a.voice_dir, exist_ok=True)
    lessons = json.load(open(a.narration, encoding="utf-8"))
    for lesson in lessons:
        for cue in lesson["cues"]:
            out = os.path.join(a.voice_dir, cue["id"] + ".wav")
            if os.path.exists(out):
                continue
            print(cue["id"], cue["text"][:60])
            if a.engine == "sapi":
                sapi(cue["text"], out, a.voice, a.rate)
            elif a.engine == "chatterbox":
                chatterbox(cue["text"], out, a.ref, a.exaggeration)
            elif a.engine == "kokoro":
                kokoro(cue["text"], out, a.voice, a.rate)
            else:
                piper(cue["text"], out, a.model, a.rate)


if __name__ == "__main__":
    main()
