// O espaço: você pilota uma nave entre os 14 planetas. Planetas concluídos acendem e ligam as pontes.
import * as THREE from 'three';
import { brilho, estrelas, rotuloDeTela } from './util.js';

const ESCALA_ORBITA = 12;
const ESCALA_RAIO = 6;
const VELOCIDADE = 70;
const TURBO = 3;

function posicaoPlaneta(indice, total) {
  const angulo = indice / total * Math.PI * 2 * 1.15;
  const raio = (15 + indice * 1.55) * ESCALA_ORBITA;
  return new THREE.Vector3(Math.cos(angulo) * raio, Math.sin(indice * 1.4) * 3.2 * ESCALA_ORBITA, Math.sin(angulo) * raio);
}

function texturaPlaneta(corHex, semente) {
  const c = document.createElement('canvas');
  c.width = 1024; c.height = 512;
  const ctx = c.getContext('2d');
  const base = new THREE.Color(corHex);
  ctx.fillStyle = `#${base.getHexString()}`;
  ctx.fillRect(0, 0, 1024, 512);
  let x = semente * 9301 + 49297;
  const aleatorio = () => { x = (x * 9301 + 49297) % 233280; return x / 233280; };
  for (let i = 0; i < 260; i++) {
    const r = 12 + aleatorio() * 95;
    const px = aleatorio() * 1024; const py = aleatorio() * 512;
    const claro = aleatorio() > .5;
    const cor = base.clone().multiplyScalar(claro ? 1.4 : .45);
    const g = ctx.createRadialGradient(px, py, 0, px, py, r);
    g.addColorStop(0, `#${cor.getHexString()}66`);
    g.addColorStop(1, `#${cor.getHexString()}00`);
    ctx.fillStyle = g;
    // Repete nas bordas para o desenho fechar a volta do planeta sem emenda.
    for (const d of [-1024, 0, 1024]) { ctx.setTransform(1, 0, 0, 1, d, 0); ctx.fillRect(px - r, py - r, r * 2, r * 2); }
    ctx.setTransform(1, 0, 0, 1, 0, 0);
  }
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  t.wrapS = THREE.RepeatWrapping;
  return t;
}

function criarNave() {
  const nave = new THREE.Group();
  const casco = new THREE.MeshStandardMaterial({ color: 0xdfe6f5, roughness: .3, metalness: .6 });
  const corpo = new THREE.Mesh(new THREE.ConeGeometry(1.1, 5.4, 16), casco);
  corpo.rotation.x = Math.PI / 2;
  nave.add(corpo);
  const asa = new THREE.Mesh(new THREE.BoxGeometry(6.2, .14, 1.7), new THREE.MeshStandardMaterial({ color: 0x8fa3c9, roughness: .4, metalness: .5 }));
  asa.position.z = -1.3;
  nave.add(asa);
  const cabine = new THREE.Mesh(new THREE.SphereGeometry(.55, 16, 12), new THREE.MeshStandardMaterial({ color: 0x1b2a4a, roughness: .1, metalness: .9 }));
  cabine.position.set(0, .5, .2);
  cabine.scale.set(1, .7, 1.6);
  nave.add(cabine);
  const motor = brilho(3.2, 0x66ccff);
  motor.position.z = -3;
  nave.add(motor);
  nave.userData.motor = motor;
  return nave;
}

export class Cosmos {
  constructor(planetas, construidos, camera) {
    this.camera = camera;
    this.cena = new THREE.Scene();
    this.cena.background = new THREE.Color(0x02030a);
    this.cena.add(estrelas(5000, 3200));
    this.cena.add(new THREE.AmbientLight(0x8890b0, .55));
    const sol = new THREE.DirectionalLight(0xffffff, 2.4);
    sol.position.set(.6, .5, -.4);
    this.cena.add(sol);

    this.planetas = planetas.map((p, i) => {
      const pos = posicaoPlaneta(i, planetas.length);
      const raio = p.raio * ESCALA_RAIO;
      const pronto = construidos[p.id] !== undefined;
      const malha = new THREE.Mesh(new THREE.SphereGeometry(raio, 64, 40),
        new THREE.MeshStandardMaterial({ map: texturaPlaneta(p.cor, p.id), roughness: .8, metalness: 0 }));
      malha.position.copy(pos);
      const halo = brilho(raio * 3.4, p.cor, pronto ? .55 : .12);
      halo.position.copy(pos);
      const nome = rotuloDeTela(p.nome, .036, '#cfd5e6');
      nome.position.copy(pos).add(new THREE.Vector3(0, raio + 5, 0));
      this.cena.add(malha, halo, nome);
      return { ...p, pos, raioMundo: raio, malha, halo, nomeSprite: nome, pronto, jornada: construidos[p.id] };
    });

    this.linhas = [];
    const porId = Object.fromEntries(this.planetas.map((p) => [p.id, p]));
    const vistos = new Set();
    for (const p of this.planetas) {
      for (const outro of p.conecta) {
        const chave = [p.id, outro].sort((a, b) => a - b).join('-');
        if (vistos.has(chave)) continue;
        vistos.add(chave);
        const g = new THREE.BufferGeometry().setFromPoints([p.pos, porId[outro].pos]);
        const linha = new THREE.Line(g, new THREE.LineBasicMaterial({ color: p.cor, transparent: true, opacity: .05 }));
        this.cena.add(linha);
        this.linhas.push({ a: p.id, b: outro, linha });
      }
    }

    this.nave = criarNave();
    this.cena.add(this.nave);
    this.rumo = 0; this.incl = 0; this.vel = 0;
    this.camPos = new THREE.Vector3(); this.camOlhar = new THREE.Vector3();
    this.iAlvo = this.planetas.findIndex((p) => p.pronto);
    this.perto = null;
  }

  /** Planetas acesos: quem já foi concluído fica forte, e as pontes entre eles aparecem. */
  aplicarProgresso(concluidos) {
    for (const p of this.planetas) {
      const feito = concluidos.has(p.id);
      const m = p.malha.material;
      m.color.setScalar(feito || p.pronto ? 1 : .32);
      m.emissive.set(p.cor);
      m.emissiveMap = m.map;
      m.emissiveIntensity = feito ? .4 : (p.pronto ? .12 : 0);
      m.needsUpdate = true;
      p.halo.material.opacity = feito ? .85 : (p.pronto ? .55 : .12);
    }
    for (const { a, b, linha } of this.linhas) {
      const n = (concluidos.has(a) ? 1 : 0) + (concluidos.has(b) ? 1 : 0);
      linha.material.opacity = [.05, .22, .9][n];
    }
  }

  /** Coloca a nave fora do planeta, de frente para `alvoId`. */
  posicionarPerto(idPlaneta, alvoId) {
    const p = this.planetas.find((x) => x.id === idPlaneta);
    this.iAlvo = this.planetas.findIndex((x) => x.id === (alvoId ?? idPlaneta));
    const alvo = this.planetas[this.iAlvo];
    const direcao = alvoId && alvoId !== idPlaneta
      ? alvo.pos.clone().sub(p.pos).normalize()
      : p.pos.clone().setY(0).normalize().negate();
    this.nave.position.copy(p.pos).addScaledVector(direcao, alvoId && alvoId !== idPlaneta ? p.raioMundo * 2.6 : -p.raioMundo * 10);
    this.apontarPara(alvo.pos, 1);
    this.vel = 0;
    this.camPos.copy(this.nave.position).add(new THREE.Vector3(0, 7, 0)).addScaledVector(this.frente(), -24);
    this.camOlhar.copy(this.nave.position).addScaledVector(this.frente(), 30);
  }

  frente() {
    return new THREE.Vector3(Math.sin(this.rumo) * Math.cos(this.incl), Math.sin(this.incl), Math.cos(this.rumo) * Math.cos(this.incl));
  }

  apontarPara(ponto, forca) {
    const d = ponto.clone().sub(this.nave.position).normalize();
    const rumoAlvo = Math.atan2(d.x, d.z);
    let dif = rumoAlvo - this.rumo;
    dif = Math.atan2(Math.sin(dif), Math.cos(dif));
    this.rumo += dif * forca;
    this.incl += (Math.asin(THREE.MathUtils.clamp(d.y, -1, 1)) - this.incl) * forca;
  }

  trocarAlvo(passo) {
    const n = this.planetas.length;
    this.iAlvo = (this.iAlvo + passo + n) % n;
  }

  atualizar(dt, teclas) {
    const giro = 1.5 * dt;
    if (teclas.has('ArrowLeft') || teclas.has('KeyA')) this.rumo += giro;
    if (teclas.has('ArrowRight') || teclas.has('KeyD')) this.rumo -= giro;
    if (teclas.has('KeyW')) this.incl = Math.min(this.incl + giro * .7, 1.2);
    if (teclas.has('KeyS')) this.incl = Math.max(this.incl - giro * .7, -1.2);
    const alvo = this.planetas[this.iAlvo];
    if (teclas.has('KeyF')) this.apontarPara(alvo.pos, Math.min(1, dt * 3));

    const turbo = teclas.has('ShiftLeft') || teclas.has('ShiftRight') ? TURBO : 1;
    let velAlvo = 0;
    if (teclas.has('ArrowUp')) velAlvo = VELOCIDADE * turbo;
    if (teclas.has('ArrowDown')) velAlvo = -VELOCIDADE * .5;
    this.vel += (velAlvo - this.vel) * Math.min(1, dt * 2.2);

    const frente = this.frente();
    this.nave.position.addScaledVector(frente, this.vel * dt);
    this.nave.rotation.set(0, 0, 0);
    this.nave.rotation.order = 'YXZ';
    this.nave.rotation.y = this.rumo;
    this.nave.rotation.x = -this.incl;
    const virando = (teclas.has('ArrowLeft') || teclas.has('KeyA') ? 1 : 0) - (teclas.has('ArrowRight') || teclas.has('KeyD') ? 1 : 0);
    this.nave.rotation.z = -virando * .35;
    this.nave.userData.motor.scale.setScalar(2 + Math.abs(this.vel) / VELOCIDADE * 2.2);

    this.perto = null;
    let menor = Infinity;
    for (const p of this.planetas) {
      p.malha.rotation.y += dt * .05;
      const d = this.nave.position.distanceTo(p.pos);
      // Nomes distantes ficam discretos para não se amontoarem. O do destino sempre aparece.
      p.nomeSprite.material.opacity = p === alvo ? 1 : THREE.MathUtils.clamp(1.15 - d / 420, .22, 1);
      // A nave contorna o planeta em vez de atravessá-lo.
      if (d < p.raioMundo + 4) {
        const fora = this.nave.position.clone().sub(p.pos).normalize();
        this.nave.position.copy(p.pos).addScaledVector(fora, p.raioMundo + 4);
        this.vel *= .4;
      }
      if (d < p.raioMundo * 2.4 + 34 && d < menor) { menor = d; this.perto = p; }
    }

    const camAlvo = this.nave.position.clone().addScaledVector(frente, -24).add(new THREE.Vector3(0, 7, 0));
    const olharAlvo = this.nave.position.clone().addScaledVector(frente, 30);
    this.camPos.lerp(camAlvo, Math.min(1, dt * 4));
    this.camOlhar.lerp(olharAlvo, Math.min(1, dt * 5));
    this.camera.position.copy(this.camPos);
    this.camera.lookAt(this.camOlhar);
  }

  get alvo() { return this.planetas[this.iAlvo]; }
}
