"""Warm Parakeet (v2 or v3) for Dive. Reads audio on stdin, writes one JSON line per request.
Arguments: the model's folder, and for v3 the two letters of the language the owner speaks.
Request: uint32 id, uint32 sample count, then float32 samples at 16 kHz mono.
Runs offline, saves nothing, and exits when Dive closes the pipe."""
import json, os, struct, sys
os.environ["HF_HUB_OFFLINE"] = "1"
out, sys.stdout = sys.stdout, sys.stderr   # library prints must not reach Dive
import mlx.core as mx
import mlx.nn as nn
import numpy as np
from parakeet_mlx import from_pretrained
from parakeet_mlx.audio import get_logmel

mx.set_cache_limit(64 * 1024 * 1024)
model = from_pretrained(sys.argv[1])
# 8-bit weights: the same words on the test clips, twice as fast, about 0.65 GB less memory.
nn.quantize(model, group_size=64, bits=8, class_predicate=lambda _, m: isinstance(m, nn.Linear) and m.weight.shape[-1] % 64 == 0)
mx.eval(model.parameters())
mx.clear_cache()

# v3 hears 25 languages and picks one anew for each sentence, so short or noisy words can come out as another one.
# languages.npz says how much each word piece belongs to the owner's language, see make-languages.
own = None
if len(sys.argv) > 2:
    table = np.load(os.path.join(os.path.dirname(os.path.abspath(__file__)), "languages.npz"))
    if sys.argv[2] in table and len(table[sys.argv[2]]) == len(model.vocabulary): own = table[sys.argv[2]]
if own is not None:
    NEVER = own == -128
    share = own / 20
    letters = np.array([any(c.isalpha() for c in piece) for piece in model.vocabulary])
    weight = mx.array(np.where(NEVER, -1e9, np.minimum(share, 0)).astype(np.float32))

def fits(tokens):
    """Whether the words can stay: they read like the owner's language, or the model is sure, as with an English name or sentence."""
    ids = [t.id for t in tokens if letters[t.id]]
    if not ids: return True
    if NEVER[ids].any(): return False
    return share[ids].mean() > -0.35 or np.mean([t.confidence for t in tokens]) >= 0.9

def again(sound, length):
    """The model's own greedy reading, except that the owner's language weighs in on which piece it is.
    Whether there is a piece at all stays the model's choice. With a weight there too, it swallowed words."""
    blank, last, state, step, stay, out = len(model.vocabulary), None, None, 0, 0, []
    while step < length:
        guess, (h, c) = model.decoder(None if last is None else mx.array([[last]]), state)
        scores = model.joint(sound[:, step:step + 1], guess.astype(sound.dtype))[0, 0, 0]
        piece = mx.argmax(scores[:blank + 1])
        piece = mx.where(piece == blank, piece, mx.argmax(scores[:blank] + weight))
        jump = mx.argmax(scores[blank + 1:])
        mx.eval(piece, jump, h, c)
        piece, jump = int(piece), model.durations[int(jump)]
        if piece != blank:
            out.append(model.vocabulary[piece]); last = piece; state = (h.astype(sound.dtype), c.astype(sound.dtype))
        step += jump; stay = 0 if jump else stay + 1
        if model.max_symbols is not None and stay >= model.max_symbols: step += 1; stay = 0
    return "".join(out).replace("▁", " ").strip()

def listen(samples):
    mel = get_logmel(mx.array(samples), model.preprocessor_config)
    sound, lengths = model.encoder(mel if mel.ndim == 3 else mel[None])
    mx.eval(sound, lengths)
    return sound, lengths

def hear(samples):
    if own is None: return model.generate(get_logmel(mx.array(samples), model.preprocessor_config))[0].text.strip()
    sound, lengths = listen(samples)
    tokens = model.decode(sound, lengths)[0][0]
    return "".join(t.text for t in tokens).strip() if fits(tokens) else again(sound, int(lengths[0]))

def send(**row):
    out.write(json.dumps(row) + "\n"); out.flush()

for seconds in (1, 2, 3, 5):
    hear(np.zeros(seconds * 16000, np.float32))
if own is not None:
    sound, lengths = listen(np.zeros(16000, np.float32)); again(sound, int(lengths[0]))
send(ready=True)
pipe = sys.stdin.buffer
while len(head := pipe.read(8)) == 8:
    number, count = struct.unpack("<II", head)
    data = pipe.read(count * 4)
    if len(data) < count * 4: break
    try: send(id=number, text=hear(np.frombuffer(data, "<f4")))
    except Exception: send(id=number, error=True)
