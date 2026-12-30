"""Original Rabbit Jump audio; Python stdlib only. Run to regenerate WAVs."""
from pathlib import Path
import math
import struct
import wave

RATE = 22050
OUT = Path(__file__).parent / 'audio'

def save(name, samples):
    assert samples and all(math.isfinite(x) for x in samples)
    peak = max(abs(x) for x in samples)
    assert peak < 1, (name, peak)
    OUT.mkdir(exist_ok=True)
    with wave.open(str(OUT / name), 'wb') as wav:
        wav.setparams((1, 2, RATE, 0, 'NONE', 'not compressed'))
        wav.writeframes(b''.join(struct.pack('<h', round(x * 32767)) for x in samples))
    print(name, 'seconds:', len(samples) / RATE, 'peak:', round(peak, 4))

def note(data, start, duration, midi, level):
    frequency = 440 * 2 ** ((midi - 69) / 12)
    count = int(duration * RATE)
    for i in range(count):
        t = i / RATE
        envelope = min(1, t / .012, (duration - t) / .04)
        # Soft triangle-like voice, no harsh square-wave edges.
        voice = math.sin(math.tau * frequency * t) + .11 * math.sin(math.tau * 3 * frequency * t)
        index = round(start * RATE) + i
        if index < len(data):
            data[index] += level * envelope * voice

if __name__ == '__main__':
    beat = .4
    music = [0.] * round(32 * beat * RATE)
    chords = [(48, 55, 60, 64), (53, 57, 60, 65), (45, 52, 57, 60), (55, 59, 62, 67)]
    # Newly authored short woodland loop; no source recording or known-song reference.
    melody = [76, 79, None, 74, 72, None, 76, 74, 77, None, 81, 79, 76, 77, None, 72,
              76, 72, 69, None, 71, 76, None, 74, 74, 79, 83, None, 81, 74, 71, None]
    for step in range(32):
        chord = chords[step // 8]
        note(music, step * beat, .27, chord[step % 4] + 12, .045)
        if step % 2 == 0:
            note(music, step * beat, .55, chord[0], .065)
        if melody[step] is not None:
            note(music, step * beat + .04, .23, melody[step], .105)
    save('woodland.wav', music)
    duration = .19
    jump = []
    phase = 0.
    for i in range(round(duration * RATE)):
        t = i / RATE
        phase += math.tau * (380 + 1050 * (t / duration) ** .65) / RATE
        envelope = min(1, t / .006) * (1 - t / duration) ** 1.8
        jump.append(.38 * envelope * (math.sin(phase) + .12 * math.sin(phase * 2)))
    save('jump.wav', jump)
