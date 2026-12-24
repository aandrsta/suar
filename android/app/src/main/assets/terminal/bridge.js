let worker;
function start(linux, request) {
  window.answer = null;
  try {
    worker ??= new Worker(linux ? 'vm.js' : 'shell.js');
    worker.onmessage = ({data}) => { window.answer = data; };
    worker.onerror = fail;
    worker.postMessage(JSON.parse(request));
  } catch (_) { fail(); }
}
function fail() {
  worker?.terminate();
  worker = null;
  window.answer = {exitCode:125, stdout:'', stderr:'Worker gagal. Coba lagi.'};
}
