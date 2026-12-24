self.onunhandledrejection=()=>postMessage({stdout:'',stderr:'Gagal memuat VM lokal.',exitCode:125});
importScripts('libv86.js');
let vm, pending, token, bytes=[];
const load=async name=>{
  const response=await fetch(name+'.bin');
  if(!response.ok) throw Error('asset');
  return {buffer:await response.arrayBuffer()};
};
async function boot(){
  const [bios,vga_bios,bzimage,initrd]=await Promise.all(['bios','vga','linux','initrd'].map(load));
  vm=new V86({bios,vga_bios,bzimage,initrd,memory_size:192<<20,wasm_path:'v86.wasm',
    cmdline:'quiet console=ttyS0,115200 tsc=reliable random.trust_cpu=on nokaslr rdinit=/init',
    disable_keyboard:true,disable_mouse:true,disable_speaker:true,autostart:true});
  return new Promise(resolve=>{
    let ready=false;
    vm.add_listener('serial0-output-byte',b=>{
      if(bytes.length>32768) {
        vm.stop();
        postMessage({stdout:'',stderr:'Batas keluaran VM. Mulai ulang VM.',exitCode:125});
        close();
        return;
      }
      bytes.push(b);
      if(!ready && b===10){
        if(new TextDecoder().decode(new Uint8Array(bytes)).includes('SUAR_READY')){
          ready=true;
          resolve();
        }
        bytes=[];
      } else if(ready && b===31 && pending){
        const text=new TextDecoder().decode(new Uint8Array(bytes));
        const index=text.lastIndexOf('\x1e'+token+':');
        if(index<0) return;
        const code=Number(text.slice(index+token.length+2,-1));
        bytes=[];
        pending=false;
        postMessage({stdout:text.slice(0,index),stderr:'',exitCode:code});
      }
    });
  });
}
onmessage=async ({data})=>{
  if(!vm) await boot();
  token=crypto.getRandomValues(new Uint32Array(2)).join('');
  const encoded=btoa(String.fromCharCode(...new TextEncoder().encode(data.command)));
  pending=true;
  vm.serial0_send(token+'\n');
  for(const line of encoded.match(/.{1,512}/g)||[]) {
    vm.serial0_send(line+'\n');
    await new Promise(resolve=>setTimeout(resolve,15));
  }
  vm.serial0_send('\n');
};
