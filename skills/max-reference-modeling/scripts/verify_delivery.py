"""Read-only, exact ZIP vs delivery folder comparison. Does not load MAX or extract."""
import argparse
import hashlib
from pathlib import Path, PureWindowsPath
import sys
from zipfile import ZipFile, BadZipFile


def digest(stream):
    sha = hashlib.sha256()
    for block in iter(lambda: stream.read(1024 * 1024), b""):
        sha.update(block)
    return sha.hexdigest()


def check_name(name):
    parts = name.split("/")
    if ("\\" in name or PureWindowsPath(name).drive or
            any(part in ("", ".", "..") or part.endswith((" ", ".")) or
                any(ch in '<>:"|?*' or ord(ch) < 32 for ch in part) or
                part.partition(".")[0].upper() in RESERVED for part in parts)):
        raise ValueError(f"invalid Windows path: {name!r}")
    return name.casefold()


RESERVED = {"CON", "PRN", "AUX", "NUL"} | {
    f"{base}{i}" for base in ("COM", "LPT") for i in range(1, 10)
}


def folder_files(root):
    if not root.is_dir():
        raise ValueError(f"not a directory: {root}")
    files = {}
    for p in root.rglob("*"):
        if p.is_symlink() or getattr(p, "is_junction", lambda: False)():
            raise ValueError(f"link in folder: {p}")
        if p.is_file():
            files[p.relative_to(root).as_posix()] = p
    if not files:
        raise ValueError(f"empty directory: {root}")
    return files


def same_names(expected, actual, label):
    missing = sorted(set(expected) - set(actual))
    extra = sorted(set(actual) - set(expected))
    if missing or extra:
        raise ValueError(f"{label}: missing={missing}, extra={extra}")


def verify(archive, expected_dir, extracted_dir=None):
    expected = folder_files(expected_dir)
    extracted = folder_files(extracted_dir) if extracted_dir is not None else None
    if extracted is not None:
        same_names(expected, extracted, "extracted")
    with ZipFile(archive) as z:
        files, seen = {}, set()
        for info in z.infolist():
            name = info.filename[:-1] if info.is_dir() else info.filename
            key = check_name(name)
            if key in seen:
                raise ValueError(f"duplicate Windows path: {name}")
            seen.add(key)
            if (info.external_attr >> 16) & 0o170000 == 0o120000:
                raise ValueError(f"link in ZIP: {name}")
            if not info.is_dir():
                files[name] = info
            elif info.file_size:
                raise ValueError(f"nonempty directory entry: {name}")
        same_names(expected, files, "ZIP")
        for name, src in sorted(expected.items()):
            if src.stat().st_size != files[name].file_size:
                raise ValueError(f"wrong size in ZIP: {name}")
            with src.open("rb") as stream:
                wanted = digest(stream)
            with z.open(files[name]) as stream:  # read to EOF for CRC
                if digest(stream) != wanted:
                    raise ValueError(f"wrong SHA256 in ZIP: {name}")
            if extracted is not None:
                with extracted[name].open("rb") as stream:
                    if digest(stream) != wanted:
                        raise ValueError(f"wrong extracted SHA256: {name}")
            print(wanted, name)
        print(f"PASS files={len(files)} CRC+SHA256 extracted={extracted is not None}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("zip", type=Path)
    parser.add_argument("expected", type=Path, help="curated folder mirroring ZIP root")
    parser.add_argument("--extracted", type=Path, help="optional clean, relocated copy")
    args = parser.parse_args()
    try:
        verify(args.zip, args.expected, args.extracted)
    except (OSError, BadZipFile, ValueError, RuntimeError, EOFError) as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        sys.exit(1)
