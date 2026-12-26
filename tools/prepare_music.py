"""Convert the selected local CrowProducer WAVs. The originals are read-only."""
import argparse
import hashlib
from pathlib import Path
import subprocess

# File stem, original relative path, SHA256, integrated LUFS measured with ebur128,
# in/out seconds. Trim only long quiet edges on the game copies.
TRACKS = [
    ('title', '④轻音乐&Gal包/與雨與夜.wav', 'eab000fde81f4b2a49c5738ff2f90522c30fbfa6b21b97f7b075d7d5ac44066b', -11.3, 0, 243.0),
    ('lantern', '②平台游戏包/Lantern.wav', '81447edaffb7a771d04523277ab7a5f20f921feaa2433b55c3616bbfa76f0b0b', -18.1, 0, 183.384),
    ('night', '②平台游戏包/Rest time.wav', '223ed761fc708896ad26d6944888bc42736a98f5d3738cf3bdf074021b6a2163', -26.1, 0, 162.462),
    ('jiang', '④轻音乐&Gal包/小 熊 貓 和 蘋 果.wav', '36d24e2d9d63fd548aaa005227accae115441865cc7d96944692fa4ba6608450', -15.5, 0.96, 492.45),
    ('case', '⑦侦探音乐包/洛卡德物质交换.wav', 'f30ee970ef3a94c33dc48db3127f54db4660516682dabb4c6751b08dff2ffc06', -21.5, 0, 147.692),
    ('closing', '④轻音乐&Gal包/The Dragon Fell in Love with The Knight.wav', 'def3229b0713dc8da05b0a3b4e0dc0d0d3c65028c9ab786f420ab051904bf694', -14.7, 0, 93.554),
    ('home', '④轻音乐&Gal包/Circulation(loop).wav', '22680c011771793aee17a03f466b50e709563c9fad1bbd32ddcb0b2d6bebc0e9', -9.5, 0, 354.0),
    ('day', '②平台游戏包/缓慢乌鸦.wav', '9660a8876adca266af80b2fcda54f741f818637f656b46c37653b5610f94823d', -22.3, 0, 325.2),
    ('underground', '②平台游戏包/Sewer.wav', 'f03ba3fcdd89005d8078a86d7d314165c403062827276006891a8f19e883e5e8', -11.4, 0, 109.714),
    ('memory', '⑦侦探音乐包/命题性知识.wav', '6ccb5b8b75b3780c0b06fa91ca99a3985c9a63e0264d5d693c7523186a5698dd', -14.6, 0, 252.566),
    ('roof', '④轻音乐&Gal包/Eight.wav', '78d6fa4360425ca31dcd98c20045eaef22249d48eab710e014589d912c383863', -10.2, 0, 340.65),
    ('campus', '④轻音乐&Gal包/Campus.wav', '191e62e160cf588a921b26b0fd7fb6f00a0243dae2aad9da599785367277795b', -12.7, 0, 249.6),
    ('night_view', '②平台游戏包/Night View.wav', '4806b770e161f021f1112a135c2b8a911fccc116188f9f648af5d10d216c5542', -14.3, 0, 104.15),
    ('leisure', '④轻音乐&Gal包/优哉游哉(loop).wav', 'e4552e433479aecd0790a901a84e9738448b7092bee51109e0d748a8b9f3e850', -23.0, 0, 144.018),
    ('sun', '④轻音乐&Gal包/Scorching Sun.wav', '731f05eecd5b820c46453c86320b32c0a1939e5080c99024e4db4858e12e37e9', -13.1, 0, 250.65),
]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("library", type=Path)
    parser.add_argument("--output", type=Path, default=Path(__file__).resolve().parents[1] / "assets/music")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for name, relative, expected, loudness, start, end in TRACKS:
        source = args.library / relative
        with source.open("rb") as handle:
            if hashlib.file_digest(handle, "sha256").hexdigest() != expected:
                raise ValueError(f"Different source: {source}")
        path = args.output / (name + ".ogg")
        filters = (f"atrim=start={start}:end={end},asetpts=PTS-STARTPTS,"
                   f"volume={-26.5 - loudness:.2f}dB,afade=t=in:d=0.006,"
                   f"afade=t=out:st={end-start-0.008:.4f}:d=0.007")
        subprocess.run(["ffmpeg", "-nostdin", "-loglevel", "error", "-n", "-i", str(source),
                        "-map_metadata", "-1", "-vn", "-af", filters, "-ar", "44100",
                        "-ac", "2", "-c:a", "libvorbis", "-q:a", "3.5",
                        "-metadata", "artist=乌鸦Producer", "-metadata", "title=" + source.stem,
                        str(path)], check=True)
        print(path.name, path.stat().st_size, flush=True)


if __name__ == "__main__":
    main()
