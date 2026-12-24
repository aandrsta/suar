"""Fetch build inputs only. No guest software runs on the build machine."""
from pathlib import Path
import concurrent.futures, json, tarfile, urllib.request, hashlib, re

base = 'https://dl-cdn.alpinelinux.org/alpine/v3.22/main/x86/'
cache = Path('cache')
cache.mkdir(exist_ok=True)
lock = Path('vm-lock.json')

def fetch(item):
    name, info = item
    file = cache / name
    if not file.exists() or not file.stat().st_size:
        data = urllib.request.urlopen(info['url'], timeout=90).read()
    else:
        data = file.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if info.setdefault('sha256', digest) != digest:
        raise ValueError('Checksum mismatch ' + name)
    if not file.exists() or not file.stat().st_size:
        file.write_bytes(data)
    print(name, len(data), flush=True)

if lock.exists():
    inputs = json.loads(lock.read_text())
else:
    fetch(('index', {'url': base + 'APKINDEX.tar.gz'}))
    with tarfile.open(cache/'index') as t:
        records = t.extractfile('APKINDEX').read().decode().strip().split('\n\n')
    packages = {}
    for record in records:
        p = {line[0]: line[2:] for line in record.splitlines() if line}
        packages[p['P']] = p
        for soname in p.get('p', '').split():
            packages[soname.split('=')[0]] = p
    bios = 'https://raw.githubusercontent.com/copy/v86/master/bios/'
    inputs = {k: {'url': bios + v, 'license':'LGPL-3.0'} for k,v in [('bios','seabios.bin'),('vga','vgabios.bin')]}
    def include(name):
        p = packages[name]
        key = p['P']
        if key in inputs:
            return
        inputs[key] = dict(url=base+key+'-'+p['V']+'.apk', license=p['L'],
                           source='https://gitlab.alpinelinux.org/alpine/aports/-/tree/'+p['c']+'/main/'+p['o'])
        for dep in p.get('D','').split():
            if dep.startswith('so:'):
                include(re.split('[<=>]',dep)[0])
    for pkg in ['linux-virt','busybox','git','python3','bash']:
        include(pkg)
with concurrent.futures.ThreadPoolExecutor(6) as pool:
    list(pool.map(fetch, inputs.items()))
lock.write_text(json.dumps(inputs, indent=2)+'\n')
