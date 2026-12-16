'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const http = require('node:http');
const {spawn} = require('node:child_process');
const root = path.resolve(process.argv[2] || 'build/web');
const edge = process.env.STUDIO_BROWSER || 'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe';
const sizes = [[390,844],[320,720],[1440,1000]];
const failures = [];
const types = {'.html':'text/html','.css':'text/css','.js':'text/javascript','.webp':'image/webp','.xml':'application/xml','.pdf':'application/pdf'};
const server = http.createServer((req,res) => {
  const url = new URL(req.url,'http://localhost');
  let file = path.resolve(root,'.'+url.pathname);
  if (url.pathname === '/') file = path.join(root,'index.html');
  else if (!path.extname(file)) file += '.html';
  if (!file.startsWith(root+path.sep) || !fs.existsSync(file)) {
    res.statusCode = 404;
    file = path.join(root,'404.html');
  }
  res.setHeader('Content-Type', types[path.extname(file)] || 'application/octet-stream');
  fs.createReadStream(file).pipe(res);
});
const sleep = ms => new Promise(r => setTimeout(r,ms));
function connect(socket) {
  const pending = new Map();
  let id = 0;
  socket.addEventListener('message', e => {
    const m = JSON.parse(e.data);
    if (m.method === 'Runtime.exceptionThrown') failures.push(m.params.exceptionDetails.text);
    if (!m.id || !pending.has(m.id)) return;
    const [resolve,reject] = pending.get(m.id);
    pending.delete(m.id);
    m.error ? reject(Error(m.error.message)) : resolve(m.result);
  });
  return (method,params={}) => new Promise((res,rej) => {
    const i = ++id;
    pending.set(i,[res,rej]);
    socket.send(JSON.stringify({id:i,method,params}));
  });
}
async function main() {
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  const base = 'http://127.0.0.1:'+server.address().port;
  const profile = fs.mkdtempSync(path.join(os.tmpdir(),'studio-browser-'));
  const proc=spawn(edge,['--headless=new','--disable-gpu','--no-first-run','--remote-debugging-port=0','--user-data-dir='+profile,'about:blank'],{windowsHide:true,stdio:'ignore'});
  let openError;
  proc.on('error',e=>{openError=e;});
  try {
    const portFile=path.join(profile,'DevToolsActivePort');
    for(let i=0;i<80&&!fs.existsSync(portFile)&&!openError;i++) await sleep(120);
    if(openError) throw openError;
    const port=fs.readFileSync(portFile,'utf8').split('\n')[0];
    const targets=await (await fetch('http://127.0.0.1:'+port+'/json/list')).json();
    const socket = new WebSocket(targets.find(t=>t.type==='page').webSocketDebuggerUrl);
    await new Promise((resolve,reject)=>{socket.addEventListener('open',resolve,{once:true});socket.addEventListener('error',reject,{once:true});});
    const send=connect(socket);
    const evalIn=async expression => {
      const x=await send('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});
      if(x.exceptionDetails) throw Error(x.exceptionDetails.text);
      return x.result.value;
    };
    let navigation=0; const open=async (pathname, hash = '') => {
      await send('Page.navigate',{url:base+pathname+'?test='+ ++navigation+hash});
      for(let i=0;i<80;i++) {
        try{if(await evalIn('location.pathname === '+JSON.stringify(pathname)+' && document.readyState === "complete" && location.hash === '+JSON.stringify(hash)))return;}catch{}
        await sleep(100);
      }
      throw Error('Page did not load: '+pathname);
    };
    await send('Page.enable');
    await send('Runtime.enable');
    await send('Emulation.setEmulatedMedia',{features:[{name:'prefers-reduced-motion',value:'no-preference'}]});
    for(const [width,height] of sizes){
      await send('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:width<500});
      for (const [legacy, section] of [['works','work'],['freelance','contact']]) {
        await open('/', '#'+legacy);
        const check=async()=>await evalIn('(() => { const anchor=document.getElementById('+JSON.stringify(legacy)+'); const target=document.getElementById('+JSON.stringify(section)+'); if (!anchor || anchor.nextElementSibling!==target) return false; const heading=target.querySelector("h2").getBoundingClientRect(); return {ok: scrollY>0 && heading.top>=0 && heading.bottom<=innerHeight, scrollY, top:heading.top, bottom:heading.bottom}; })()');
        let reached;
        for(let i=0;i<30;i++){reached=await check();if(reached?.ok)break;await sleep(50);}
        assert.ok(reached?.ok, 'legacy anchor '+legacy+' at width '+width+': '+JSON.stringify(reached));
      }
      await open('/');
      for (const [path,name] of [['cutcount','CutCount'],['copyflutter','CopyFlutter']]) {
        assert.equal(await evalIn('document.querySelector("a[href=\\"/projects/'+path+'\\"]").getAttribute("aria-label")'),'Read the case study: '+name);
      }
      assert.equal(await evalIn('document.querySelectorAll("h1").length'),1);
      assert.equal(await evalIn('document.documentElement.scrollWidth <= innerWidth'),true,'horizontal overflow '+width);
      assert.equal(await evalIn('document.querySelector(".device img").naturalWidth > 0'),true,'hero screenshot');
      assert.equal(await evalIn('performance.getEntriesByType("resource").some(x=>/flutter_bootstrap|flutter.js|main.dart|canvaskit/.test(new URL(x.name).pathname))'),false);
      if(process.env.STUDIO_CAPTURE && width!==320) {
        const capture=await send('Page.captureScreenshot',{format:'png',captureBeyondViewport:false});
        fs.writeFileSync(path.join(process.env.STUDIO_CAPTURE,'studio-'+width+'.png'),Buffer.from(capture.data,'base64'));
      }
      await send('Input.dispatchKeyEvent',{type:'keyDown',key:'Tab',code:'Tab',windowsVirtualKeyCode:9});
      await send('Input.dispatchKeyEvent',{type:'keyUp',key:'Tab',code:'Tab',windowsVirtualKeyCode:9});
      assert.equal(await evalIn('document.activeElement.className'),'skip');
      await evalIn('document.querySelector(".actions .button").click()');
      assert.equal(await evalIn('location.hash'),'#contact');
      assert.match(await evalIn('document.querySelector("#contact .button").href'),/^mailto:/);
      await evalIn('scrollTo(0,260)');
      await sleep(130);
      assert.equal(await evalIn('document.querySelector(".hero-art").style.getPropertyValue("--lift") !== ""'),width>=741);
      if(width>=741){
        await send('Emulation.setEmulatedMedia',{features:[{name:'prefers-reduced-motion',value:'reduce'}]});
        await sleep(120);
        assert.equal(await evalIn('document.querySelector(".hero-art").style.getPropertyValue("--lift")'),'');
        await send('Emulation.setEmulatedMedia',{features:[]});
      }
      console.log('PASS '+width+'×'+height+': layout, artwork, keyboard, contact, motion, no Flutter engine network request');
    }
    for(const slug of ['cutcount','copyflutter']){
      await open('/projects/'+slug);
      assert.equal(await evalIn('document.querySelector("main img").naturalWidth>0'),true);
      assert.match(await evalIn('document.querySelector("main .button").href'),slug === 'cutcount' ? /copyflutter$/ : /^https:/);
      assert.match(await evalIn('document.querySelector("link[rel=canonical]").href'),new RegExp('/projects/'+slug+'$'));
      console.log('PASS '+slug+' case study: asset, source link, canonical');
    }
    const raw=await (await fetch(base+'/')).text();
    assert.match(raw,/<h1[^>]*>From your idea/);
    assert.match(raw,/href="\/projects\/cutcount"/);
    assert.match(raw,/google-site-verification/);
    assert.equal((await fetch(base+'/nothing-here')).status,404);
    assert.equal((await fetch(base+'/Fazal-Resume.pdf')).status,200);
    assert.match(await (await fetch(base+'/sitemap.xml')).text(),/projects\/copyflutter/);
    assert.deepEqual(failures,[]);
    console.log('PASS crawlable HTML, Search Console tag, sitemap, 404 and résumé. No browser JS errors.');
    socket.close();
  } finally {
    proc.kill();
    server.close();
  }
}
main().catch(e=>{console.error(e);process.exitCode=1;});
