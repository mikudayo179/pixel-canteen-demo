"""从本地 Git 提交创建可恢复的试玩归档，不修改工作树或已有发行包。"""
import argparse
import datetime
import hashlib
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True, encoding="utf-8").strip()


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def extract(archive, target):
    target.mkdir()
    with zipfile.ZipFile(archive) as bundle:
        bad = bundle.testzip()
        if bad:
            raise ValueError(f"CRC 校验失败 {bad}")
        bundle.extractall(target)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot", type=Path, required=True, help="与模板匹配的 Godot 可执行文件")
    cli.add_argument("--output", type=Path, default=ROOT.parent / "Releases")
    cli.add_argument("--web", action="store_true")
    args = cli.parse_args()
    engine = args.godot.resolve(strict=True)
    commit = git("rev-parse", "HEAD")
    config = git("show", f"{commit}:project.godot")
    version = re.search(r'^config/version="([\d.]+)"$', config, re.M)[1]
    date = re.search(r'^config/build_date="([\d.]+)"$', config, re.M)[1]
    if date != datetime.date.today().strftime("%Y.%m.%d"):
        cli.error("请先在 project.godot 中记录本次构建日期并提交，历史版本请直接恢复源包。")
    if git("status", "--porcelain"):
        cli.error("有未提交内容。归档只读取 HEAD，请先核对工作树和构建提交。")
    dest = args.output.resolve() / f"V{version}"
    if ROOT in dest.parents:
        cli.error("归档请放在源码目录外。")
    source = dest / "Source"
    windows = dest / "Windows"
    logs = dest / "Verification" / "build"
    notes = dest / "ReleaseNotes.md"
    outputs = [source, windows, logs, notes, dest / "SHA256SUMS.txt"]
    if args.web:
        outputs.append(dest / "Web")
    for path in outputs:
        if path.exists() and (path.is_file() or any(path.iterdir())):
            cli.error(f"保留既有归档 {path}，可指定其他 --output。")
    for path in (source, windows, logs):
        path.mkdir(parents=True, exist_ok=True)
    work = Path(tempfile.mkdtemp(prefix="TheDinerBetweenFloors-export-"))
    project = work / "project"
    label = f"TheDinerBetweenFloors-V{version}"
    snapshot = source / f"{label}-Source.zip"
    history = source / f"{label}.bundle"
    git("archive", "--format=zip", "-o", str(snapshot), commit)
    git("bundle", "create", str(history), "HEAD")
    git("bundle", "verify", str(history))
    if not git("bundle", "list-heads", str(history)).startswith(commit + " "):
        raise RuntimeError("归档期间 HEAD 发生变化，请核对来源。")
    extract(snapshot, project)

    def godot(stage, *flags):
        result = subprocess.run([str(engine), "--headless", "--path", str(project),
                                 "--log-file", str(logs / f"{stage}.engine.log"), *flags],
                                cwd=project, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        (logs / f"{stage}.log").write_bytes(result.stdout)
        result.check_returncode()
        if b"ERROR:" in result.stdout or b"SCRIPT ERROR" in result.stdout:
            raise RuntimeError(f"检查 {logs} 下的 {stage} 日志")

    def export(preset, folder, platform, entry, required):
        folder.mkdir(exist_ok=True)
        stage = work / platform
        stage.mkdir()
        godot(platform, "--export-release", preset, str(stage / entry))
        for name in ("LICENSE.txt", "COPYRIGHT.txt"):
            shutil.copyfile(engine.parent / name, stage / ("Godot-" + name))
        shutil.copyfile(project / "assets/fonts/NotoSansSC-OFL.txt", stage / "NotoSansSC-OFL.txt")
        shutil.copyfile(project / "鸣谢.txt", stage / "鸣谢.txt")
        for file in (entry, *required):
            if not (stage / file).stat().st_size:
                raise ValueError(f"空文件 {file}")
        package = folder / f"{label}-{platform}.zip"
        with zipfile.ZipFile(package, "x", zipfile.ZIP_DEFLATED) as z:
            for item in sorted(stage.iterdir()):
                z.write(item, item.name)
        unpacked = folder / package.stem
        extract(package, unpacked)
        for file in stage.iterdir():
            if digest(file) != digest(unpacked / file.name):
                raise ValueError(f"解压内容不一致 {file.name}")
        print(package)
        return package

    godot("import", "--import")
    packages = [snapshot, history, export("Windows Desktop", windows, "Windows-x64",
                                          "TheDinerBetweenFloors.exe", ["TheDinerBetweenFloors.pck"])]
    if args.web:
        packages.append(export("Web", dest / "Web", "Web", "index.html",
                               ["index.pck", "index.wasm", "index.js"]))
    with (dest / "SHA256SUMS.txt").open("x", encoding="utf-8") as out:
        for pkg in packages:
            out.write(f"{digest(pkg)}  {pkg.relative_to(dest).as_posix()}\n")
    with notes.open("x", encoding="utf-8") as out:
        out.write(f"# 层间食堂 · The Diner Between Floors V{version}\n\n构建日期 {date}，源码提交 {commit}。\n\n")
        out.write("源码和 Git 历史见 Source，校验值见 SHA256SUMS.txt。已解压比对发行包，运行验收另记。\n")
    print(f"归档 {dest}\n构建副本 {work}")


if __name__ == "__main__":
    main()
