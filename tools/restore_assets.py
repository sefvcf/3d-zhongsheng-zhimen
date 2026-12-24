#!/usr/bin/env python3
"""Restore immutable art originals from the versioned release (Python 3.9+)."""
import argparse,hashlib,json,os,shutil,subprocess,tempfile,zipfile
from pathlib import Path,PurePosixPath
ROOT=Path(__file__).resolve().parents[1]; M=json.loads((ROOT/'manifests/runtime-files.json').read_text('utf8'))
def sha(path):
 h=hashlib.sha256()
 with path.open('rb') as f:
  for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
 return h.hexdigest()
def main():
 ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--archive',type=Path,help='Use the downloaded qinglan-source-models.zip instead of gh');ap.add_argument('--verify-only',action='store_true',help='Verify the complete checkout without changing any file');a=ap.parse_args()
 records=M['files'];big=[r for r in records if r['storage']=='release']
 for row in records:
  p=PurePosixPath(row['path']);assert not p.is_absolute() and '..' not in p.parts and '\\' not in str(p)
  assert str(p).startswith('outputs/Hamlet/Walk/')
 if not a.verify_only and any(not (ROOT/r['path']).is_file() for r in big):
  with tempfile.TemporaryDirectory(prefix='qinglan-art-') as t:
   arc=a.archive
   if not arc:
    if not shutil.which('gh'):raise SystemExit('Install/authenticate GitHub CLI, or download the versioned release asset and supply --archive PATH.')
    subprocess.run(['gh','release','download',M['snapshot'],'--repo','sefvcf/3d-zhongsheng-zhimen','--pattern',M['asset'],'--dir',t],check=True)
    arc=Path(t)/M['asset']
   if not arc.is_file() or arc.stat().st_size!=M['archive_size'] or sha(arc)!=M['archive_sha256']:raise SystemExit('Archive size or SHA-256 mismatch; no files restored.')
   with zipfile.ZipFile(arc) as z:
    if len(z.namelist())!=len(big) or set(z.namelist())!={r['path'] for r in big}:raise SystemExit('Archive entries do not match the manifest.')
    for row in big:
     dst=ROOT/row['path']
     if dst.exists():
      if not dst.is_file() or sha(dst)!=row['sha256']:raise SystemExit('Existing, possibly edited file differs: '+row['path']+'; left untouched.')
      continue
     dst.parent.mkdir(exist_ok=True,parents=True)
     with tempfile.NamedTemporaryFile(dir=dst.parent,delete=False) as temp:
      tmp=Path(temp.name)
      try:
       with z.open(row['path']) as source:shutil.copyfileobj(source,temp,1024*1024)
      except BaseException:
       temp.close();tmp.unlink(missing_ok=True);raise
     try:
      if tmp.stat().st_size!=row['size'] or sha(tmp)!=row['sha256']:raise SystemExit('Restored file failed authentication: '+row['path'])
      if dst.exists():raise SystemExit('Refusing to overwrite a newly created file: '+row['path'])
      os.replace(tmp,dst)
     finally:tmp.unlink(missing_ok=True)
 bad=[r['path'] for r in records if not (ROOT/r['path']).is_file() or (ROOT/r['path']).stat().st_size!=r['size'] or sha(ROOT/r['path'])!=r['sha256']]
 if bad:raise SystemExit('Missing or modified snapshot files:\n'+'\n'.join(bad))
 print('OK: all '+str(len(records))+' Godot project files match their recorded size and SHA-256.')
if __name__=='__main__':main()
