// Liga tudo: tela, teclado, som, o Cosmos e as jornadas dentro dos planetas.
import * as THREE from 'three';
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/addons/postprocessing/RenderPass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { OutputPass } from 'three/addons/postprocessing/OutputPass.js';
import { Cosmos } from './cosmos.js';
import { Jornada } from './jornada.js';
import { criarMundoChatbot } from './mundos/ia_chatbot.js';

// Para adicionar um planeta jogável: crie o mundo em src/mundos e registre aqui, pelo id do planeta.
const JORNADAS = {
  14: { arquivo: 'jornadas/ia-chatbot.json', criarMundo: criarMundoChatbot },
};

const $ = (id) => document.getElementById(id);
const CHAVE_PROGRESSO = 'cosmos-do-codigo.concluidos';

const concluidos = new Set(JSON.parse(localStorage.getItem(CHAVE_PROGRESSO) ?? '[]'));
const salvarProgresso = () => localStorage.setItem(CHAVE_PROGRESSO, JSON.stringify([...concluidos]));

const renderizador = new THREE.WebGLRenderer({ canvas: $('tela'), antialias: true, powerPreference: 'high-performance' });
renderizador.setPixelRatio(Math.min(devicePixelRatio, 1.5));
renderizador.toneMapping = THREE.ACESFilmicToneMapping;
renderizador.toneMappingExposure = 1.05;
const camera = new THREE.PerspectiveCamera(55, 1, .1, 7000);

const composer = new EffectComposer(renderizador);
const passoCena = new RenderPass(new THREE.Scene(), camera);
const bloom = new UnrealBloomPass(new THREE.Vector2(1, 1), .34, .5, .92);
composer.addPass(passoCena);
composer.addPass(bloom);
composer.addPass(new OutputPass());

function ajustarTela() {
  const { innerWidth: L, innerHeight: A } = window;
  renderizador.setSize(L, A, false);
  composer.setPixelRatio(renderizador.getPixelRatio());
  composer.setSize(L, A);
  camera.aspect = L / A;
  camera.updateProjectionMatrix();
}
addEventListener('resize', ajustarTela);
ajustarTela();

const planetas = await (await fetch('../universo/planetas.json')).json();
const construidos = {};
for (const [id, j] of Object.entries(JORNADAS)) {
  construidos[id] = { ...j, def: await (await fetch(j.arquivo)).json() };
}
const cosmos = new Cosmos(planetas, construidos, camera);
cosmos.aplicarProgresso(concluidos);
cosmos.posicionarPerto(14);

let estado = 'abertura'; // abertura, cosmos, jornada, transicao
let jornada = null;
let idPlanetaAtual = null;
let somLigado = true;
let audio = null;
const teclas = new Set();

function falar(def, indice) {
  audio?.pause();
  audio = null;
  if (!somLigado) return;
  audio = new Audio(`audio/${def.id}/${def.estacoes[indice].id}.mp3`);
  audio.play().catch(() => {});
}

function mostrarHud(qual) {
  $('hud').hidden = false;
  $('hud-cosmos').hidden = qual !== 'cosmos';
  $('hud-jornada').hidden = qual !== 'jornada';
}

let avisoFixoAte = 0;
function avisar(texto, segundos = 7) {
  const a = $('aviso');
  a.textContent = texto;
  a.hidden = false;
  avisoFixoAte = performance.now() + segundos * 1000;
}

function transicao(cor, meio) {
  estado = 'transicao';
  teclas.clear();
  const t = $('transicao');
  t.style.background = `radial-gradient(circle, #fff 0%, ${cor} 70%)`;
  t.style.opacity = '1';
  setTimeout(() => {
    meio();
    setTimeout(() => { t.style.opacity = '0'; }, 120);
  }, 600);
}

function montarTrilha(def) {
  $('trilha').replaceChildren(...def.estacoes.map(() => document.createElement('i')));
}

function aoMudarEstacao(def, indice) {
  const e = def.estacoes[indice];
  [...$('trilha').children].forEach((bolinha, i) => {
    bolinha.className = i === indice ? 'atual' : (i < indice ? 'feita' : '');
  });
  $('voce').innerHTML = 'Você agora é: <b></b>';
  $('voce').querySelector('b').textContent = e.voce;
  $('legenda-titulo').textContent = e.titulo;
  $('legenda-texto').textContent = e.narracao;
  falar(def, indice);
}

function entrarNoPlaneta(planeta, indice = 0) {
  const { def, criarMundo } = construidos[planeta.id];
  idPlanetaAtual = planeta.id;
  montarTrilha(def);
  jornada = new Jornada(def, criarMundo, camera, (i) => aoMudarEstacao(def, i));
  jornada.irPara(indice);
  passoCena.scene = jornada.cena;
  mostrarHud('jornada');
  estado = 'jornada';
}

function voltarAoCosmos(terminou) {
  audio?.pause();
  const idPlaneta = idPlanetaAtual;
  const def = construidos[idPlaneta].def;
  const proximo = terminou ? def.saida?.proximo : undefined;
  if (terminou) {
    concluidos.add(idPlaneta);
    salvarProgresso();
    cosmos.aplicarProgresso(concluidos);
  }
  jornada.liberar();
  jornada = null;
  idPlanetaAtual = null;
  cosmos.posicionarPerto(idPlaneta, proximo);
  passoCena.scene = cosmos.cena;
  mostrarHud('cosmos');
  estado = 'cosmos';
  if (terminou && proximo) {
    const nome = planetas.find((p) => p.id === proximo).nome;
    avisar(`Planeta concluído! A ponte até ${nome}: ${def.saida.ponte}`, 9);
  }
}

addEventListener('keydown', (e) => {
  if (['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'Space', 'Tab'].includes(e.code)) e.preventDefault();
  if (e.repeat) return;
  if (estado === 'abertura') {
    if (e.code === 'Enter') {
      $('abertura').hidden = true;
      passoCena.scene = cosmos.cena;
      mostrarHud('cosmos');
      estado = 'cosmos';
    }
    return;
  }
  if (estado === 'transicao') return;
  teclas.add(e.code);
  if (estado === 'cosmos') {
    if (e.code === 'Tab') cosmos.trocarAlvo(e.shiftKey ? -1 : 1);
    if (e.code === 'Enter' && cosmos.perto) {
      const p = cosmos.perto;
      if (p.pronto) transicao(p.cor, () => entrarNoPlaneta(p));
      else avisar(`${p.nome} ainda não foi construído. Escolha este assunto em uma próxima sessão.`);
    }
  }
  if (estado === 'jornada') {
    if (e.code === 'Escape') transicao('#05040c', () => voltarAoCosmos(false));
    if (e.code === 'Space') falar(jornada.def, jornada.indice);
    if (e.code === 'KeyM') {
      somLigado = !somLigado;
      if (!somLigado) audio?.pause();
    }
  }
});
addEventListener('keyup', (e) => teclas.delete(e.code));
addEventListener('blur', () => teclas.clear());

// Arrastar o mouse olha em volta dentro do planeta. Ao soltar, a câmera volta à vista planejada.
$('tela').addEventListener('pointerdown', () => { if (jornada) jornada.arrastando = true; });
addEventListener('pointerup', () => { if (jornada) jornada.arrastando = false; });
addEventListener('pointermove', (e) => {
  if (!jornada?.arrastando) return;
  jornada.olharYaw -= e.movementX * .004;
  jornada.olharPitch = THREE.MathUtils.clamp(jornada.olharPitch - e.movementY * .003, -.6, .6);
});

function atualizarHudCosmos() {
  $('contagem').innerHTML = `<b>${concluidos.size}</b> de ${planetas.length} planetas concluídos`;
  const alvo = cosmos.alvo;
  const dist = Math.round(cosmos.nave.position.distanceTo(alvo.pos));
  $('destino').innerHTML = '<small>Destino</small><strong></strong><small></small>';
  $('destino').querySelector('strong').textContent = alvo.nome;
  $('destino').lastElementChild.textContent = `${dist} de distância · ${concluidos.has(alvo.id) ? 'concluído' : (alvo.pronto ? 'pronto para jogar' : 'ainda não construído')}`;

  // A marca segue o destino na tela. Se ele sair do quadro, fica na borda apontando para ele.
  const p = alvo.pos.clone().project(camera);
  const atras = p.z > 1;
  let x = p.x; let y = p.y;
  if (atras) { x = -x; y = -y; }
  const fora = atras || Math.abs(x) > .92 || Math.abs(y) > .86;
  if (fora) {
    const k = Math.max(Math.abs(x) / .92, Math.abs(y) / .86, atras ? 1.0001 : 0);
    x /= k; y /= k;
  }
  const m = $('marcador');
  m.style.left = `${(x + 1) / 2 * innerWidth}px`;
  m.style.top = `${(1 - y) / 2 * innerHeight}px`;
  $('marcador-seta').style.transform = fora ? `rotate(${Math.atan2(x, y)}rad)` : 'rotate(180deg)';
  // O nome do destino já aparece sobre o planeta. A marca só o repete quando ele está fora da tela.
  $('marcador-texto').textContent = fora ? alvo.nome : '';

  if (performance.now() > avisoFixoAte) {
    const a = $('aviso');
    if (cosmos.perto) {
      a.hidden = false;
      a.textContent = cosmos.perto.pronto
        ? `Aperte Enter para entrar em ${cosmos.perto.nome}`
        : `${cosmos.perto.nome}: ainda não construído`;
    } else a.hidden = true;
  }
}

let anterior = performance.now();
function quadro(agora) {
  requestAnimationFrame(quadro);
  // O relógio do primeiro quadro pode vir antes de `anterior`, e um tempo negativo quebraria as curvas.
  const dt = THREE.MathUtils.clamp((agora - anterior) / 1000, 0, .05);
  anterior = agora;

  if (estado === 'jornada' && jornada) {
    const resultado = jornada.atualizar(dt, teclas);
    $('legenda').classList.toggle('apagada', Math.abs(jornada.v) > 2);
    if (resultado === 'sair') transicao(cosmos.planetas.find((p) => p.id === idPlanetaAtual).cor, () => voltarAoCosmos(true));
  } else if (estado === 'transicao' && jornada) {
    jornada.atualizar(dt, new Set());
  } else {
    cosmos.atualizar(dt, estado === 'cosmos' ? teclas : new Set());
    if (estado === 'cosmos') atualizarHudCosmos();
  }
  composer.render(dt);
}

passoCena.scene = cosmos.cena;

// Atalho para teste: ?jornada=14&estacao=3 abre direto em uma estação.
const parametros = new URLSearchParams(location.search);
if (parametros.has('jornada')) {
  $('abertura').hidden = true;
  entrarNoPlaneta(cosmos.planetas.find((p) => p.id === Number(parametros.get('jornada'))), Number(parametros.get('estacao') ?? 0));
}

window.__cosmos = {
  estado: () => ({
    estado,
    indice: jornada?.indice ?? null,
    s: jornada?.s ?? null,
    total: jornada?.total ?? null,
    v: jornada?.v ?? null,
    alvo: cosmos.alvo.nome,
    perto: cosmos.perto?.nome ?? null,
    distancia: cosmos.nave.position.distanceTo(cosmos.alvo.pos),
    concluidos: [...concluidos],
  }),
};

requestAnimationFrame(quadro);
