import {build} from 'esbuild';
import {copyFileSync as copy,readFileSync,readdirSync,writeFileSync,existsSync} from 'node:fs';
const to='../../android/app/src/main/assets/terminal/';
// just-bash 3.6.5 hardcodes ls mode strings. Adapt all long listings
// to the actual InMemoryFs mode. Fail closed when upgrading the bundle.
const modes={name:'virtual-modes',setup(builder){
  builder.onLoad({filter:/browser\.js$/},({path})=>{
    let contents=readFileSync(path,'utf8');
    for(const [from,to] of [
      ['stdout:`-rw-r--r-- 1 user user','stdout:`${suarMode(g)} 1 penjaga penjaga'],
      ['M.isDirectory?"drwxr-xr-x":"-rw-r--r--"','suarMode(M)'],
      ['S.isDirectory?"drwxr-xr-x":"-rw-r--r--"','suarMode(S)'],
    ]) {
      if(!contents.includes(from)) throw Error('Check just-bash ls implementation');
      contents=contents.replace(from,to);
    }
    contents=contents.replaceAll(' 1 user user ', ' 1 penjaga penjaga ');
    return {contents:contents+'\nfunction suarMode(s){return (s.isDirectory?"d":"-")+[..."rwxrwxrwx"].map((c,i)=>s.mode&(256>>i)?c:"-").join("")}'};
  });
}};
await build({entryPoints:['shell.mjs'], plugins:[modes],target:'chrome100', bundle:true,minify:true,
  alias:{'node:zlib':'./no-compression.js'},outfile:to+'shell.js'});
copy('node_modules/just-bash/LICENSE',to+'just-bash.txt');
// Include dependency notices even for optional utilities disabled in the UI.
let notices='Build dependency inventory • see scripts/terminal/package-lock.json\n';
for(const [path,p] of Object.entries(JSON.parse(readFileSync('package-lock.json')).packages)){
  if(!path)continue;
  notices+='\n'+path+' '+p.version+' • '+p.license+'\n';
  if(!existsSync(path))continue;
  for(const name of readdirSync(path).filter(s=>/^(license|licence|notice)(\.txt|\.md)?$/i.test(s))){
    notices+=readFileSync(path+'/'+name,'utf8')+'\n';
  }
}
writeFileSync(to+'notices.txt',notices);
