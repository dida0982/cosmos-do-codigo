// O motor das jornadas: você percorre um caminho dentro do planeta e para em cada estação.
// O conteúdo de cada planeta fica em src/mundos. Este arquivo não sabe nada sobre chatbots.
import * as THREE from 'three';
import { suave } from './util.js';

const VELOCIDADE = 42;
const FRENTE = ['ArrowRight', 'ArrowUp', 'KeyD', 'KeyW'];
const TRAS = ['ArrowLeft', 'ArrowDown', 'KeyA', 'KeyS'];

export class Jornada {
  constructor(definicao, criarMundo, camera, aoMudarEstacao) {
    this.def = definicao;
    this.camera = camera;
    this.aoMudarEstacao = aoMudarEstacao;
    this.cena = new THREE.Scene();
    this.mundo = criarMundo(this.cena, definicao);
    this.curva = this.mundo.curva;
    this.total = this.curva.getLength();
    this.pontos = this.mundo.estacoes.map((e) => e.s * this.total);

    this.s = 0; this.v = 0; this.indice = 0; this.trava = true;
    this.pronta = false;
    this.olharYaw = 0; this.olharPitch = 0; this.arrastando = false;
    this.camPos = new THREE.Vector3(); this.camOlhar = new THREE.Vector3();
    this.tempo = 0; this.tempoNaEstacao = 0;
  }

  irPara(indice) {
    this.indice = indice;
    this.s = this.pontos[indice];
    this.v = 0;
    this.trava = true;
    this.chegar(indice, true);
  }

  chegar(indice, instantaneo = false) {
    this.indice = indice;
    this.tempoNaEstacao = 0;
    this.mundo.estacoes[indice].aoChegar?.();
    this.mundo.jogador.mudarForma(this.def.estacoes[indice].forma);
    this.aoMudarEstacao(indice);
    if (instantaneo) {
      this.calcularCamera(1);
      this.camPos.copy(this.camAlvoPos);
      this.camOlhar.copy(this.camAlvoOlhar);
    }
  }

  quadroEm(s) {
    const u = THREE.MathUtils.clamp(s / this.total, 0, 1);
    const pos = this.curva.getPointAt(u % 1);
    const tan = this.curva.getTangentAt(u % 1);
    return { pos, tan };
  }

  /** Devolve 'sair' quando o jogador pede para avançar depois da última estação. */
  atualizar(dt, teclas) {
    this.tempo += dt;
    this.tempoNaEstacao += dt;
    const frente = FRENTE.some((k) => teclas.has(k));
    const tras = TRAS.some((k) => teclas.has(k));
    if (!frente && !tras) this.trava = false;

    const ultima = this.pontos.length - 1;
    let resultado = null;
    if (!this.trava && frente && this.s >= this.pontos[ultima] - 1e-3) resultado = 'sair';

    let velAlvo = 0;
    const turbo = teclas.has('ShiftLeft') || teclas.has('ShiftRight') ? 2 : 1;
    if (!this.trava && frente && this.s < this.pontos[ultima]) velAlvo = VELOCIDADE * turbo;
    if (!this.trava && tras && this.s > 0) velAlvo = -VELOCIDADE * turbo;

    // Desacelera ao se aproximar da próxima estação, para a chegada ser suave.
    const proximoFrente = this.pontos.find((p) => p > this.s + 1e-3);
    const proximoTras = [...this.pontos].reverse().find((p) => p < this.s - 1e-3);
    if (velAlvo > 0 && proximoFrente !== undefined) velAlvo = Math.min(velAlvo, Math.max(9, (proximoFrente - this.s) * 1.7));
    if (velAlvo < 0 && proximoTras !== undefined) velAlvo = Math.max(velAlvo, -Math.max(9, (this.s - proximoTras) * 1.7));
    this.v += (velAlvo - this.v) * Math.min(1, dt * 5);
    if (Math.abs(this.v) < .02 && velAlvo === 0) this.v = 0;

    const novo = this.s + this.v * dt;
    if (this.v > 0 && proximoFrente !== undefined && novo >= proximoFrente) {
      this.s = proximoFrente; this.v = 0; this.trava = true;
      this.chegar(this.pontos.indexOf(proximoFrente));
    } else if (this.v < 0 && proximoTras !== undefined && novo <= proximoTras) {
      this.s = proximoTras; this.v = 0; this.trava = true;
      this.chegar(this.pontos.indexOf(proximoTras));
    } else {
      this.s = THREE.MathUtils.clamp(novo, 0, this.pontos[ultima]);
    }

    const { pos, tan } = this.quadroEm(this.s);
    const j = this.mundo.jogador;
    j.grupo.position.copy(pos);
    j.grupo.lookAt(pos.clone().add(tan));
    j.atualizar(dt, this.tempo, Math.abs(this.v) / VELOCIDADE);

    this.mundo.atualizar?.(dt, this.tempo, this);
    this.calcularCamera(dt);
    return resultado;
  }

  calcularCamera(dt) {
    const { pos, tan } = this.quadroEm(this.s);
    const cima = new THREE.Vector3(0, 1, 0);
    const lado = new THREE.Vector3().crossVectors(cima, tan).normalize();

    const viagemPos = pos.clone().addScaledVector(tan, -17).addScaledVector(cima, 5.5);
    const viagemOlhar = pos.clone().addScaledVector(tan, 12);

    // Perto de uma estação, a câmera abre para a vista planejada daquela cena.
    let maisPerto = 0; let menor = Infinity;
    this.pontos.forEach((p, i) => { const d = Math.abs(p - this.s); if (d < menor) { menor = d; maisPerto = i; } });
    const e = this.mundo.estacoes[maisPerto];
    const q = this.quadroEm(this.pontos[maisPerto]);
    const qLado = new THREE.Vector3().crossVectors(cima, q.tan).normalize();
    const [vx, vy, vz] = e.vista ?? [18, 8, 18];
    const [ox, oy, oz] = e.olhar ?? [0, 0, 0];
    const vistaPos = q.pos.clone().addScaledVector(qLado, vx).addScaledVector(cima, vy).addScaledVector(q.tan, vz);
    const vistaOlhar = q.pos.clone().addScaledVector(qLado, ox).addScaledVector(cima, oy).addScaledVector(q.tan, oz);
    const k = 1 - suave(menor / 34);

    this.camAlvoPos = viagemPos.lerp(vistaPos, k);
    this.camAlvoOlhar = viagemOlhar.lerp(vistaOlhar, k);
    this.camPos.lerp(this.camAlvoPos, Math.min(1, dt * 3.2));
    this.camOlhar.lerp(this.camAlvoOlhar, Math.min(1, dt * 3.6));

    if (!this.arrastando) {
      this.olharYaw *= Math.max(0, 1 - dt * 1.5);
      this.olharPitch *= Math.max(0, 1 - dt * 1.5);
    }
    const r = this.camPos.clone().sub(this.camOlhar);
    r.applyAxisAngle(cima, this.olharYaw);
    r.applyAxisAngle(lado, this.olharPitch);
    this.camera.position.copy(this.camOlhar).add(r);
    this.camera.lookAt(this.camOlhar);
  }

  liberar() {
    this.cena.traverse((o) => {
      o.geometry?.dispose();
      if (o.material) { o.material.map?.dispose(); o.material.dispose(); }
    });
  }
}
