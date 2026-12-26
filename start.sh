#!/usr/bin/env bash
set -euo pipefail

run() { /usr/bin/time -p "$@"; }
SCRIPT_DIR="${BASH_SOURCE[0]%/*}"
[[ "$SCRIPT_DIR" != "${BASH_SOURCE[0]}" ]] || SCRIPT_DIR=.
cd -- "$SCRIPT_DIR"
PROJECT_DIR="$(run pwd -P)"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] && (( PORT > 0 && PORT < 65536 )) || { echo 'PORT must be an integer from 1 to 65535.' >&2; exit 1; }

# Build supported npm projects in-place; static output remains inside PROJECT_DIR.
if [[ -f package.json ]]; then
  run npm install --no-audit --no-fund
  if run node -e "const p=require('./package.json'); process.exit(p.scripts?.build ? 0 : 1)"; then
    run npm run build
  fi
  STATIC_DIR="${STATIC_DIR:-$PROJECT_DIR/dist}"
  if [[ ! -f "$STATIC_DIR/index.html" && -f "$PROJECT_DIR/index.html" ]]; then
    STATIC_DIR="$PROJECT_DIR"
  fi
else
  if [[ ! -f "$PROJECT_DIR/index.html" ]]; then
    STATIC_DIR="$PROJECT_DIR/dist"
    run mkdir -p "$STATIC_DIR"
    run cat > "$STATIC_DIR/index.html" <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><meta name="theme-color" content="#090b16"><title>BLOCK PARTY — Tetris</title>
<style>
@import url('https://fonts.googleapis.com/css2?family=DM+Mono:wght@400;500&family=Space+Grotesk:wght@400;500;600;700&display=swap');
:root{color-scheme:dark;--bg:#090b16;--panel:#121526;--line:#282d43;--muted:#858ba7;--white:#f7f5ff;--violet:#a88bff;--cyan:#62e8ef;--pink:#ff70bb}*{box-sizing:border-box}body{margin:0;min-height:100vh;background:radial-gradient(ellipse at 50% 30%,#22203d 0,#111426 38%,var(--bg) 75%);color:var(--white);font-family:'Space Grotesk',sans-serif;display:flex;justify-content:center;align-items:center;padding:24px;overflow-x:hidden}.grain{position:fixed;inset:0;pointer-events:none;opacity:.13;background-image:url("data:image/svg+xml,%3Csvg viewBox='0 0 180 180' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='.85' numOctaves='3' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)' opacity='.24'/%3E%3C/svg%3E")}.wrap{position:relative;width:min(960px,100%);display:grid;grid-template-columns:220px minmax(270px,330px) 220px;gap:22px;align-items:center}.brand{grid-column:1/-1;display:flex;align-items:center;justify-content:space-between;margin-bottom:4px}.logo{font-size:13px;font-weight:700;letter-spacing:.23em}.logo b{color:var(--cyan)}.status{font:10px 'DM Mono',monospace;color:var(--cyan);letter-spacing:.15em}.status:before{content:'';display:inline-block;width:6px;height:6px;border-radius:50%;background:currentColor;margin:0 9px 1px 0;box-shadow:0 0 12px currentColor}.panel{display:grid;gap:14px}.card{background:linear-gradient(145deg,#191c30eF,#111423f2);border:1px solid var(--line);border-radius:16px;padding:17px;box-shadow:0 14px 40px #0003}.eyebrow{font:10px 'DM Mono',monospace;letter-spacing:.17em;color:var(--muted);text-transform:uppercase}.score{font-size:35px;font-weight:600;letter-spacing:-.04em;margin-top:8px;font-variant-numeric:tabular-nums}.statrow{display:flex;justify-content:space-between;align-items:center;margin-top:14px}.statrow strong{font:16px 'DM Mono',monospace}.mini{display:flex;align-items:center;justify-content:center;height:98px;margin-top:6px}.mini canvas{width:128px;height:90px}.board-shell{position:relative;padding:11px;border:1px solid #474264;border-radius:16px;background:linear-gradient(135deg,#25243b,#141728 50%,#1d1b32);box-shadow:0 22px 65px #0008,0 0 50px #9072ff12,inset 0 1px #ffffff18}.board-shell:before{content:'';position:absolute;inset:-1px;border-radius:16px;pointer-events:none;box-shadow:inset 0 0 0 1px #ffffff0a}.board{display:block;width:100%;height:auto;border-radius:8px;background:#0b0d19}.board-overlay{position:absolute;inset:11px;border-radius:8px;display:none;align-items:center;justify-content:center;text-align:center;background:#090b16c9;backdrop-filter:blur(5px)}.board-overlay.show{display:flex}.overlay-title{font-size:25px;font-weight:700;letter-spacing:.02em}.overlay-copy{font:11px 'DM Mono',monospace;color:#b1b5cd;margin-top:9px;line-height:1.8}.controls{display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-top:12px}.btn{border:1px solid #383d59;color:var(--white);background:#191c30;border-radius:10px;padding:11px 9px;font:600 11px 'Space Grotesk',sans-serif;cursor:pointer;transition:.16s}.btn:hover{border-color:var(--violet);background:#24213b;transform:translateY(-1px)}.btn.primary{background:linear-gradient(110deg,#8b67e9,#7157cc);border-color:#a790ff}.btn.wide{grid-column:1/-1}.keys{display:grid;gap:11px;margin-top:5px}.keyrow{display:flex;gap:8px;align-items:center}.key{min-width:31px;height:27px;border:1px solid #3a3f59;border-bottom-width:2px;border-radius:6px;display:grid;place-items:center;background:#1a1e31;font:10px 'DM Mono',monospace;color:#d9d7ea;padding:0 6px}.keylabel{font-size:11px;color:#a7abc1;margin-left:4px}.tip{font-size:11px;line-height:1.65;color:#9298b2}.mobile-controls{display:none}.footer{grid-column:1/-1;text-align:center;font:9px 'DM Mono',monospace;color:#686e88;letter-spacing:.13em;margin-top:1px}.glow{color:var(--violet)}@media(max-width:760px){body{padding:14px 14px calc(14px + env(safe-area-inset-bottom));align-items:flex-start}.wrap{width:min(440px,100%);grid-template-columns:minmax(0,1fr) 116px;gap:12px}.brand{margin-bottom:0}.panel.left{display:none}.panel.right{grid-column:2;grid-row:2;align-self:start;gap:9px}.card{padding:12px;border-radius:12px}.score{font-size:27px;margin-top:3px}.statrow{margin-top:9px}.mini{height:79px}.mini canvas{width:100px;height:72px}.board-area{grid-column:1;grid-row:2}.board-shell{padding:7px;border-radius:12px}.board-overlay{inset:7px}.controls{margin-top:8px;gap:6px}.btn{padding:10px 5px;font-size:10px}.panel.right .card:last-child{display:none}.mobile-controls{display:grid;grid-column:1/-1;grid-template-columns:repeat(5,1fr);gap:8px;margin-top:0;touch-action:none}.mobile-controls button{min-height:46px;background:#191c30;border:1px solid #383d59;border-radius:12px;color:#f7f5ff;font:600 11px 'Space Grotesk',sans-serif;touch-action:none}.mobile-controls button:active{background:#39305d;border-color:var(--violet)}.footer{margin-top:0}.status{font-size:9px}}
</style></head>
<body><div class="grain"></div><main class="wrap"><header class="brand"><div class="logo"><b>✳</b> BLOCK PARTY <span style="color:#777d98;font-weight:500">/ 001</span></div><div class="status">ARCADE READY</div></header>
<aside class="panel left"><section class="card"><div class="eyebrow">Score</div><div class="score" id="score">000000</div><div class="statrow"><span class="eyebrow">Best</span><strong id="best">000000</strong></div></section><section class="card"><div class="eyebrow">How to play</div><div class="keys"><div class="keyrow"><span class="key">←</span><span class="key">→</span><span class="keylabel">Move</span></div><div class="keyrow"><span class="key">↑</span><span class="keylabel">Rotate</span></div><div class="keyrow"><span class="key">↓</span><span class="keylabel">Soft drop</span></div><div class="keyrow"><span class="key">SPACE</span><span class="keylabel">Hard drop</span></div><div class="keyrow"><span class="key">P</span><span class="keylabel">Pause</span></div></div></section></aside>
<section class="board-area"><div class="board-shell"><canvas class="board" id="board" width="300" height="600" aria-label="Tetris game board"></canvas><div class="board-overlay show" id="overlay"><div><div class="overlay-title" id="overlayTitle">READY?</div><div class="overlay-copy" id="overlayCopy">STACK SMART. CLEAR LINES.<br>YOUR NEXT RUN STARTS NOW.</div></div></div></div><div class="controls"><button class="btn primary wide" id="startBtn">START GAME</button><button class="btn" id="pauseBtn">PAUSE</button><button class="btn" id="restartBtn">RESTART</button></div></section>
<aside class="panel right"><section class="card"><div class="eyebrow">Up next</div><div class="mini"><canvas id="next" width="128" height="90"></canvas></div></section><section class="card"><div class="eyebrow">Session</div><div class="statrow"><span class="eyebrow">Lines</span><strong id="lines">00</strong></div><div class="statrow"><span class="eyebrow">Level</span><strong id="level">01</strong></div></section><section class="card"><div class="eyebrow">Arcade note</div><p class="tip">Every line brings the beat up. Clear four at once for a <span class="glow">TETRIS</span>.</p></section></aside>
<div class="mobile-controls" aria-label="Touch controls"><button data-act="left">◀ MOVE</button><button data-act="rotate">↻ TURN</button><button data-act="down">▼ DROP</button><button data-act="hard">⬇ SLAM</button><button data-act="right">MOVE ▶</button></div><footer class="footer">A LITTLE CLASSIC. A LOT OF <span class="glow">GLOW.</span></footer></main>
<script>
(()=>{'use strict';const cvs=document.getElementById('board'),ctx=cvs.getContext('2d'),nextCtx=document.getElementById('next').getContext('2d'),W=10,H=20,S=30;
const shapes={I:[[1,1,1,1]],O:[[1,1],[1,1]],T:[[0,1,0],[1,1,1]],S:[[0,1,1],[1,1,0]],Z:[[1,1,0],[0,1,1]],J:[[1,0,0],[1,1,1]],L:[[0,0,1],[1,1,1]]};
const colors={I:'#63e8ef',O:'#ffd45e',T:'#b18aff',S:'#83ee9a',Z:'#ff718e',J:'#69a5ff',L:'#ffad66'};
let grid,active,next,bag=[],score=0,lines=0,level=1,running=false,paused=false,over=false,last=0,acc=0,dropEvery=850,raf=0,best=Number(localStorage.getItem('blockPartyBest')||0);
const overlay=document.getElementById('overlay'),title=document.getElementById('overlayTitle'),copy=document.getElementById('overlayCopy');
function refill(){bag=Object.keys(shapes).sort(()=>Math.random()-.5)}function pick(){if(!bag.length)refill();return bag.pop()}function piece(type){return{type,m:shapes[type].map(r=>r.slice()),x:Math.floor((W-shapes[type][0].length)/2),y:0}}
function reset(){grid=Array.from({length:H},()=>Array(W).fill(''));score=0;lines=0;level=1;dropEvery=850;over=false;paused=false;refill();active=piece(pick());next=piece(pick());running=false;update();draw();show('READY?','STACK SMART. CLEAR LINES.<br>YOUR NEXT RUN STARTS NOW.');document.getElementById('startBtn').textContent='START GAME'}
function show(t,c){title.textContent=t;copy.innerHTML=c;overlay.classList.add('show')}function hide(){overlay.classList.remove('show')}
function collides(p,dx=0,dy=0,m=p.m){for(let y=0;y<m.length;y++)for(let x=0;x<m[y].length;x++)if(m[y][x]){let nx=p.x+x+dx,ny=p.y+y+dy;if(nx<0||nx>=W||ny>=H||(ny>=0&&grid[ny][nx]))return true}return false}
function rotate(){let m=active.m[0].map((_,i)=>active.m.map(r=>r[i]).reverse());for(const k of [0,-1,1,-2,2])if(!collides(active,k,0,m)){active.x+=k;active.m=m;draw();return}}
function move(d){if(!running||paused||over)return;if(!collides(active,d,0)){active.x+=d;draw()}}
function lock(){for(let y=0;y<active.m.length;y++)for(let x=0;x<active.m[y].length;x++)if(active.m[y][x]){let gy=active.y+y;if(gy<0){finish();return}grid[gy][active.x+x]=active.type}let n=0;for(let y=H-1;y>=0;y--)if(grid[y].every(Boolean)){grid.splice(y,1);grid.unshift(Array(W).fill(''));n++;y++}if(n){lines+=n;score+=[0,100,300,500,800][n]*level;level=Math.floor(lines/10)+1;dropEvery=Math.max(100,850-(level-1)*65);if(n===4){title.textContent='TETRIS!';copy.innerHTML='FOUR LINES. PERFECT FORM.';overlay.classList.add('show');setTimeout(()=>{if(running&&!paused)hide()},650)}}active=next;next=piece(pick());if(collides(active)){finish();return}update();draw()}
function finish(){running=false;over=true;cancelAnimationFrame(raf);if(score>best){best=score;localStorage.setItem('blockPartyBest',best)}update();show('GAME OVER',`FINAL SCORE ${String(score).padStart(6,'0')}<br>PRESS RESTART FOR ANOTHER ROUND`);document.getElementById('startBtn').textContent='PLAY AGAIN'}
function soft(){if(!running||paused||over)return;if(!collides(active,0,1)){active.y++;score++}else lock();update();draw()}
function hard(){if(!running||paused||over)return;let d=0;while(!collides(active,0,1)){active.y++;d++}score+=d*2;lock()}
function tick(t=0){if(!running||paused||over)return;let dt=t-last;last=t;acc+=dt;if(acc>dropEvery){if(collides(active,0,1))lock();else active.y++;acc=0}draw();raf=requestAnimationFrame(tick)}
function update(){document.getElementById('score').textContent=String(score).padStart(6,'0');document.getElementById('best').textContent=String(best).padStart(6,'0');document.getElementById('lines').textContent=String(lines).padStart(2,'0');document.getElementById('level').textContent=String(level).padStart(2,'0');drawNext()}
function block(c,type,bx,by,size,ghost=false){c.fillStyle=ghost?'#ffffff0d':colors[type];if(!ghost){c.fillRect(bx*size+1,by*size+1,size-2,size-2);c.fillStyle='#ffffff38';c.fillRect(bx*size+3,by*size+3,size-6,3);c.fillStyle='#00000022';c.fillRect(bx*size+3,by*size+size-5,size-6,2)}else c.fillRect(bx*size+2,by*size+2,size-4,size-4)}
function draw(){if(!grid)return;ctx.clearRect(0,0,cvs.width,cvs.height);ctx.fillStyle='#0b0d19';ctx.fillRect(0,0,cvs.width,cvs.height);ctx.strokeStyle='#ffffff09';ctx.lineWidth=1;for(let x=0;x<=W;x++){ctx.beginPath();ctx.moveTo(x*S,0);ctx.lineTo(x*S,H*S);ctx.stroke()}for(let y=0;y<=H;y++){ctx.beginPath();ctx.moveTo(0,y*S);ctx.lineTo(W*S,y*S);ctx.stroke()}for(let y=0;y<H;y++)for(let x=0;x<W;x++)if(grid[y][x])block(ctx,grid[y][x],x,y,S);if(active){let gy=active.y;while(!collides(active,0,gy-active.y+1))gy++;for(let y=0;y<active.m.length;y++)for(let x=0;x<active.m[y].length;x++)if(active.m[y][x]){let yy=gy+y;if(yy>=0)block(ctx,active.type,active.x+x,yy,S,true)}for(let y=0;y<active.m.length;y++)for(let x=0;x<active.m[y].length;x++)if(active.m[y][x]&&active.y+y>=0)block(ctx,active.type,active.x+x,active.y+y,S)}}
function drawNext(){nextCtx.clearRect(0,0,128,90);if(!next)return;let m=next.m,size=20,ox=(128-m[0].length*size)/2,oy=(90-m.length*size)/2;for(let y=0;y<m.length;y++)for(let x=0;x<m[y].length;x++)if(m[y][x]){let px=ox+x*size,py=oy+y*size;nextCtx.fillStyle=colors[next.type];nextCtx.fillRect(px+1,py+1,size-2,size-2);nextCtx.fillStyle='#ffffff45';nextCtx.fillRect(px+3,py+3,size-6,2)}}
function start(){if(over)reset();running=true;paused=false;hide();document.getElementById('startBtn').textContent='IN THE ZONE';last=performance.now();cancelAnimationFrame(raf);raf=requestAnimationFrame(tick)}function togglePause(){if(!running&&!paused){start();return}paused=!paused;if(paused){cancelAnimationFrame(raf);show('PAUSED','TAKE A BREATH.<br>YOUR STACK WILL WAIT.');document.getElementById('startBtn').textContent='RESUME'}else{hide();document.getElementById('startBtn').textContent='IN THE ZONE';last=performance.now();raf=requestAnimationFrame(tick)}}
document.addEventListener('keydown',e=>{if(['ArrowLeft','ArrowRight','ArrowDown','ArrowUp',' '].includes(e.key))e.preventDefault();if(e.key==='Enter'&&(!running||paused)){paused?togglePause():start();return}if(e.key.toLowerCase()==='p'||e.key==='Escape'){togglePause();return}if(e.key==='r'||e.key==='R'){reset();start();return}if(!running||paused)return;if(e.key==='ArrowLeft')move(-1);else if(e.key==='ArrowRight')move(1);else if(e.key==='ArrowDown')soft();else if(e.key==='ArrowUp'||e.key==='x'||e.key==='X')rotate();else if(e.key===' ')hard()});
document.getElementById('startBtn').onclick=()=>paused?togglePause():start();document.getElementById('pauseBtn').onclick=togglePause;document.getElementById('restartBtn').onclick=()=>reset();document.querySelectorAll('[data-act]').forEach(b=>{let action=b.dataset.act,fire=()=>{if(action==='left')move(-1);if(action==='right')move(1);if(action==='rotate')rotate();if(action==='down')soft();if(action==='hard')hard()};b.addEventListener('pointerdown',e=>{e.preventDefault();fire();if(action==='left'||action==='right'||action==='down'){b.repeatTimer=setInterval(fire,115)}});['pointerup','pointercancel','pointerleave'].forEach(ev=>b.addEventListener(ev,()=>clearInterval(b.repeatTimer)))});reset();
})();
</script></body></html>
HTML
  else
    STATIC_DIR="${STATIC_DIR:-$PROJECT_DIR}"
  fi
fi
STATIC_DIR="$(cd -- "$STATIC_DIR" 2>/dev/null && run pwd -P)" || { echo 'Static build directory does not exist.' >&2; exit 1; }
case "$STATIC_DIR/" in "$PROJECT_DIR/"*) ;; *) echo 'Static output must be inside PROJECT_DIR.' >&2; exit 1 ;; esac
[[ -f "$STATIC_DIR/index.html" ]] || { echo "No index.html found in static output: $STATIC_DIR" >&2; exit 1; }

DEPLOYMENT_FILE="/home/runner/work/_temp/omgithub-web/deployment-output.json"
run mkdir -p /home/runner/work/_temp/omgithub-web
run node -e 'const fs=require("node:fs"); fs.writeFileSync(process.argv[1], JSON.stringify({project:process.argv[2],directory:process.argv[3]}))' "$DEPLOYMENT_FILE" "$PROJECT_DIR" "$STATIC_DIR"
export PORT STATIC_DIR

# Serve the built static directory in the foreground so the controller owns its lifecycle.
run node - <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const http = require('node:http');
const root = path.resolve(process.env.STATIC_DIR);
const mime = {'.html':'text/html; charset=utf-8','.css':'text/css; charset=utf-8','.js':'text/javascript; charset=utf-8','.json':'application/json; charset=utf-8','.svg':'image/svg+xml','.png':'image/png','.jpg':'image/jpeg','.jpeg':'image/jpeg','.webp':'image/webp','.ico':'image/x-icon','.woff2':'font/woff2'};
http.createServer((req,res) => {
  let pathname;
  try { pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname); }
  catch { res.writeHead(400); res.end('Bad request'); return; }
  const requested = path.resolve(root, '.' + pathname);
  if (requested !== root && !requested.startsWith(root + path.sep)) { res.writeHead(403); res.end('Forbidden'); return; }
  let file = requested;
  try { if (fs.statSync(file).isDirectory()) file = path.join(file, 'index.html'); }
  catch { file = path.join(root, 'index.html'); }
  fs.readFile(file, (error, data) => {
    if (error) { res.writeHead(404); res.end('Not found'); return; }
    res.writeHead(200, {'Content-Type': mime[path.extname(file).toLowerCase()] || 'application/octet-stream','Cache-Control':'no-cache'});
    res.end(data);
  });
}).listen(Number(process.env.PORT), '0.0.0.0', () => console.log(`Serving ${root} on 0.0.0.0:${process.env.PORT}`));
NODE
