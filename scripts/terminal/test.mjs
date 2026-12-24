// Exercise the same bundled entry Android ships, including the ls adapter.
let answer;
globalThis.self={postMessage:r=>{answer=r}};
await import('../../android/app/src/main/assets/terminal/shell.js');
async function run(data){await self.onmessage({data});return answer;}
import c from '../../assets/campaign/01.json' with {type:'json'};
import assert from 'node:assert/strict';
const home='/home/penjaga';
let state={files:{'/':[null,493],[home]:[null,493]},cwd:home,env:{USER:'penjaga',HOME:home,PATH:'/bin:/usr/bin'},status:0};
async function exec(command, code=0) {
 const o=await run({state,command});
 assert.equal(o.exitCode,code,o.stderr);
 state=JSON.parse(JSON.stringify(o.state));
 return o.stdout;
}
const blocks=i=>c.quests[i].example.split('\n\n');
for(const b of blocks(0)) await exec(b);
assert.equal(await exec('cat public/index.html'),'<h1>Rute Nara — v1</h1>\n');
await exec('export X=ok; false',1);
assert.equal(await exec('echo $? "$X"'),'1 ok\n');
await exec('edit foo');await exec('foobar',127);await exec('help');await exec('history');
state=(await run({state,action:'save',path:'scripts/check-file.sh',body:blocks(1)[0]})).state;
const modes=await exec(blocks(1)[1]);
assert.match(modes,/-rw-r--r--[\s\S]*-rwxr--r--/);
assert.equal(await exec(blocks(1)[2]),'0\n1\n');
await exec(blocks(3)[0]);
assert.equal(await exec(blocks(3)[1]),'public/health 0\nnotes/data uji 0\nnotes/bad 1\nnotes/double 1\nnotes/hilang 1\n');
for(const [i,b] of blocks(4).entries()) assert.equal(await exec(b),['gagal\n0\n','gagal\n1\n','0\n1\n'][i]);
for(const b of blocks(5)) await exec(b);
assert.equal(await exec('cat notes/tiba.txt'), 'Nara\nSela\n');
assert.equal(await exec('cat notes/peringatan.txt'), 'Terlambat: Aru\n');
assert.equal(await exec('printf "z\\na\\na\\n" | sort | uniq | head -1'),'a\n');
assert.equal(await exec('printf "x:y\\n" | cut -d: -f2 | tail -1'),'y\n');
assert.equal(await exec('echo awal > log; echo akhir >> log; grep akhir < log'),'akhir\n');
assert.equal(await exec('unset X; test -z "$X" && echo ok'),'ok\n');
assert.equal(await exec('printf "abc\\n" | sed s/a/d/'),'dbc\n');
assert.equal(await exec('for i in 1 2; do echo "$i"; done'),'1\n2\n');
assert.equal(await exec('cat public/* | wc -l').then(s=>s.trim()),'2');
assert.equal((await run({state,command:'touch note{1..270}'})).exitCode,126);
assert.equal((await run({state,command:'touch '+Array.from({length:260},(_,i)=>'f'+i).join(' ')})).exitCode,125);
assert.equal((await run({state,command:'while true; do :; done'})).exitCode!==0,true);
console.log('MQ-1 MQ-2 D1 B1 S1, shell, limits OK');
