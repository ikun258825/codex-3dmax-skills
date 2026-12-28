"""Repack a Max Archive using an already version-verified MAX source.

Preserves the native ZIP as .native-backup. Does not validate MAX version.
"""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
from zipfile import ZipFile, ZIP_DEFLATED


def finalize(source, archive):
    source = Path(source).resolve(strict=True)
    archive = Path(archive).resolve(strict=True)
    if source.suffix.lower() != '.max' or archive.suffix.lower() != '.zip':
        raise ValueError('Expected .max source and existing .zip archive')
    backup = archive.with_name(archive.name + '.native-backup')
    temporary = archive.with_name(archive.name + '.repacking')
    if backup.exists() or temporary.exists():
        raise FileExistsError('Backup or temporary exists; inspect before retrying')
    with ZipFile(archive) as z:
        if z.testzip() is not None:
            raise ValueError('Native ZIP failed CRC validation')
        entries = [(i, z.read(i.filename)) for i in z.infolist()]
    if sum(i.filename.lower().endswith('.max') for i, _ in entries) != 1:
        raise ValueError('Expected one scene; archive left intact')
    resources = [(i, b) for i, b in entries
                 if not i.filename.lower().endswith('.max')
                 and i.filename.upper() != 'MAXFILES.TXT']
    if any(i.filename == source.name for i, _ in resources):
        raise ValueError('Scene filename conflicts with resource')
    payload = source.read_bytes()
    shutil.copy2(archive, backup)
    with ZipFile(temporary, 'w', compression=ZIP_DEFLATED) as z:
        z.writestr(source.name, payload)
        for info, data in resources:
            z.writestr(info, data)
        manifest = '\ufeff' + '\r\n'.join(
            [source.name] + [i.filename for i, _ in resources if not i.is_dir()])
        z.writestr('MAXFILES.TXT', manifest.encode('utf-8'))
    with ZipFile(temporary) as z:
        if z.testzip() is not None or z.read(source.name) != payload:
            raise ValueError('Repacked scene validation failed; original preserved')
        for info, data in resources:
            if z.read(info.filename) != data:
                raise ValueError('Resource changed; original preserved')
    temporary.replace(archive)
    return {'archive': str(archive), 'native_backup': str(backup),
            'resources': len(resources), 'scene_identical': True,
            'source_sha256': hashlib.sha256(payload).hexdigest(),
            'max_version_checked_by_this_script': False}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', required=True)
    parser.add_argument('--archive', required=True)
    args = parser.parse_args()
    print(json.dumps(finalize(args.source, args.archive), ensure_ascii=False, indent=2))
