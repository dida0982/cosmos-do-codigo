// A superfície de um planeta: você pousa, anda a pé e escolhe um tema em um dos portais.
// A lista de temas vem de jogo/planetas/<planeta>.json. Este arquivo serve para qualquer planeta.
import * as THREE from 'three';
import { criarNave, texturaPlaneta } from './cosmos.js';
import { brilho, estrelas, placa } from './util.js';

const RAIO = 80;
const VELOCIDADE = 17;
const CORRIDA = 2;
const ALCANCE = .17; // Distância, em radianos, para poder interagir com um portal ou com a nave.
const OURO = 0xf2c14e;

const CIMA = new THREE.Vector3(0, 1, 0);

/** Ponto a `distancia` radianos do polo, na direção do azimute. */
function direcaoDoPolo(azimuteGraus, distancia) {
  const a = THREE.MathUtils.degToRad(azimuteGraus);
  return new THREE.Vector3(Math.sin(distancia) * Math.sin(a), Math.cos(distancia), Math.sin(distancia) * Math.cos(a));
}

function tangente(de, para) {
  return para.clone().addScaledVector(de, -para.dot(de)).normalize();
}

function orientar(objeto, up, frente) {
  const lado = new THREE.Vector3().crossVectors(up, frente).normalize();
  objeto.quaternion.setFromRotationMatrix(new THREE.Matrix4().makeBasis(lado, up, frente));
}

function criarPersonagem(cor) {
  const g = new THREE.Group();
  const branco = new THREE.MeshStandardMaterial({ color: 0xe8ecf5, roughness: .4, metalness: .2 });
  const destaque = new THREE.MeshStandardMaterial({ color: cor, roughness: .4, emissive: cor, emissiveIntensity: .35 });
  const corpo = new THREE.Mesh(new THREE.CapsuleGeometry(.62, .9, 6, 16), branco);
  corpo.position.y = 1.95;
  const cabeca = new THREE.Mesh(new THREE.SphereGeometry(.62, 24, 16), branco);
  cabeca.position.y = 3.3;
  const viseira = new THREE.Mesh(new THREE.SphereGeometry(.45, 20, 14),
    new THREE.MeshStandardMaterial({ color: 0x0c1830, roughness: .08, metalness: .9, emissive: 0x2a6cff, emissiveIntensity: .35 }));
  viseira.scale.set(1, .72, .7);
  viseira.position.set(0, 3.34, .36);
  const mochila = new THREE.Mesh(new THREE.BoxGeometry(.85, 1.05, .42), destaque);
  mochila.position.set(0, 2.1, -.68);
  g.add(corpo, cabeca, viseira, mochila);

  const membro = (x, y, altura, material) => {
    const pivo = new THREE.Group();
    pivo.position.set(x, y, 0);
    const m = new THREE.Mesh(new THREE.CapsuleGeometry(.2, altura, 4, 10), material);
    m.position.y = -altura / 2 - .1;
    pivo.add(m);
    g.add(pivo);
    return pivo;
  };
  const pernas = [membro(-.3, 1.3, .72, branco), membro(.3, 1.3, .72, branco)];
  const bracos = [membro(-.8, 2.5, .62, destaque), membro(.8, 2.5, .62, destaque)];
  let fase = 0;
  g.userData.andar = (dt, rapidez) => {
    fase += dt * 9 * Math.abs(rapidez);
    const ang = Math.sin(fase) * .75 * Math.min(1, Math.abs(rapidez));
    pernas[0].rotation.x = ang; pernas[1].rotation.x = -ang;
    bracos[0].rotation.x = -ang * .8; bracos[1].rotation.x = ang * .8;
  };
  return g;
}

function criarPortal(tema, corPlaneta) {
  const pronto = Boolean(tema.jornada);
  const g = new THREE.Group();
  const anel = new THREE.Mesh(new THREE.TorusGeometry(7.2, .55, 14, 72),
    new THREE.MeshStandardMaterial({ color: pronto ? corPlaneta : 0x4c5268, emissive: pronto ? corPlaneta : 0x202434, emissiveIntensity: pronto ? 1.1 : .5, roughness: .35, metalness: .5 }));
  anel.position.y = 8;
  g.add(anel);

  const canvas = document.createElement('canvas');
  canvas.width = canvas.height = 256;
  const ctx = canvas.getContext('2d');
  const base = new THREE.Color(pronto ? corPlaneta : 0x2a2e40);
  const gradiente = ctx.createRadialGradient(128, 128, 8, 128, 128, 128);
  gradiente.addColorStop(0, pronto ? '#ffffff' : '#565b70');
  gradiente.addColorStop(.25, `#${base.clone().lerp(new THREE.Color(0xffffff), pronto ? .4 : .08).getHexString()}`);
  gradiente.addColorStop(1, `#${base.clone().multiplyScalar(.3).getHexString()}`);
  ctx.fillStyle = gradiente;
  ctx.fillRect(0, 0, 256, 256);
  ctx.strokeStyle = pronto ? 'rgba(255,255,255,.28)' : 'rgba(255,255,255,.08)';
  ctx.lineWidth = 7;
  for (let i = 0; i < 6; i++) {
    ctx.beginPath();
    for (let t = 0; t < 1; t += .02) {
      const a = t * 5 + i * Math.PI / 3;
      ctx.lineTo(128 + Math.cos(a) * t * 124, 128 + Math.sin(a) * t * 124);
    }
    ctx.stroke();
  }
  const textura = new THREE.CanvasTexture(canvas);
  textura.colorSpace = THREE.SRGBColorSpace;
  const disco = new THREE.Mesh(new THREE.CircleGeometry(6.9, 48),
    new THREE.MeshBasicMaterial({ map: textura, side: THREE.DoubleSide, transparent: true, opacity: pronto ? .92 : .4 }));
  disco.position.y = 8;
  g.add(disco);

  const baseMesh = new THREE.Mesh(new THREE.CylinderGeometry(6, 7, 1, 40), new THREE.MeshStandardMaterial({ color: 0x20253a, roughness: .7 }));
  baseMesh.position.y = .3;
  g.add(baseMesh);

  const luz = brilho(26, pronto ? corPlaneta : 0x555a70, pronto ? .4 : .1);
  luz.position.y = 8;
  g.add(luz);

  const linhas = (feito) => [
    { t: tema.titulo, tam: 58, peso: 700, cor: pronto ? '#ffffff' : '#aeb6cf' },
    { t: tema.subtitulo, tam: 40, cor: '#c9d0e6' },
    { t: feito ? '✓ Concluído' : (pronto ? 'Pronto para explorar' : 'Em breve'), tam: 38, peso: 600, cor: feito ? '#f2c14e' : (pronto ? '#9ff5c4' : '#8b93aa') },
  ];
  const sinal = placa(linhas(false), 21, { resX: 1024, resY: 400, centro: true, borda: pronto ? '#ffffff88' : '#ffffff33' });
  sinal.position.y = 19.5;
  g.add(sinal);

  g.userData.girar = (t) => { disco.rotation.z = t * (pronto ? .6 : .12); };
  g.userData.concluir = (feito) => {
    sinal.userData.redesenhar(linhas(feito));
    if (feito) {
      anel.material.color.setHex(OURO);
      anel.material.emissive.setHex(OURO);
    }
  };
  return g;
}

export class Superficie {
  constructor(planeta, def, camera, temaConcluido) {
    this.planeta = planeta;
    this.def = def;
    this.camera = camera;
    this.temaConcluido = temaConcluido;
    this.cena = new THREE.Scene();
    this.cena.background = new THREE.Color(0x03040c);
    this.tempo = 0;
    this.vel = 0;
    this.up = CIMA.clone();
    this.frente = new THREE.Vector3(0, 0, 1);
    this.camPos = new THREE.Vector3();
    this.camOlhar = new THREE.Vector3();
    this.camCima = CIMA.clone();
    this.perto = null;

    const cor = new THREE.Color(planeta.cor);
    this.cena.add(estrelas(3500, 2400));
    this.cena.add(new THREE.HemisphereLight(0xcfd8ff, 0x2a1420, 1.25));
    const sol = new THREE.DirectionalLight(0xfff2e0, 2.1);
    sol.position.set(.6, .8, .3);
    this.cena.add(sol);

    const chao = new THREE.Mesh(new THREE.SphereGeometry(RAIO, 128, 96),
      new THREE.MeshStandardMaterial({ map: texturaPlaneta(planeta.cor, planeta.id), color: 0x7a7a7a, roughness: .95 }));
    this.cena.add(chao);
    const atmosfera = brilho(RAIO * 3.5, planeta.cor, .2);
    this.cena.add(atmosfera);

    // A nave pousada no polo é o ponto de partida.
    const nave = criarNave();
    nave.scale.setScalar(1.7);
    nave.position.set(0, RAIO + 1.8, 0);
    this.cena.add(nave);
    const plataforma = new THREE.Mesh(new THREE.CylinderGeometry(9, 10, 1, 48), new THREE.MeshStandardMaterial({ color: 0x20253a, roughness: .7 }));
    plataforma.position.set(0, RAIO, 0);
    this.cena.add(plataforma);
    this.pontoNave = { id: 'nave', titulo: 'Sua nave', direcao: CIMA.clone(), pos: new THREE.Vector3(0, RAIO, 0) };

    this.temas = def.temas.map((tema) => {
      const direcao = direcaoDoPolo(tema.azimute, tema.distancia);
      const portal = criarPortal(tema, cor.getHex());
      portal.position.copy(direcao).multiplyScalar(RAIO);
      orientar(portal, direcao, tangente(direcao, CIMA));
      this.cena.add(portal);
      portal.userData.concluir(temaConcluido(tema.id));
      return { ...tema, direcao, portal, pos: portal.position.clone() };
    });

    this.criarCaminhos(cor);
    this.criarNeuronios(cor);

    this.personagem = criarPersonagem(cor.getHex());
    this.cena.add(this.personagem);
    this.iAlvo = 0;
    this.pousar();
  }

  /** Pontos de luz no chão, da nave até cada portal. Os temas prontos ficam acesos. */
  criarCaminhos(cor) {
    const pontos = [];
    for (const tema of this.temas) {
      const passos = Math.floor(tema.distancia * RAIO / 3);
      for (let i = 3; i < passos - 1; i++) {
        const p = direcaoDoPolo(tema.azimute, tema.distancia * i / passos).multiplyScalar(RAIO + .08);
        pontos.push({ p, pronto: Boolean(tema.jornada) });
      }
    }
    const malha = new THREE.InstancedMesh(new THREE.SphereGeometry(.26, 10, 8), new THREE.MeshBasicMaterial({ color: 0xffffff }), pontos.length);
    const m = new THREE.Matrix4();
    const claro = cor.clone().multiplyScalar(1.5);
    const apagado = new THREE.Color(0x4c5268);
    pontos.forEach(({ p, pronto }, i) => {
      m.makeTranslation(p.x, p.y, p.z);
      malha.setMatrixAt(i, m);
      malha.setColorAt(i, pronto ? claro : apagado);
    });
    this.cena.add(malha);
  }

  /** O planeta IA é coberto de neurônios luminosos, como o mapa descreve. Ficam longe dos caminhos. */
  criarNeuronios(cor) {
    const livres = (d) => d.angleTo(CIMA) > .32
      && this.temas.every((t) => d.angleTo(t.direcao) > .3 && this.distanciaAoCaminho(d, t) > .11);
    const direcoes = [];
    let tentativas = 0;
    while (direcoes.length < 42 && tentativas++ < 3000) {
      const d = new THREE.Vector3().randomDirection();
      if (livres(d)) direcoes.push(d);
    }
    const quantidadeHastes = 5;
    const somas = new THREE.InstancedMesh(new THREE.SphereGeometry(1, 18, 12), new THREE.MeshBasicMaterial({ color: cor.clone().multiplyScalar(1.5) }), direcoes.length);
    const hastes = new THREE.InstancedMesh(new THREE.CylinderGeometry(.09, .22, 1, 6),
      new THREE.MeshStandardMaterial({ color: cor.clone().multiplyScalar(.55), emissive: cor, emissiveIntensity: .32, roughness: .5 }), direcoes.length * quantidadeHastes);
    const m = new THREE.Matrix4();
    const q = new THREE.Quaternion();
    const s = new THREE.Vector3();
    const eixoY = new THREE.Vector3(0, 1, 0);
    this.topos = [];
    direcoes.forEach((d, i) => {
      const altura = 5 + Math.random() * 4.5;
      const topo = d.clone().multiplyScalar(RAIO + altura);
      const tam = .7 + Math.random() * .55;
      m.compose(topo, q.identity(), s.setScalar(tam));
      somas.setMatrixAt(i, m);
      const halo = brilho(tam * 8, cor, .55);
      halo.position.copy(topo);
      this.cena.add(halo);
      this.topos.push(topo);
      for (let h = 0; h < quantidadeHastes; h++) {
        const lado = new THREE.Vector3().randomDirection();
        lado.addScaledVector(d, -lado.dot(d)).normalize();
        const pe = d.clone().multiplyScalar(RAIO).addScaledVector(lado, 2 + Math.random() * 3.5);
        const vetor = topo.clone().sub(pe);
        const comprimento = vetor.length();
        q.setFromUnitVectors(eixoY, vetor.normalize());
        m.compose(pe.clone().add(topo).multiplyScalar(.5), q, s.set(1, comprimento, 1));
        hastes.setMatrixAt(i * quantidadeHastes + h, m);
      }
    });
    this.cena.add(somas, hastes);

    // Ligações entre neurônios vizinhos, com um pulso de luz correndo por cada uma.
    this.ligacoes = [];
    const material = new THREE.LineBasicMaterial({ color: cor, transparent: true, opacity: .45 });
    this.topos.forEach((a, i) => {
      const vizinhos = this.topos.map((b, j) => ({ j, d: a.distanceTo(b) })).filter((v) => v.j > i && v.d < 62).sort((x, y) => x.d - y.d).slice(0, 2);
      for (const { j } of vizinhos) {
        const b = this.topos[j];
        const pontos = [];
        for (let k = 0; k <= 20; k++) {
          const t = k / 20;
          const dir = a.clone().lerp(b, t).normalize();
          pontos.push(dir.multiplyScalar(THREE.MathUtils.lerp(a.length(), b.length(), t) + Math.sin(t * Math.PI) * 6));
        }
        const curva = new THREE.CatmullRomCurve3(pontos);
        this.cena.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints(pontos), material));
        this.ligacoes.push({ curva, fase: Math.random(), vel: .12 + Math.random() * .16 });
      }
    });
    this.pulsos = new THREE.InstancedMesh(new THREE.SphereGeometry(.34, 8, 6), new THREE.MeshBasicMaterial({ color: new THREE.Color(0xffffff).multiplyScalar(1.6) }), Math.max(this.ligacoes.length, 1));
    this.pulsos.frustumCulled = false;
    this.cena.add(this.pulsos);
  }

  distanciaAoCaminho(d, tema) {
    for (let i = 0; i <= 12; i++) {
      if (d.angleTo(direcaoDoPolo(tema.azimute, tema.distancia * i / 12)) < .11) return 0;
    }
    return 1;
  }

  /** Lista de destinos do Tab: os temas e, por último, a nave. */
  get destinos() { return [...this.temas, this.pontoNave]; }
  get alvo() { return this.destinos[this.iAlvo]; }
  trocarAlvo(passo) {
    const n = this.destinos.length;
    this.iAlvo = (this.iAlvo + passo + n) % n;
  }

  colocar(up, frente) {
    this.up.copy(up).normalize();
    this.frente.copy(tangente(this.up, frente));
    this.vel = 0;
    this.camPos.copy(this.up).multiplyScalar(RAIO + 7.5).addScaledVector(this.frente, -15);
    this.camOlhar.copy(this.up).multiplyScalar(RAIO + 2.5).addScaledVector(this.frente, 8);
    this.camCima.copy(this.up);
    this.aplicarPersonagem();
    this.posicionarCamera();
  }

  /** Ao lado da nave, olhando para o primeiro tema ainda não concluído. */
  pousar() {
    const i = this.temas.findIndex((t) => t.jornada && !this.temaConcluido(t.id));
    this.iAlvo = i >= 0 ? i : 0;
    const alvo = this.temas[this.iAlvo].direcao;
    const inicio = new THREE.Vector3(0, 1, 0).applyAxisAngle(new THREE.Vector3().crossVectors(CIMA, alvo).normalize(), .15);
    this.colocar(inicio, alvo);
  }

  /** Depois de um tema, você reaparece em frente ao portal, voltado para a nave. */
  voltarDoTema(temaId) {
    const tema = this.temas.find((t) => t.id === temaId);
    const eixo = new THREE.Vector3().crossVectors(tema.direcao, CIMA).normalize();
    const inicio = tema.direcao.clone().applyAxisAngle(eixo, .27);
    this.temas.forEach((t) => t.portal.userData.concluir(this.temaConcluido(t.id)));
    const proximo = this.temas.findIndex((t) => t.jornada && !this.temaConcluido(t.id));
    this.iAlvo = proximo >= 0 ? proximo : this.destinos.length - 1;
    this.colocar(inicio, CIMA);
  }

  aplicarPersonagem() {
    this.personagem.position.copy(this.up).multiplyScalar(RAIO);
    orientar(this.personagem, this.up, this.frente);
  }

  posicionarCamera() {
    this.camera.up.copy(this.camCima);
    this.camera.position.copy(this.camPos);
    this.camera.lookAt(this.camOlhar);
  }

  atualizar(dt, teclas) {
    this.tempo += dt;
    const giro = 2 * dt;
    if (teclas.has('ArrowLeft') || teclas.has('KeyA')) this.frente.applyAxisAngle(this.up, giro);
    if (teclas.has('ArrowRight') || teclas.has('KeyD')) this.frente.applyAxisAngle(this.up, -giro);
    if (teclas.has('KeyF')) {
      const para = tangente(this.up, this.alvo.direcao);
      const dif = this.frente.angleTo(para);
      if (dif > 1e-3) this.frente.lerp(para, Math.min(1, dt * 6)).normalize();
      else this.frente.copy(para);
    }

    const corrida = teclas.has('ShiftLeft') || teclas.has('ShiftRight') ? CORRIDA : 1;
    let velAlvo = 0;
    if (teclas.has('ArrowUp') || teclas.has('KeyW')) velAlvo = VELOCIDADE * corrida;
    if (teclas.has('ArrowDown') || teclas.has('KeyS')) velAlvo = -VELOCIDADE * .6;
    this.vel += (velAlvo - this.vel) * Math.min(1, dt * 7);

    if (Math.abs(this.vel) > .01) {
      // Andar em uma esfera é girar a posição e a direção em torno do mesmo eixo.
      const eixo = new THREE.Vector3().crossVectors(this.up, this.frente).normalize();
      const angulo = this.vel * dt / RAIO;
      this.up.applyAxisAngle(eixo, angulo).normalize();
      this.frente.applyAxisAngle(eixo, angulo);
    }
    this.frente.addScaledVector(this.up, -this.frente.dot(this.up)).normalize();
    this.aplicarPersonagem();
    this.personagem.userData.andar(dt, this.vel / VELOCIDADE);

    this.perto = null;
    let menor = ALCANCE;
    for (const d of this.destinos) {
      const a = this.up.angleTo(d.direcao);
      if (a < menor) { menor = a; this.perto = d; }
    }

    for (const t of this.temas) t.portal.userData.girar(this.tempo);
    const m = new THREE.Matrix4();
    this.ligacoes.forEach((l, i) => {
      const p = l.curva.getPoint((l.fase + this.tempo * l.vel) % 1);
      m.makeTranslation(p.x, p.y, p.z);
      this.pulsos.setMatrixAt(i, m);
    });
    this.pulsos.instanceMatrix.needsUpdate = true;

    const camAlvo = this.up.clone().multiplyScalar(RAIO + 7.5).addScaledVector(this.frente, -15);
    const olharAlvo = this.up.clone().multiplyScalar(RAIO + 2.5).addScaledVector(this.frente, 8);
    this.camPos.lerp(camAlvo, Math.min(1, dt * 5));
    this.camOlhar.lerp(olharAlvo, Math.min(1, dt * 6));
    this.camCima.lerp(this.up, Math.min(1, dt * 5)).normalize();
    this.posicionarCamera();
  }

  liberar() {
    this.cena.traverse((o) => {
      o.geometry?.dispose();
      if (o.material) { o.material.map?.dispose(); o.material.dispose(); }
    });
  }
}
