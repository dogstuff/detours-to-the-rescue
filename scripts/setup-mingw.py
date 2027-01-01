"""Install the 32-bit Windows dependencies listed in mingw.toml."""

import hashlib
import json
import os
import shutil
import subprocess
import tarfile
import tempfile
import tomllib
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TOOLS = ROOT / ".toolchain/mise"
TARGET = "i686-w64-mingw32"

SHADER_DIR = "modules/sidecar/shaders/cache/sdl3gpu"
SHADERS = ["sdl3gpu_shaders.h"] + [
    f"shaders/basic.{stage}.{fmt}"
    for stage in ("frag", "vert")
    for fmt in ("dxbc", "dxil", "spv")
]


def download(url, path):
    print(f"Fetching {url}", flush=True)
    subprocess.run(["curl", "-fsSL", "--retry", "3", "-o", path, url], check=True)


def unpack(work, package):
    url = package["url"].format(version=package["version"])
    archive = work / "source.tar"
    download(url, archive)

    with archive.open("rb") as file:
        digest = hashlib.file_digest(file, "sha256").hexdigest()

    if digest != package["sha256"]:
        raise SystemExit(f"Checksum mismatch for {url} (got {digest})")

    with tarfile.open(archive) as tar:
        tar.extractall(work / "src", filter="data")

    (source,) = (work / "src").iterdir()
    return source


def install_sdl(source, dest, _options):
    dest.mkdir()
    (source / TARGET).rename(dest / TARGET)
    shutil.copy(source / "LICENSE.txt", dest)


def build_cmocka(source, dest, options):
    build = source.parent / "build"
    cmake = ["cmake", "-G", "Ninja", "-S", source, "-B", build]
    flags = [
        "-DCMAKE_SYSTEM_NAME=Windows",
        f"-DCMAKE_C_COMPILER={TARGET}-gcc",
        f"-DCMAKE_INSTALL_PREFIX={dest}",
        *options,
    ]

    subprocess.run([*cmake, *flags], check=True)
    subprocess.run(["cmake", "--build", build, "--target", "install"], check=True)


def build_ffmpeg(source, dest, options):
    prefix = dest
    cross_flags = [f"--cross-prefix={TARGET}-"]

    if os.name == "nt":
        prefix = subprocess.check_output(["cygpath", "-u", dest], text=True).strip()
        cross_flags = []

    configure = [
        "bash",
        "./configure",
        f"--prefix={prefix}",
        *cross_flags,
        "--host-cc=cc",
        "--target-os=mingw32",
        "--arch=x86",
        "--enable-cross-compile",
        "--extra-ldflags=-static",
        *options,
    ]

    default_jobs = min(8, os.process_cpu_count() or 1)
    jobs = os.getenv("CMAKE_BUILD_PARALLEL_LEVEL") or default_jobs

    subprocess.run(configure, cwd=source, check=True)
    subprocess.run(["make", "-s", f"-j{jobs}", "install"], cwd=source, check=True)


def prepare_library(name, package, install, compiler=b""):
    dest = TOOLS / name
    marker = dest / ".ready"

    settings = json.dumps(package, sort_keys=True).encode()
    stamp = hashlib.sha256(settings + compiler).hexdigest()

    if marker.is_file() and marker.read_text() == stamp:
        return

    # FFmpeg's makefiles require a path without spaces.
    temp_dir = "/tmp"

    if os.name == "nt":
        temp_dir = subprocess.check_output(["cygpath", "-w", "/tmp"], text=True).strip()

    with tempfile.TemporaryDirectory(dir=temp_dir) as tmp:
        work = Path(tmp)
        staged = work / name
        source = unpack(work, package)
        install(source, staged, package.get("options", []))

        if dest.exists():
            shutil.rmtree(dest)

        shutil.move(staged, dest)

    marker.write_text(stamp)


def read_shaders(directory):
    files = {}

    for name in SHADERS:
        path = directory / name
        data = path.read_bytes() if path.is_file() else b""

        if not data:
            raise SystemExit(f"Missing or empty shader file: {name}")

        files[name] = data

    return files


def download_shaders(url):
    with tempfile.TemporaryDirectory() as tmp:
        archive = Path(tmp) / "shaders.zip"
        download(url, archive)

        with zipfile.ZipFile(archive) as shaders:
            return read_shaders(zipfile.Path(shaders) / SHADER_DIR)


def shaders_cached(dest, url):
    marker = dest / ".source"

    if not marker.is_file() or marker.read_text() != url:
        return False

    paths = (dest / name for name in SHADERS)
    return all(path.is_file() and path.stat().st_size for path in paths)


def install_shaders(url):
    dest = TOOLS / "shaders"
    local = os.getenv("DTTR_SHADER_CACHE")

    if not local and shaders_cached(dest, url):
        return

    files = read_shaders(Path(local)) if local else download_shaders(url)

    marker = dest / ".source"
    marker.unlink(missing_ok=True)
    (dest / "shaders").mkdir(parents=True, exist_ok=True)

    for name, data in files.items():
        path = dest / name

        if path.is_file() and path.read_bytes() == data:
            continue

        path.write_bytes(data)

    if not local:
        marker.write_text(url)


def main():
    gcc = f"{TARGET}-gcc"

    if not shutil.which(gcc):
        raise SystemExit("Missing i686 MinGW. Run mise run deps first.")

    path = Path(os.getenv("DTTR_MINGW_CONFIG", ROOT / "mingw.toml"))

    with path.open("rb") as file:
        config = tomllib.load(file)

    compiler = subprocess.check_output([gcc, "-v"], stderr=subprocess.STDOUT)
    TOOLS.mkdir(parents=True, exist_ok=True)

    if os.getenv("DTTR_SKIP_SHADERS") != "1":
        install_shaders(config["shaders"]["url"])

    prepare_library("sdl3", config["sdl3"], install_sdl)
    prepare_library("sdl3_mixer", config["sdl3_mixer"], install_sdl)
    prepare_library("cmocka", config["cmocka"], build_cmocka, compiler)
    prepare_library("ffmpeg", config["ffmpeg"], build_ffmpeg, compiler)


if __name__ == "__main__":
    main()
