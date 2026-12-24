"""Make a Linux initramfs without extracting untrusted paths or running packages."""
from fetch import inputs, cache, Path
import shutil, tarfile, gzip
out = Path('../../android/app/src/main/assets/terminal')
for key in ['bios','vga']:
    shutil.copyfile(cache/key, out/(key+'.bin'))
for name in ['libv86.js','v86.wasm']:
    shutil.copyfile('node_modules/v86/build/'+name, out/name)
shutil.copyfile('node_modules/v86/LICENSE', out/'v86.txt')
shutil.copyfile('vm-lock.json', out/'guest.txt')
entries = {}
def put(name, mode, data=b''):
    entries[name] = mode, data
for key in inputs.keys()-{'bios','vga'}:
    with tarfile.open(cache/key, 'r:gz', ignore_zeros=True) as apk:
        for item in apk:
            name = item.name
            if key == 'linux-virt':
                if name=='boot/vmlinuz-virt':
                    (out/'linux.bin').write_bytes(apk.extractfile(item).read())
                    break
                continue
            if not name.startswith(('bin/','lib/','usr/bin/','usr/lib/','usr/share/git-core/')):
                continue
            if '/__pycache__/' in name or name.startswith('usr/libexec/'):
                continue
            if item.isfile():
                put(name, 0o100000 | (item.mode & 0o755), apk.extractfile(item).read())
            elif item.issym():
                put(name,0o120777,item.linkname.encode())
for directory in ['dev','proc','sys','home/penjaga','etc','tmp','usr/bin','usr/sbin','sbin']:
    put(directory,0o40755)
put('bin/sh',0o120777,b'busybox')
put('etc/passwd',0o100644,b'root:x:0:0::/:/bin/sh\npenjaga:x:1000:1000::/home/penjaga:/bin/bash\n')
put('etc/group',0o100644,b'root:x:0:\npenjaga:x:1000:\n')
put('init',0o100755,b'''#!/bin/sh
export PATH=/usr/bin:/bin:/sbin:/usr/sbin
/bin/busybox --install -s
mount -t devtmpfs dev /dev
mount -t proc proc /proc
hostname nara
chmod 1777 /tmp
chown 1000:1000 /home/penjaga
cd /home/penjaga
exec </dev/ttyS0 >/dev/ttyS0 2>&1
stty -echo -onlcr
ulimit -f 8192
ulimit -u 32
exec su -s /bin/bash penjaga -c /session
''')
put('session',0o100755,br'''#!/bin/bash
export HOME=/home/penjaga TERM=dumb LANG=C.UTF-8
export GIT_AUTHOR_NAME=penjaga GIT_AUTHOR_EMAIL=penjaga@nara.invalid
export GIT_COMMITTER_NAME=$GIT_AUTHOR_NAME GIT_COMMITTER_EMAIL=$GIT_AUTHOR_EMAIL
export GIT_PAGER=cat PYTHONDONTWRITEBYTECODE=1
echo SUAR_READY
while IFS= read -r token; do
  source_text=
  while IFS= read -r part && [[ -n "$part" ]]; do source_text+=$part; done
  eval "$(printf %s "$source_text" | base64 -d)" </dev/null
  printf '\036%s:%s\037' "$token" "$?"
done
''')
for name in list(entries):
    while '/' in name:
        name=name.rsplit('/',1)[0]
        entries.setdefault(name,(0o40755,b''))
archive=bytearray()
for i,(name,(mode,data)) in enumerate(sorted(entries.items())+[('TRAILER!!!',(0,b''))]):
    filename=name.encode()+b'\0'
    header=(i+1,mode,0,0,1,0,len(data),0,0,0,0,len(filename),0)
    archive.extend(b'070701'+b''.join(b'%08x'%n for n in header)+filename)
    archive.extend(bytes(-len(archive)%4))
    archive.extend(data)
    archive.extend(bytes(-len(archive)%4))
(out/'initrd.bin').write_bytes(gzip.compress(archive,compresslevel=3,mtime=0))
