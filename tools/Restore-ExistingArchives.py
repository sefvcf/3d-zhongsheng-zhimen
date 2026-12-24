#!/usr/bin/env python3
"""Validate and optionally restore the two existing game source/still archives."""
from pathlib import Path,PurePosixPath
import argparse,json,hashlib,zipfile,shutil,sys
from contextlib import ExitStack
NAMES={"Game-Art-Source-Archive.zip","GameplayHistory-SourceAndStills.zip"}
def hash_stream(f):
 h=hashlib.sha256()
 for p in iter(lambda:f.read(1024*1024),b""):h.update(p)
 return h.hexdigest()
def hash_file(p):
 with p.open("rb") as f:return hash_stream(f)
def safe_rel(s):
 p=PurePosixPath(s)
 if not isinstance(s,str) or not s or p.is_absolute() or "\\" in s or ":" in s or any(x in {".",".."} for x in s.split("/")):raise ValueError("unsafe relative path")
 return Path(*p.parts)
def path_under(root,s):
 r=root.resolve()
 p=(r/safe_rel(s)).resolve()
 if r not in p.parents:raise ValueError("path outside explicit root")
 return p
def check_payload(z,name,expected,cache):
 key=(id(z),name)
 if key not in cache:
  safe_rel(name)
  with z.open(name) as f:cache[key]=hash_stream(f)
 if cache[key]!=expected:raise ValueError("member SHA mismatch: "+name)
def main():
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument("--art",type=Path,default=Path("Game-Art-Source-Archive.zip"))
 p.add_argument("--history",type=Path,default=Path("GameplayHistory-SourceAndStills.zip"))
 p.add_argument("--index",type=Path,default=Path(__file__).resolve().parents[1]/"manifests"/"archives"/"ExistingArchiveIndex.json")
 p.add_argument("--runtime-root",type=Path,help="optional separately delivered project root for exact runtime-dedup files")
 p.add_argument("--output",type=Path,help="explicit existing empty or controlled output directory; omitted means verify-only")
 args=p.parse_args()
 data=json.loads(args.index.read_text(encoding="utf8"))
 if data.get("schema")!=1 or {x["file"] for x in data["archives"]}!=NAMES:raise ValueError("wrong archive manifest")
 paths={"Game-Art-Source-Archive.zip":args.art,"GameplayHistory-SourceAndStills.zip":args.history}
 for rec in data["archives"]:
  f=paths[rec["file"]]
  if f.stat().st_size!=rec["size"] or hash_file(f)!=rec["sha256"]:raise ValueError("archive size/SHA mismatch: "+rec["file"])
 if args.output and not args.output.is_dir():raise ValueError("output directory must already exist")
 checked=0;pending=0;done=0;identical=0;cache={}
 with ExitStack() as stack:
  z={name:stack.enter_context(zipfile.ZipFile(path)) for name,path in paths.items()}
  # Verify every source and target path before writing anything.
  for e in data["items"]:
   safe_rel(e["original_relative_path"]);safe_rel(e["restore_path"]);safe_rel(e["member_or_runtime_path"])
   if e["locator"]=="zip":check_payload(z[e["archive"]],e["member_or_runtime_path"],e["sha256"],cache)
   elif e["locator"]=="runtime":
    if args.runtime_root is None:
     pending+=1;continue
    src=path_under(args.runtime_root,e["member_or_runtime_path"])
    if not src.is_file() or hash_file(src)!=e["sha256"]:raise ValueError("separately delivered runtime source mismatch: "+e["member_or_runtime_path"])
   else:raise ValueError("unknown locator")
   checked+=1
  if args.output:
   for e in data["items"]:
    if e["locator"]=="runtime" and args.runtime_root is None:continue
    out=path_under(args.output,e["restore_path"])
    if out.exists():
     if not out.is_file() or hash_file(out)!=e["sha256"]:raise FileExistsError("refusing to overwrite different bytes: "+e["restore_path"])
     identical+=1;continue
    out.parent.mkdir(parents=True,exist_ok=True)
    # Exclusive creation: do not replace user files.
    with out.open("xb") as w:
     source=z[e["archive"]].open(e["member_or_runtime_path"]) if e["locator"]=="zip" else path_under(args.runtime_root,e["member_or_runtime_path"]).open("rb")
     with source:shutil.copyfileobj(source,w,1024*1024)
    if hash_file(out)!=e["sha256"]:raise ValueError("restored file hash mismatch")
    done+=1
 print(f"VERIFIED {checked} indexed paths; runtime aliases pending {pending}; materialized {done}; identical existing {identical}")
 if pending:print("Runtime-dedup aliases are intentionally not fabricated. Supply an exact matching --runtime-root.")
if __name__=="__main__":main()
