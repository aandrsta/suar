import { Bash, InMemoryFs, defineCommand } from 'just-bash/browser';

const limits = {
  maxExecutionTimeMs: 3000, maxLoopIterations: 1500, maxCommandCount: 3000,
  maxSourceBytes: 65536, maxFileSystemBytes: 524288, maxOutputSize: 32768,
  maxStringLength: 65536, maxLiveBytes: 8388608, maxBraceExpansionResults: 512,
  maxArrayElements: 2048, maxCallDepth: 32, maxTraversalEntries: 2048,
};
const system = /^\/(proc|dev|bin|usr)(\/|$)/;
const commands = 'pwd ls mkdir touch cp mv rm rmdir find cat echo printf grep head tail wc sort uniq cut env awk sed chmod bash sh true false sleep tr tee seq'.split(' ');
const ok = (stdout='') => ({stdout, stderr:'', exitCode:0});
const failure = (stderr, exitCode=1) => ({stdout:'', stderr, exitCode});

async function restore({files}) {
  const fs = new InMemoryFs({}, {maxTotalBytes: limits.maxFileSystemBytes});
  for (const [path,[body, mode]] of Object.entries(files)) {
    if (body === null) fs.mkdirSync(path,{recursive:true});
    else fs.writeFileSync(path,body);
    await fs.chmod(path,mode);
  }
  return fs;
}

async function snapshot(fs) {
  const files = Object.create(null);
  const paths = fs.getAllPaths().filter(p=>!system.test(p));
  if (paths.length>256) throw Error('Maksimal 256 berkas dan folder.');
  for (const path of paths) {
    const info = await fs.lstat(path);
    if (info.size>65536 || path.length>512) throw Error('Batas berkas 64 KiB atau path 512 karakter.');
    if (info.isSymbolicLink) throw Error('Symlink tidak tersedia.');
    files[path] = [info.isDirectory ? null : await fs.readFile(path),info.mode];
  }
  return files;
}

export async function run({state, command, history=[], action='run', path, original, body}) {
  const fs = await restore(state);
  let edit = null, clear = false;
  const customCommands = [
    defineCommand('edit',async (args,ctx)=>{
      if(args.length!==1) return failure('Gunakan edit "nama berkas".');
      const name=fs.resolvePath(ctx.cwd,args[0]);
      if(system.test(name) || (await fs.exists(name) && !(await fs.stat(name)).isFile))
        return failure('Pilih berkas latihan.');
      edit=name;
      return ok();
    }),
    defineCommand('help',async ()=>ok('Suar To Go • Bash virtual offline\n'+commands.join(' ')+
      '\ncd test [ export unset exit clear history help\nedit scripts/check-file.sh • buka editor\nTab melengkapi nama. Ctrl+C berhenti, Ctrl+L bersihkan.\nGit dan Python tersedia di Linux VM sementara.\n')),
    defineCommand('clear',async ()=>{clear=true;return ok()}),
    defineCommand('history',async ()=>ok(history.map((h,i)=>String(i+1)+'  '+h+'\n').join(''))),
  ];
  const bash = new Bash({fs,commands,customCommands,cwd:state.cwd,executionLimits:limits,
    processInfo:{uid:1000,gid:1000},env:state.env});
  let result=ok();
  if(action==='run') {
    // exec creates a fresh shell. Only interpolate an integer status.
    result=await bash.exec('(exit '+(state.status & 255)+')\n'+command,
      {rawScript:true,replaceEnv:true,env:state.env,cwd:state.cwd});
  } else {
    path=fs.resolvePath(state.cwd,path);
    if(system.test(path) || system.test(original||'')) return failure('Path sistem virtual hanya untuk baca.');
    if(action==='delete') await fs.rm(path);
    else if(action==='save') {
      if(path!==original && await fs.exists(path)) return failure('Nama sudah digunakan.');
      if(original && path!==original) await fs.mv(original,path);
      await fs.writeFile(path,body);
    } else throw Error('Operasi tidak dikenal.');
  }
  const files=await snapshot(fs);
  const env=result.env || state.env;
  const cwd=files[env.PWD]?.[0]===null ? env.PWD : files[state.cwd]?.[0]===null ? state.cwd : '/';
  env.PWD=cwd;
  if(JSON.stringify(env).length>16384) throw Error('Variabel melebihi 16 KiB.');
  const stdout=result.stdout.slice(0,32768);
  return {stdout, stderr:result.stderr.slice(0,32768-stdout.length),exitCode:result.exitCode,edit,clear,
    state:{files,env,cwd,status:result.exitCode}};
}

if (typeof self!=='undefined') self.onmessage=async ({data})=>{
  try { self.postMessage(await run(data)); }
  catch(e) { self.postMessage(failure(String(e.message).slice(0,240),125)); }
};
