#!/usr/bin/env python3
"""Fetch only explicitly selected, SHA256-catalogued project assets. Python 3.9+."""
import argparse,hashlib,json,os,re,sys,urllib.request,urllib.parse,time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
CATALOG=ROOT/'manifests/archives/download-catalog.json'
REPO='https://github.com/sefvcf/3d-zhongsheng-zhimen/releases/download/'
def sha(p):
 h=hashlib.sha256()
 with p.open('rb') as f:
  for block in iter(lambda:f.read(1024*1024),b''):h.update(block)
 return h.hexdigest()
def safe(n):
 if not isinstance(n,str) or not re.fullmatch(r'[A-Za-z0-9_.-]+',n) or n in ('.','..'):raise ValueError('Unsafe filename/tag in catalogue')
 return n
def validate(a):
 assert isinstance(a['size'],int) and a['size']>0
 assert re.fullmatch('[0-9a-f]{64}',a['sha256'])
 safe(a['release']);safe(a['name'])
def fetch(a,dest,verify_only):
 validate(a);name=a['name'];path=dest/name;tmp=dest/(name+'.partial-download')
 if path.exists():
  if not path.is_file() or path.stat().st_size!=a['size'] or sha(path)!=a['sha256']:
   raise FileExistsError('Existing different file not replaced: '+name)
  print('verified existing',name,flush=True);return
 if verify_only:raise FileNotFoundError('Missing '+name)
 dest.mkdir(parents=True,exist_ok=True)
 marker=dest/(name+'.partial-download.meta.json')
 expected={'name':name,'release':a['release'],'size':a['size'],'sha256':a['sha256']}
 if tmp.exists() and not marker.exists():raise FileExistsError('Unrecognized prior partial file; move it aside: '+name)
 if marker.exists():
  if not marker.is_file() or marker.is_symlink() or json.loads(marker.read_text('utf8'))!=expected:raise FileExistsError('Unrecognized partial metadata: '+name)
 else:
  with marker.open('x',encoding='utf8') as f:json.dump(expected,f)
 if tmp.exists() and (not tmp.is_file() or tmp.is_symlink() or tmp.stat().st_size>a['size']):raise FileExistsError('Unexpected partial-download file: '+name)
 url=REPO+urllib.parse.quote(a['release'],safe='')+'/'+urllib.parse.quote(name,safe='')
 for attempt in range(3):
  if tmp.exists() and tmp.stat().st_size==a['size']:
   if sha(tmp)!=a['sha256']:raise ValueError('Partial file checksum mismatch. Keep it separately or remove that failed partial explicitly, then retry.')
   break
  offset=tmp.stat().st_size if tmp.exists() else 0
  headers={'User-Agent':'Qinglan-ProjectArchive/1.0','Accept':'application/octet-stream'}
  if offset:headers['Range']=f'bytes={offset}-'
  req=urllib.request.Request(url,headers=headers)
  try:
   with urllib.request.urlopen(req,timeout=45) as resp:
    if offset and resp.status==206:
     expected=f'bytes {offset}-'
     if not (resp.headers.get('Content-Range','').startswith(expected) and resp.headers.get('Content-Range','').endswith('/'+str(a['size']))):raise RuntimeError('Unexpected HTTP Range response')
     mode='ab'
    elif resp.status==200:
     mode='wb' if tmp.exists() else 'xb'  # Only tool-created .partial-download temporary path.
    else:raise RuntimeError('Unexpected HTTP response status')
    with tmp.open(mode) as f:
     for block in iter(lambda:resp.read(1024*1024),b''):
      f.write(block)
      if f.tell()>a['size']:raise ValueError('Server returned more bytes than recorded in the catalogue')
   if tmp.stat().st_size==a['size']:break
   raise RuntimeError('Incomplete response; resumable temporary file retained')
  except (OSError,RuntimeError) as e:
   if attempt==2:raise
   print('Retrying',name,repr(e),flush=True);time.sleep(2+attempt*3)
 if tmp.stat().st_size!=a['size'] or sha(tmp)!=a['sha256']:raise ValueError('Downloaded bytes failed SHA-256: '+name)
 if path.exists():raise FileExistsError('Destination appeared during download: '+name)
 os.rename(tmp,path)
 print('downloaded and verified',name,a['size'],flush=True)
def main():
 ap=argparse.ArgumentParser(description=__doc__)
 ap.add_argument('--catalog',type=Path,default=CATALOG)
 ap.add_argument('--category',action='append',help='Repeat for more than one category; no category means list only')
 ap.add_argument('--dest',type=Path,help='Explicit output directory')
 ap.add_argument('--verify-only',action='store_true')
 a=ap.parse_args()
 doc=json.loads(a.catalog.read_text('utf8'));assert doc['schema']==1
 assets=doc['assets']
 for row in assets:validate(row)
 groups={}
 for row in assets:
  s=groups.setdefault(row['category'],[0,0]);s[0]+=1;s[1]+=row['size']
 if not a.category:
  for key,(count,size) in groups.items():print(key,count,'assets',size,'bytes')
  print('Nothing downloaded. Use --category <category> --dest <folder>.')
  return
 if not a.dest:ap.error('--dest required for download or verification')
 if any(x not in groups for x in a.category):ap.error('Unknown category; list available codes first')
 selected=[row for row in assets if row['category'] in set(a.category)]
 names=[x['name'] for x in selected];assert len(set(names))==len(names),'duplicate destination names'
 for row in selected:fetch(row,a.dest.resolve(),a.verify_only)
 print('VERIFIED',len(selected),'assets',sum(x['size'] for x in selected),'bytes. Follow the corresponding archive reconstruction tool if split.')
if __name__=='__main__':main()
