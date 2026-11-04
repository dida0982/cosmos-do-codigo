// Peças pequenas usadas pelo Cosmos e pelos mundos: textos em 3D, caixas e brilhos.
import * as THREE from 'three';

export const suave = (x) => { const t = Math.min(Math.max(x, 0), 1); return t * t * (3 - 2 * t); };

function quebrarLinha(ctx, texto, largura) {
  const linhas = [];
  const recuo = texto.match(/^\s*/)[0];
  let atual = '';
  for (const palavra of texto.trimStart().split(' ')) {
    const teste = atual ? `${atual} ${palavra}` : recuo + palavra;
    if (ctx.measureText(teste).width > largura && atual) { linhas.push(atual); atual = palavra; } else atual = teste;
  }
  if (atual) linhas.push(atual);
  return linhas;
}

/** Desenha linhas de texto em um canvas. Cada linha pode ser texto ou { t, cor, tam, fonte }. */
export function desenharPlaca(canvas, linhas, { fundo = 'rgba(6,9,24,.92)', borda = 'rgba(255,255,255,.35)', cor = '#e8ecf5', tam = 44, fonte = '"Segoe UI", sans-serif', centro = false } = {}) {
  const ctx = canvas.getContext('2d');
  const { width: L, height: A } = canvas;
  ctx.clearRect(0, 0, L, A);
  if (fundo) {
    ctx.fillStyle = fundo;
    ctx.beginPath(); ctx.roundRect(4, 4, L - 8, A - 8, 26); ctx.fill();
    ctx.strokeStyle = borda; ctx.lineWidth = 4; ctx.stroke();
  }
  const margem = 34;
  const blocos = [];
  for (const item of linhas) {
    const l = typeof item === 'string' ? { t: item } : item;
    const tamanho = l.tam ?? tam;
    ctx.font = `${l.peso ?? 500} ${tamanho}px ${l.fonte ?? fonte}`;
    for (const linha of quebrarLinha(ctx, l.t, L - margem * 2)) blocos.push({ ...l, t: linha, tamanho });
  }
  const alturaTotal = blocos.reduce((soma, b) => soma + b.tamanho * 1.28, 0);
  let y = Math.max((A - alturaTotal) / 2, margem);
  ctx.textBaseline = 'top';
  for (const b of blocos) {
    ctx.font = `${b.peso ?? 500} ${b.tamanho}px ${b.fonte ?? fonte}`;
    ctx.fillStyle = b.cor ?? cor;
    ctx.textAlign = centro ? 'center' : 'left';
    ctx.fillText(b.t, centro ? L / 2 : margem, y);
    y += b.tamanho * 1.28;
  }
}

/** Placa que sempre olha para a câmera. `largura` é o tamanho no mundo 3D. */
export function placa(linhas, largura, opcoes = {}) {
  const { resX = 1024, resY = 512 } = opcoes;
  const canvas = document.createElement('canvas');
  canvas.width = resX; canvas.height = resY;
  desenharPlaca(canvas, linhas, opcoes);
  const textura = new THREE.CanvasTexture(canvas);
  textura.colorSpace = THREE.SRGBColorSpace;
  textura.anisotropy = 4;
  const sprite = new THREE.Sprite(new THREE.SpriteMaterial({ map: textura, transparent: true, toneMapped: false, depthWrite: false, fog: false }));
  sprite.scale.set(largura, largura * resY / resX, 1);
  sprite.userData.redesenhar = (novas, novasOpcoes = {}) => {
    desenharPlaca(canvas, novas, { ...opcoes, ...novasOpcoes });
    textura.needsUpdate = true;
  };
  return sprite;
}

/** Título curto, sem fundo. */
function spriteDeTitulo(texto, cor) {
  const canvas = document.createElement('canvas');
  const ctx = canvas.getContext('2d');
  const fonte = '700 96px "Segoe UI", sans-serif';
  ctx.font = fonte;
  canvas.width = Math.ceil(ctx.measureText(texto).width) + 32;
  canvas.height = 136;
  ctx.font = fonte;
  ctx.fillStyle = cor;
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.fillText(texto, canvas.width / 2, 70);
  const textura = new THREE.CanvasTexture(canvas);
  textura.colorSpace = THREE.SRGBColorSpace;
  const sprite = new THREE.Sprite(new THREE.SpriteMaterial({ map: textura, transparent: true, toneMapped: false, depthWrite: false, fog: false }));
  sprite.userData.proporcao = canvas.width / canvas.height;
  return sprite;
}

export function rotulo(texto, largura, cor = '#ffffff') {
  const s = spriteDeTitulo(texto, cor);
  s.scale.set(largura, largura / s.userData.proporcao, 1);
  return s;
}

/** Título com o mesmo tamanho na tela, perto ou longe. `altura` é a fração da altura da tela. */
export function rotuloDeTela(texto, altura, cor = '#ffffff') {
  const s = spriteDeTitulo(texto, cor);
  s.material.sizeAttenuation = false;
  s.scale.set(altura * s.userData.proporcao, altura, 1);
  return s;
}

export function caixa(l, a, p, cor, emissivo = 0x000000, forca = 1) {
  return new THREE.Mesh(new THREE.BoxGeometry(l, a, p),
    new THREE.MeshStandardMaterial({ color: cor, roughness: .45, metalness: .35, emissive: emissivo, emissiveIntensity: forca }));
}

export function esfera(raio, cor, forca = 1) {
  return new THREE.Mesh(new THREE.SphereGeometry(raio, 24, 16), new THREE.MeshBasicMaterial({ color: new THREE.Color(cor).multiplyScalar(forca) }));
}

let texturaBrilho;
export function brilho(tamanho, cor, opacidade = 1) {
  if (!texturaBrilho) {
    const c = document.createElement('canvas');
    c.width = c.height = 128;
    const ctx = c.getContext('2d');
    const g = ctx.createRadialGradient(64, 64, 0, 64, 64, 64);
    g.addColorStop(0, 'rgba(255,255,255,1)');
    g.addColorStop(.25, 'rgba(255,255,255,.45)');
    g.addColorStop(1, 'rgba(255,255,255,0)');
    ctx.fillStyle = g;
    ctx.fillRect(0, 0, 128, 128);
    texturaBrilho = new THREE.CanvasTexture(c);
  }
  const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: texturaBrilho, color: cor, transparent: true, opacity: opacidade, blending: THREE.AdditiveBlending, depthWrite: false, fog: false }));
  s.scale.setScalar(tamanho);
  return s;
}

/** Céu de dentro de um mundo: degradê da cor do planeta no horizonte até quase preto no alto. */
export function ceuInterior(cor, raio = 1400) {
  const c = document.createElement('canvas');
  c.width = 4; c.height = 512;
  const ctx = c.getContext('2d');
  const base = new THREE.Color(cor);
  const css = (k) => `#${base.clone().multiplyScalar(k).getHexString()}`;
  const g = ctx.createLinearGradient(0, 0, 0, 512);
  g.addColorStop(0, '#04040d');
  g.addColorStop(.4, css(.035));
  g.addColorStop(.5, css(.13));
  g.addColorStop(.6, css(.03));
  g.addColorStop(1, '#04040d');
  ctx.fillStyle = g;
  ctx.fillRect(0, 0, 4, 512);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return new THREE.Mesh(new THREE.SphereGeometry(raio, 48, 24),
    new THREE.MeshBasicMaterial({ map: t, side: THREE.BackSide, fog: false, depthWrite: false }));
}

export function estrelas(quantidade, raio, tamanho = 2.2) {
  const pos = new Float32Array(quantidade * 3);
  const cores = new Float32Array(quantidade * 3);
  const v = new THREE.Vector3();
  for (let i = 0; i < quantidade; i++) {
    v.randomDirection().multiplyScalar(raio * (.6 + Math.random() * .4));
    pos.set([v.x, v.y, v.z], i * 3);
    const b = .45 + Math.random() * .55;
    cores.set([b, b, b * (.9 + Math.random() * .2)], i * 3);
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  g.setAttribute('color', new THREE.BufferAttribute(cores, 3));
  return new THREE.Points(g, new THREE.PointsMaterial({ size: tamanho, sizeAttenuation: false, vertexColors: true, depthWrite: false, fog: false }));
}
