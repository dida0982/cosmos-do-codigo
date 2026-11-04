// Liga tudo: tela, teclado, som e os três níveis do jogo: Cosmos, superfície do planeta e tema.
import * as THREE from 'three';
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/addons/postprocessing/RenderPass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { OutputPass } from 'three/addons/postprocessing/OutputPass.js';
import { Cosmos } from './cosmos.js';
import { Jornada } from './jornada.js';
import { Musica } from './musica.js';
import { Superficie } from './superficie.js';
import { criarMundoChatbot } from './mundos/ia_chatbot.js';

// Para adicionar um planeta: crie jogo/planetas/<nome>.json com a lista de temas e registre aqui.
const PLANETAS_JOGAVEIS = { 14: 'planetas/ia.json' };
// Para adicionar um tema: crie a jornada e o mundo, registre aqui e aponte para ela no JSON do planeta.
const MUNDOS = { 'ia-chatbot': criarMundoChatbot };

const $ = (id) => document.getElementById(id);
const CHAVE_PROGRESSO = 'cosmos-do-codigo.progresso';
const CHAVE_ANTIGA = 'cosmos-do-codigo.concluidos';

function carregarProgresso() {
  const salvo = JSON.parse(localStorage.getItem(CHAVE_PROGRESSO) ?? 'null');
  if (salvo) return new Set(salvo.temas);
  // Quem concluiu o planeta IA antes de existirem temas tinha concluído o chatbot.
  const antigo = JSON.parse(localStorage.getItem(CHAVE_ANTIGA) ?? '[]');
  return new Set(antigo.includes(14) ? ['14:chatbot'] : []);
}
const temasFeitos = carregarProgresso();
const salvarProgresso = () => localStorage.setItem(CHAVE_PROGRESSO, JSON.stringify({ versao: 1, temas: [...temasFeitos] }));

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
const jornadas = {};
for (const [id, arquivo] of Object.entries(PLANETAS_JOGAVEIS)) {
  const def = await (await fetch(arquivo)).json();
  construidos[id] = def;
  for (const tema of def.temas) {
    if (tema.jornada) jornadas[tema.jornada] = await (await fetch(`jornadas/${tema.jornada}.json`)).json();
  }
}

/** Um planeta está concluído quando todos os temas já construídos nele foram concluídos. */
function planetasConcluidos() {
  return new Set(Object.entries(construidos)
    .filter(([id, def]) => def.temas.filter((t) => t.jornada).every((t) => temasFeitos.has(`${id}:${t.id}`)))
    .map(([id]) => Number(id)));
}

const cosmos = new Cosmos(planetas, construidos, camera);
cosmos.aplicarProgresso(planetasConcluidos());
cosmos.posicionarPerto(14);

let estado = 'abertura'; // abertura, cosmos, superficie, jornada, transicao
let jornada = null;
let superficie = null;
let idPlanetaAtual = null;
let temaAtual = null;
let somLigado = true;
let audio = null;
const musica = new Musica();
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
  $('hud-comum').hidden = qual === 'jornada';
  $('hud-cosmos').hidden = qual !== 'cosmos';
  $('hud-superficie').hidden = qual !== 'superficie';
  $('hud-jornada').hidden = qual !== 'jornada';
  $('aviso').hidden = true;
  avisoFixoAte = 0;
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

function montarListaDeTemas() {
  const lista = $('lista-temas');
  lista.replaceChildren();
  const titulo = document.createElement('h3');
  titulo.textContent = `Temas de ${superficie.planeta.nome}`;
  lista.append(titulo);
  superficie.temas.forEach((t, i) => {
    const linha = document.createElement('div');
    const feito = temasFeitos.has(`${idPlanetaAtual}:${t.id}`);
    linha.className = `tema${i === superficie.iAlvo ? ' selecionado' : ''}${t.jornada ? '' : ' em-breve'}`;
    linha.textContent = `${feito ? '✓' : (t.jornada ? '●' : '○')} ${t.titulo}${t.jornada ? '' : ' (em breve)'}`;
    lista.append(linha);
  });
}

function pousar(planeta) {
  idPlanetaAtual = planeta.id;
  superficie = new Superficie(planeta, construidos[planeta.id], camera, (id) => temasFeitos.has(`${planeta.id}:${id}`));
  passoCena.scene = superficie.cena;
  mostrarHud('superficie');
  montarListaDeTemas();
  estado = 'superficie';
}

function entrarNoTema(tema, indice = 0) {
  const def = jornadas[tema.jornada];
  temaAtual = tema;
  montarTrilha(def);
  camera.up.set(0, 1, 0);
  jornada = new Jornada(def, MUNDOS[tema.jornada], camera, (i) => aoMudarEstacao(def, i));
  jornada.irPara(indice);
  passoCena.scene = jornada.cena;
  mostrarHud('jornada');
  estado = 'jornada';
}

function voltarDoTema(terminou) {
  audio?.pause();
  const tema = temaAtual;
  if (terminou) {
    temasFeitos.add(`${idPlanetaAtual}:${tema.id}`);
    salvarProgresso();
    cosmos.aplicarProgresso(planetasConcluidos());
  }
  jornada.liberar();
  jornada = null;
  temaAtual = null;
  superficie.voltarDoTema(tema.id);
  passoCena.scene = superficie.cena;
  mostrarHud('superficie');
  montarListaDeTemas();
  estado = 'superficie';
  if (terminou) avisar(`Tema concluído: ${tema.titulo}. Escolha outro portal ou volte à nave.`, 7);
}

function decolar() {
  const idPlaneta = idPlanetaAtual;
  const def = construidos[idPlaneta];
  const concluiu = planetasConcluidos().has(idPlaneta);
  const proximo = concluiu ? def.saida?.proximo : undefined;
  superficie.liberar();
  superficie = null;
  idPlanetaAtual = null;
  camera.up.set(0, 1, 0);
  cosmos.posicionarPerto(idPlaneta, proximo);
  passoCena.scene = cosmos.cena;
  mostrarHud('cosmos');
  estado = 'cosmos';
  if (proximo) {
    const nome = planetas.find((p) => p.id === proximo).nome;
    avisar(`A ponte até ${nome}: ${def.saida.ponte}`, 9);
  }
}

function interagirNaSuperficie() {
  const alvo = superficie.perto;
  if (!alvo) return;
  const cor = superficie.planeta.cor;
  if (alvo.id === 'nave') transicao('#05040c', decolar);
  else if (alvo.jornada) transicao(cor, () => entrarNoTema(alvo));
  else avisar(`${alvo.titulo}: este tema ainda vai ser construído.`);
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
  if (e.code === 'KeyM') {
    somLigado = !somLigado;
    if (!somLigado) audio?.pause();
  }
  if (estado === 'cosmos') {
    if (e.code === 'Tab') cosmos.trocarAlvo(e.shiftKey ? -1 : 1);
    if (e.code === 'Enter' && cosmos.perto) {
      const p = cosmos.perto;
      if (p.pronto) transicao(p.cor, () => pousar(p));
      else avisar(`${p.nome} ainda não foi construído. Escolha este assunto em uma próxima sessão.`);
    }
  }
  if (estado === 'superficie') {
    if (e.code === 'Tab') { superficie.trocarAlvo(e.shiftKey ? -1 : 1); montarListaDeTemas(); }
    if (e.code === 'Enter') interagirNaSuperficie();
    if (e.code === 'Escape') transicao('#05040c', decolar);
  }
  if (estado === 'jornada') {
    if (e.code === 'Escape') transicao(superficie.planeta.cor, () => voltarDoTema(false));
    if (e.code === 'Space') falar(jornada.def, jornada.indice);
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
  const concluidos = planetasConcluidos();
  $('contagem').innerHTML = `<b>${concluidos.size}</b> de ${planetas.length} planetas concluídos`;
  const alvo = cosmos.alvo;
  const dist = Math.round(cosmos.nave.position.distanceTo(alvo.pos));
  const situacao = concluidos.has(alvo.id) ? 'concluído' : (alvo.pronto ? 'pronto para pousar' : 'ainda não construído');
  mostrarDestino(alvo.nome, `${dist} de distância · ${situacao}`);
  mostrarMarcador(alvo.pos, alvo.nome);

  if (performance.now() > avisoFixoAte) {
    const a = $('aviso');
    if (cosmos.perto) {
      a.hidden = false;
      a.textContent = cosmos.perto.pronto
        ? `Aperte Enter para pousar em ${cosmos.perto.nome}`
        : `${cosmos.perto.nome}: ainda não construído`;
    } else a.hidden = true;
  }
}

function atualizarHudSuperficie() {
  const temas = superficie.temas;
  const prontos = temas.filter((t) => t.jornada);
  const feitos = prontos.filter((t) => temasFeitos.has(`${idPlanetaAtual}:${t.id}`));
  $('contagem').innerHTML = `<b>${feitos.length}</b> de ${prontos.length} temas prontos concluídos · ${temas.length - prontos.length} em breve`;
  const alvo = superficie.alvo;
  mostrarDestino(alvo.titulo, alvo.id === 'nave' ? 'para voltar ao espaço' : alvo.subtitulo);
  mostrarMarcador(alvo.pos, alvo.titulo);

  if (performance.now() > avisoFixoAte) {
    const a = $('aviso');
    const p = superficie.perto;
    if (p) {
      a.hidden = false;
      if (p.id === 'nave') a.textContent = 'Aperte Enter para decolar';
      else a.textContent = p.jornada ? `Aperte Enter para entrar em: ${p.titulo}` : `${p.titulo}: em breve`;
    } else a.hidden = true;
  }
}

function mostrarDestino(nome, detalhe) {
  $('destino').innerHTML = '<small>Destino</small><strong></strong><small></small>';
  $('destino').querySelector('strong').textContent = nome;
  $('destino').lastElementChild.textContent = detalhe;
}

function mostrarMarcador(posicao, nome) {
  // A marca segue o destino na tela. Se ele sair do quadro, fica na borda apontando para ele.
  const p = posicao.clone().project(camera);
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
  $('marcador-texto').textContent = fora ? nome : '';
}

let anterior = performance.now();
function quadro(agora) {
  requestAnimationFrame(quadro);
  // O relógio do primeiro quadro pode vir antes de `anterior`, e um tempo negativo quebraria as curvas.
  const dt = THREE.MathUtils.clamp((agora - anterior) / 1000, 0, .05);
  anterior = agora;

  // A música toca só no espaço. Ela some aos poucos ao pousar e volta ao decolar.
  if (estado === 'cosmos' && somLigado) musica.tocar();
  else musica.parar();

  if (estado === 'jornada' && jornada) {
    const resultado = jornada.atualizar(dt, teclas);
    $('legenda').classList.toggle('apagada', Math.abs(jornada.v) > 2);
    if (resultado === 'sair') transicao(superficie.planeta.cor, () => voltarDoTema(true));
  } else if (estado === 'superficie') {
    superficie.atualizar(dt, teclas);
    atualizarHudSuperficie();
  } else if (estado === 'transicao' && jornada) {
    jornada.atualizar(dt, new Set());
  } else if (estado === 'transicao' && superficie) {
    superficie.atualizar(dt, new Set());
  } else {
    cosmos.atualizar(dt, estado === 'cosmos' ? teclas : new Set());
    if (estado === 'cosmos') atualizarHudCosmos();
  }
  composer.render(dt);
}

passoCena.scene = cosmos.cena;

// Atalhos para teste: ?pousar=14 abre na superfície, e ?jornada=ia-chatbot&estacao=3 abre em uma estação.
const parametros = new URLSearchParams(location.search);
if (parametros.has('jornada')) {
  const idJornada = parametros.get('jornada');
  const [id, def] = Object.entries(construidos).find(([, d]) => d.temas.some((t) => t.jornada === idJornada));
  $('abertura').hidden = true;
  pousar(cosmos.planetas.find((p) => p.id === Number(id)));
  entrarNoTema(def.temas.find((t) => t.jornada === idJornada), Number(parametros.get('estacao') ?? 0));
} else if (parametros.has('pousar')) {
  $('abertura').hidden = true;
  pousar(cosmos.planetas.find((p) => p.id === Number(parametros.get('pousar'))));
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
    concluidos: [...planetasConcluidos()],
    temasFeitos: [...temasFeitos],
    alvoSuperficie: superficie?.alvo.id ?? null,
    pertoSuperficie: superficie?.perto?.id ?? null,
    aviso: $('aviso').hidden ? null : $('aviso').textContent,
    musica: { tocando: musica.tocando, contexto: musica.ctx?.state ?? null, nivel: musica.nivel() },
  }),
};

requestAnimationFrame(quadro);
