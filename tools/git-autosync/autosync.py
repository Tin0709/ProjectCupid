"""One bounded launchd tick. No shell, no interactive authentication."""
import contextlib
import datetime
import fcntl
import json
import logging
from logging.handlers import RotatingFileHandler
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import time

ROOT = Path('/Users/tin/Desktop/Dev/ProjectCupid')
URL = 'https://github.com/Tin0709/ProjectCupid.git'
DATA = Path.home()/'Library/Application Support/ProjectCupidSync'
MAX = 20 * 1024 * 1024
REF = 'refs/heads/main'
BUSY = ('index.lock','HEAD.lock','refs/heads/main.lock','MERGE_HEAD','REBASE_HEAD',
        'rebase-apply','rebase-merge','CHERRY_PICK_HEAD','REVERT_HEAD','sequencer','BISECT_START')
SENSITIVE = re.compile(
    rb'-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----|gh[pousr]_[a-z0-9]{20,}|github_pat_[a-z0-9_]{20,}|'
    rb'(?:AKIA|ASIA)[A-Z0-9]{16}|sk-(?:proj-)?[a-z0-9_-]{20,}|AIza[\w-]{30,}|'
    rb'xox[baprs]-[\w-]{10,}|glpat-[\w-]{15,}|eyJ[\w-]{10,}\.[\w-]+\.[\w-]+|'
    rb'\b(?:https?|postgres(?:ql)?|mongodb(?:\+srv)?|redis|mysql)://[^\s/@]+:[^\s/@]+@|'
    rb'authorization[\x22\x27 ]*[:=]\s*[\x22\x27]?(?:basic|bearer)\s+\S+|'
    rb'(?:password|passwd|api[_-]?key|private[_-]?key|access[_-]?key|token|secret|client_secret)'
    rb'[\x22\x27 ]*[:=]\s*[\x22\x27]?[^\s\x22\x27,;}]+',re.I)
RISK = re.compile(r'(^|/)(\.env($|\.)|\.ssh/|\.aws/|\.gnupg/|\.netrc|\.npmrc|\.godot/|'
                  r'id_(rsa|ed25519|ecdsa)|google-services\.json|GoogleService-Info\.plist|'
                  r'[^/]*(credentials?|secrets?|passwords?|private[_-]?key|api[_-]?key|tokens?)([._-]|$))'
                  r'|\.(pem|p8|p12|pfx|key|keystore|jks|mobileprovision|kdbx|env|db|sqlite3?|'
                  r'zip|tar|gz|7z|rar|dmg|exe|dylib|so|dll|pck|apk|aab|ipa|log|tmp)$',re.I)
ASSETS = {'.png','.jpg','.jpeg','.webp','.gif','.wav','.ogg','.mp3','.flac','.ttf','.otf',
          '.woff','.woff2','.glb','.res','.scn','.ase','.aseprite','.psd','.kra','.ico','.bmp'}

class Skip(Exception):
    pass

def git(*args, index=None, timeout=25):
    env={k:v for k,v in os.environ.items() if not k.startswith('GIT_')}
    env.update(GIT_TERMINAL_PROMPT='0',GIT_OPTIONAL_LOCKS='0',GIT_NO_REPLACE_OBJECTS='1')
    if index:
        env['GIT_INDEX_FILE']=str(index)
    return subprocess.run(['/usr/bin/git','-c','core.fsmonitor=false','-c','push.followTags=false',
                           '-c','http.followRedirects=false',*args],cwd=ROOT,env=env,
                          stdin=subprocess.DEVNULL,stdout=subprocess.PIPE,stderr=subprocess.PIPE,
                          timeout=timeout,check=True).stdout

def rev(ref):
    return git('rev-parse','--verify',ref).strip().decode()

def guard(own=False):
    if ROOT.resolve()!=ROOT or (ROOT/'.git').is_symlink() or not (ROOT/'.git').is_dir():
        raise Skip('wrong root or Desktop permission')
    if any((ROOT/'.git'/p).exists() for p in BUSY[int(own):]):
        raise Skip('busy')
    if git('rev-parse','--show-toplevel').rstrip()!=os.fsencode(ROOT):
        raise Skip('wrong root')
    if git('symbolic-ref','-q','HEAD').strip()!=REF.encode():
        raise Skip('branch')
    for opt in [[],['--push']]:
        if git('remote','get-url',*opt,'--all','origin').splitlines()!=[URL.encode()]:
            raise Skip('wrong remote')
    if git('ls-files','-u') or git('diff','--cached','--name-only','-z','HEAD'):
        raise Skip('staged')

def check_name(path):
    name=os.fsdecode(path)
    if name.startswith('research/references/') and re.fullmatch(r'research/references/[^/]+/\.gitkeep',name):
        return
    if (name.lower().startswith(('research/references/','research/raw/','research/downloads/','research/cache/'))
            or RISK.search(name) or any(ord(c)<32 for c in name)):
        raise Skip('unsafe path '+ascii(name)[:200])

def inspect_tree(base, tip):
    changes=git('diff-tree','--raw','-r','-z','--no-renames','--no-commit-id',base,tip).split(b'\0')
    for meta,path in zip(changes[::2],changes[1::2]):
        _,mode,_,oid,status=meta.split()
        if status==b'D':
            continue
        check_name(path)
        label=ascii(os.fsdecode(path))[:200]
        if mode not in (b'100644',b'100755'):
            raise Skip('unsafe link or nested repository '+label)
        if int(git('cat-file','-s',oid))>MAX:
            raise Skip('large '+label)
        content=git('cat-file','blob',oid)
        binary=b'\0' in content
        if binary and Path(os.fsdecode(path)).suffix.lower() not in ASSETS:
            raise Skip('unsafe binary '+label)
        if SENSITIVE.search(content) or (binary and SENSITIVE.search(content.replace(b'\0',b''))):
            raise Skip('unsafe content '+label)

def checkpoint(old):
    # Own the real index lock exclusively. Build and validate a private index.
    folder=ROOT/'.git'
    lockfile=folder/'index.lock'
    with lockfile.open('xb') as out:
        try:
            guard(True)
            if rev('HEAD')!=old:
                raise Skip('HEAD changed')
            with tempfile.TemporaryDirectory(dir=folder) as tmp:
                private=Path(tmp)/'index'
                shutil.copyfile(folder/'index',private)
                git('add','-A','--','.',index=private,timeout=60)
                tree=git('write-tree',index=private).strip().decode()
                if tree==rev(old+'^{tree}'):
                    return old
                inspect_tree(old,tree)
                count=git('diff','--name-only','-z',old,tree).count(b'\0')
                message=f'chore: auto checkpoint {datetime.datetime.now():%Y-%m-%d %H:%M:%S} ({count} files)'
                new=git('commit-tree',tree,'-p',old,'-m',message).strip().decode()
                out.write(private.read_bytes())
                out.flush()
                os.fsync(out.fileno())
                guard(True)
                git('update-ref','-m',message,REF,new,old)
                os.replace(lockfile,folder/'index')
                logging.info('checkpoint %s (%s files)',new,count)
                return new
        finally:
            if lockfile.exists() and os.path.samestat(os.fstat(out.fileno()),lockfile.stat()):
                lockfile.unlink()

@contextlib.contextmanager
def lock():
    with (DATA/'worker.lock').open('a') as fp:
        try:
            fcntl.flock(fp,fcntl.LOCK_EX|fcntl.LOCK_NB)
        except BlockingIOError:
            raise Skip('locked')
        yield

def retry_file():
    return DATA/'retry.json'

def pause():
    (DATA/'paused').write_text('remote history changed or missing, review before resume\n')
    raise Skip('diverged or missing remote main, paused')

def remote_tip():
    result=git('ls-remote','--refs',URL,REF).split()
    if len(result)!=2 or result[1]!=REF.encode():
        pause()
    return result[0].decode()

def validate(base,head):
    if base!=head and base.encode() not in git('rev-list',head).splitlines():
        pause()

def run():
    if (DATA/"stopping").exists():
        return "stopping"
    if (DATA/'paused').exists():
        return 'paused'
    guard()
    head=rev('HEAD')
    tracked=rev('refs/remotes/origin/main')
    validate(tracked,head)
    paths=git('status','--porcelain=v1','-z','--untracked-files=all','--no-renames').split(b'\0')
    for entry in filter(None,paths):
        if entry[:2] not in (b'??',b' M',b' D',b' T'):
            raise Skip('staged')
        if entry[:2]!=b' D':
            path=entry[3:]
            check_name(path)
            file=ROOT/os.fsdecode(path)
            if file.is_symlink() or not file.is_file():
                raise Skip('unsafe file type')
            if file.stat().st_size>MAX:
                raise Skip('large '+ascii(os.fsdecode(path))[:200])
    retry=retry_file()
    failures,deadline=json.loads(retry.read_text()) if retry.exists() else (0,0)
    probe=DATA/'last-check'
    if not paths[0] and head==tracked and not failures and probe.exists() and time.time()-probe.stat().st_mtime<300:
        return 'idle'
    online=time.time()>=deadline
    if online:
        try:
            base=remote_tip()
            validate(base,head)
            validate(tracked,base)
            probe.touch()
        except (subprocess.CalledProcessError,subprocess.TimeoutExpired):
            online=False
    if paths[0]:
        head=checkpoint(head)
    if online:
        if base!=head:
            # Inspect all outgoing commits, including temporary secrets later removed.
            for line in git('rev-list','--parents',base+'..'+head).splitlines():
                parts=line.decode().split()
                inspect_tree(parts[1] if len(parts)>1 else '4b825dc642cb6eb9a060e54bf8d69288fbee4904',parts[0])
            guard()
            try:
                git('push','--no-force','--no-follow-tags','--recurse-submodules=no',URL,head+':'+REF,timeout=90)
                if remote_tip()!=head:
                    pause()
            except (subprocess.CalledProcessError,subprocess.TimeoutExpired) as err:
                if any(x in (err.stderr or b'') for x in [b'non-fast-forward',b'fetch first',b'[rejected]']):
                    pause()
                online=False
        if online:
            if tracked!=head:
                git('update-ref','refs/remotes/origin/main',head,tracked)
            retry.unlink(missing_ok=True)
            return 'pushed '+head if tracked!=head else 'idle'
    if time.time()<deadline:
        return 'backoff'
    delay=min(900,10*2**min(failures,7))
    retry.write_text(json.dumps([failures+1,time.time()+delay]))
    return f'retry in {delay}s (network, authentication or push failure)'

def tick():
    try:
        with lock():
            return run()
    except Skip as exc:
        return str(exc)

if __name__=='__main__':
    os.umask(0o077)
    DATA.mkdir(parents=True,exist_ok=True)
    handler=RotatingFileHandler(DATA/'sync.log',maxBytes=512*1024,backupCount=3)
    logging.basicConfig(handlers=[handler],level=logging.INFO,format='%(asctime)s %(message)s')
    try:
        result=tick()
    except Exception as exc:
        result='error '+type(exc).__name__+' '+str(getattr(exc,'returncode',''))
        if isinstance(exc,subprocess.CalledProcessError):
            result+=' git '+str(exc.cmd[7])
            for cause in (b'Operation not permitted',b'Permission denied',b'not a git repository',b'dubious ownership',b'unable to read',b'not a symbolic ref',b'cannot change to'):
                if cause in exc.stderr:
                    result+=' '+cause.decode()
    status=DATA/'status'
    if not status.exists() or result!=status.read_text():
        logging.info(result)
        status.write_text(result)
