"""Integration test using only disposable local repositories."""
import tempfile
from pathlib import Path
import subprocess
import os
import autosync as a

def git(*args, at=None):
    return subprocess.check_output(['git', *args], cwd=at, text=True).strip()

def run(tmp):
    home = Path(tmp).resolve()
    repo = home/'project'
    remote = home/'remote.git'
    git('init','-q','--bare','-b','main',str(remote))
    git('init','-q','-b','main',str(repo))
    os.chdir(repo)
    git('config','user.name','Tester')
    git('config','user.email','local@example.invalid')
    git('remote','add','origin',str(remote))
    Path('first.md').write_text('first')
    git('add','.')
    git('commit','-qm','initial')
    git('push','-qu','origin','main')
    a.ROOT, a.URL, a.DATA = repo, str(remote), home/'state'
    a.DATA.mkdir()
    head = lambda: git('rev-parse','HEAD')
    server = lambda: git('rev-parse','main',at=remote)
    def blocked(expected):
        old=head()
        result=a.tick()
        assert expected in result and head()==old,(result,expected)
    blocked('idle')
    Path('second.md').write_text('manual')
    git('add','second.md')
    staged=git('write-tree')
    Path('second.md').write_text('edited')
    blocked('staged')
    assert git('write-tree')==staged
    git('commit','-qm','manual')
    for name in ['index.lock','MERGE_HEAD','CHERRY_PICK_HEAD','rebase-merge','rebase-apply','sequencer']:
        marker=Path('.git')/name
        marker.write_text('keep')
        blocked('busy')
        assert marker.read_text()=='keep'
        marker.unlink()
    git('switch','-qc','other')
    blocked('branch')
    git('switch','-q','main')
    git('remote','set-url','--push','origin',str(home/'wrong'))
    blocked('remote')
    git('remote','set-url','--push','origin',str(remote))
    with a.lock():
        blocked('locked')
    risk=Path('note.md')
    for value in ['pass'+'word: '+ 'x'*10,'gh'+'p_'+'a'*36, '-----BEGIN '+'PRIVATE KEY-----']:
        risk.write_text(value)
        blocked('unsafe')
    risk.write_bytes(b'x'*(a.MAX+1))
    blocked('large')
    risk.rename('.env')
    blocked('unsafe')
    Path('.env').unlink()
    Path('first.md').rename('renamed file.md')
    assert 'pushed' in a.tick() and server()==head()
    assert not git('status','--porcelain')
    Path('renamed file.md').unlink()
    Path('new.md').write_text('new')
    remote.rename(home/'offline')
    assert 'retry' in a.tick()
    old=head()
    assert 'backoff' in a.tick() and head()==old
    (home/'offline').rename(remote)
    a.retry_file().unlink()
    assert 'pushed' in a.tick() and head()==old==server()
    blocked('idle')
    risk.write_text('api'+'_key = '+ 'X'*24)
    git('add','.')
    git('commit','-qm','bad manual')
    blocked('unsafe')
    assert server()==old
    print('PASS: idle, staging, locks, operations, branch, remote, secrets, size, edit/rename/delete/add, offline, retry, manual history')

    git('clone','-q',str(remote),str(home/'other'))
    git('-c','user.name=Other','-c','user.email=other@example.invalid','commit','--allow-empty','-qm','remote change',at=home/'other')
    git('push','-q',at=home/'other')
    blocked('diverged')
    blocked('paused')
    print('PASS: divergent remote pauses without changing local history')

if __name__=='__main__':
    with tempfile.TemporaryDirectory() as tmp:
        run(tmp)
