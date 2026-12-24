import {V86} from 'v86';
import fs from 'node:fs';
const root='../../android/app/src/main/assets/terminal/';
function file(n){return {buffer:new Uint8Array(fs.readFileSync(root+n+'.bin')).buffer};}
const vm=new V86({wasm_path:root+'v86.wasm',bios:file('bios'),vga_bios:file('vga'),
  memory_size:192<<20,bzimage:file('linux'),initrd:file('initrd'),
  cmdline:'console=ttyS0,115200 tsc=reliable random.trust_cpu=on nokaslr rdinit=/init',autostart:true,
  disable_keyboard:true,disable_mouse:true,disable_speaker:true});
let s='';
vm.add_listener('serial0-output-byte',b=>{
 const c=String.fromCharCode(b);s+=c;
 if(c==='\n') {
   console.log(s.trim());
   if(s.includes('SUAR_READY')) vm.serial0_send('123\n'+Buffer.from('id; uname -r; git init -b main; python3 -c "print(42)"').toString('base64')+'\n\n');
   s='';
 }
 if(s.endsWith('\x1f')){console.log(s);process.exit(s.includes('123:0')?0:1);}
});
setTimeout(()=>process.exit(1),90000);
