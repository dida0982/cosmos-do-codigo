// Planeta Inteligência Artificial: a mensagem atravessa um chatbot com RAG e volta para o cliente.
// A loja, os documentos e os números dos vetores são exemplos fictícios.
import * as THREE from 'three';
import { brilho, caixa, ceuInterior, esfera, estrelas, placa, rotulo, suave } from '../util.js';

const COR = 0xff4d6d;
const AZUL = 0x4cc9ff;
const VERDE = 0x45e08a;
const OURO = 0xf2c14e;
const PERGUNTA = 'Qual é o prazo para trocar um produto?';
const RESPOSTA = 'Você pode trocar em até 30 dias, com a nota fiscal.';
const TOKENS = ['Você', 'pode', 'trocar', 'em', 'até', '30', 'dias', ',', 'com', 'a', 'nota', 'fiscal', '.'];
const FONTE_CODIGO = 'Consolas, "Courier New", monospace';

function criarJogador() {
  const grupo = new THREE.Group();
  const formas = {};

  const mensagem = new THREE.Group();
  mensagem.add(esfera(1.5, COR, 1.6));
  const anel = new THREE.Mesh(new THREE.TorusGeometry(2.3, .1, 8, 48), new THREE.MeshBasicMaterial({ color: 0xffffff }));
  mensagem.add(anel);
  mensagem.userData.girar = (t) => { anel.rotation.x = t * 1.2; anel.rotation.y = t * .8; };
  formas.mensagem = mensagem;

  const cifrada = new THREE.Group();
  cifrada.add(caixa(2.8, 2.3, 1.5, VERDE, VERDE, .9));
  const arco = new THREE.Mesh(new THREE.TorusGeometry(.9, .22, 10, 24, Math.PI), new THREE.MeshStandardMaterial({ color: 0xe6edf7, metalness: .9, roughness: .25 }));
  arco.position.y = 1.15;
  cifrada.add(arco);
  formas.cifrada = cifrada;

  const pacotes = new THREE.Group();
  for (let i = 0; i < 14; i++) {
    const c = caixa(.8, .8, .8, AZUL, AZUL, 1.3);
    c.userData.fase = i / 14 * Math.PI * 2;
    pacotes.add(c);
  }
  pacotes.userData.girar = (t) => pacotes.children.forEach((c, i) => {
    const a = c.userData.fase + t * 1.7;
    c.position.set(Math.cos(a) * 2.6, Math.sin(a * 2) * 1.3, Math.sin(a) * 2.6 + Math.sin(t + i) * .4);
    c.rotation.set(t + i, t * .7, 0);
  });
  formas.pacotes = pacotes;

  const json = new THREE.Group();
  json.add(caixa(2.8, 2.8, 2.8, OURO, OURO, .55));
  const chaves = rotulo('{ }', 7, '#201400');
  chaves.position.z = -1.6;
  chaves.material.depthTest = false;
  json.add(chaves);
  formas.json = json;

  const vetor = new THREE.Group();
  [.5, 1.6, 2.6, .9, 2.1, 1.3, 2.9, .7].forEach((h, i) => {
    const b = caixa(.42, h, .42, 0xb388ff, 0xb388ff, 1.2);
    b.position.set((i - 3.5) * .62, h / 2 - 1.2, 0);
    vetor.add(b);
  });
  formas.vetor = vetor;

  const prompt = new THREE.Group();
  [COR, VERDE, OURO].forEach((c, i) => {
    const p = caixa(3.6, .34, 2.6, c, c, 1);
    p.position.y = (i - 1) * .85;
    prompt.add(p);
  });
  prompt.userData.girar = (t) => { prompt.rotation.y = t * .7; };
  formas.prompt = prompt;

  const tokens = new THREE.Group();
  for (let i = 0; i < 9; i++) {
    const c = new THREE.Mesh(new THREE.CapsuleGeometry(.34, .75, 6, 12), new THREE.MeshBasicMaterial({ color: new THREE.Color(COR).multiplyScalar(1.5) }));
    c.rotation.x = Math.PI / 2;
    tokens.add(c);
  }
  tokens.userData.girar = (t) => tokens.children.forEach((c, i) => {
    c.position.set(Math.sin(t * 2.4 + i * .8) * .9, Math.cos(t * 2 + i * .6) * .6, -i * 1.25 + 4);
  });
  formas.tokens = tokens;

  for (const f of Object.values(formas)) { f.visible = false; grupo.add(f); }
  const luz = brilho(11, COR, .75);
  grupo.add(luz);

  const etiqueta = placa([''], 15, { resX: 1024, resY: 240, tam: 54, centro: true });
  etiqueta.position.y = 5.4;
  etiqueta.visible = false;
  grupo.add(etiqueta);

  let atual = null;
  let pop = 1;
  return {
    grupo,
    mudarForma(nome) {
      if (atual === nome) return;
      if (atual) formas[atual].visible = false;
      atual = nome;
      formas[nome].visible = true;
      pop = 0;
    },
    escrever(texto) {
      etiqueta.visible = Boolean(texto);
      if (texto) etiqueta.userData.redesenhar([texto]);
    },
    atualizar(dt, t) {
      pop = Math.min(1, pop + dt * 2.6);
      const f = formas[atual];
      if (!f) return;
      f.scale.setScalar(.2 + .8 * suave(pop));
      f.userData.girar?.(t);
      if (!f.userData.girar) f.rotation.y = t * .6;
    },
  };
}

function roteador() {
  const r = new THREE.Group();
  r.add(caixa(8, 2.4, 5, 0x1c2336, AZUL, .1));
  for (const x of [-3, 3]) {
    const antena = caixa(.3, 5, .3, 0xaab4cc);
    antena.position.set(x, 3.4, -1.6);
    r.add(antena);
  }
  for (let i = 0; i < 5; i++) {
    const led = esfera(.22, i % 2 ? VERDE : AZUL, 2);
    led.position.set(-2.8 + i * 1.4, .2, 2.55);
    r.add(led);
  }
  return r;
}

function telaDoCelular(comResposta, canvas) {
  const ctx = canvas.getContext('2d');
  const L = canvas.width; const A = canvas.height;
  ctx.fillStyle = '#0e1120';
  ctx.fillRect(0, 0, L, A);
  ctx.fillStyle = '#1b2036';
  ctx.fillRect(0, 0, L, 130);
  ctx.fillStyle = '#eef1fa';
  ctx.font = '600 56px "Segoe UI", sans-serif';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.fillText('Chat da loja', L / 2, 66);

  const balao = (texto, y, direita, cor) => {
    const larg = L * .78;
    ctx.font = '500 50px "Segoe UI", sans-serif';
    const palavras = texto.split(' ');
    const linhas = [];
    let linha = '';
    for (const p of palavras) {
      const t = linha ? `${linha} ${p}` : p;
      if (ctx.measureText(t).width > larg - 70 && linha) { linhas.push(linha); linha = p; } else linha = t;
    }
    linhas.push(linha);
    const alt = linhas.length * 64 + 44;
    const x = direita ? L - larg - 34 : 34;
    ctx.fillStyle = cor;
    ctx.beginPath(); ctx.roundRect(x, y, larg, alt, 34); ctx.fill();
    ctx.fillStyle = '#ffffff';
    ctx.textAlign = 'left';
    linhas.forEach((l, i) => ctx.fillText(l, x + 34, y + 54 + i * 64));
    return y + alt + 36;
  };
  const y = balao(PERGUNTA, 170, true, '#c7264a');
  if (comResposta) balao(RESPOSTA, y, false, '#30395c');
}

function criarCelular() {
  const g = new THREE.Group();
  const corpo = new THREE.Mesh(new THREE.BoxGeometry(27, 50, 2.4), new THREE.MeshStandardMaterial({ color: 0x20263a, metalness: .75, roughness: .3 }));
  corpo.position.set(0, 10, -2.2);
  g.add(corpo);
  const canvas = document.createElement('canvas');
  canvas.width = 720; canvas.height = 1350;
  telaDoCelular(false, canvas);
  const textura = new THREE.CanvasTexture(canvas);
  textura.colorSpace = THREE.SRGBColorSpace;
  const tela = new THREE.Mesh(new THREE.PlaneGeometry(24.8, 46.4), new THREE.MeshBasicMaterial({ map: textura, toneMapped: false, fog: false }));
  tela.position.set(0, 10, -.95);
  g.add(tela);
  g.userData.mostrar = (comResposta) => { telaDoCelular(comResposta, canvas); textura.needsUpdate = true; };
  return g;
}

function criarTLS() {
  const g = new THREE.Group();
  const portal = new THREE.Mesh(new THREE.TorusGeometry(12, .55, 12, 96), new THREE.MeshBasicMaterial({ color: new THREE.Color(VERDE).multiplyScalar(1.6) }));
  g.add(portal);
  const titulo = rotulo('TLS', 13, '#9ff5c4');
  titulo.position.set(0, 15.5, 0);
  const antes = placa([{ t: 'Antes: legível', cor: '#aeb6cf', tam: 42 }, { t: PERGUNTA, tam: 50 }], 17);
  antes.position.set(20, 7, -2);
  const depois = placa([{ t: 'Depois: cifrado', cor: '#9ff5c4', tam: 42 }, { t: '7f 3a c9 e1 04 b8 5d 92 a6 1c f0 3e 8b d7 26', tam: 50, fonte: FONTE_CODIGO }], 17);
  depois.position.set(-20, 7, -2);
  g.add(titulo, antes, depois);
  return g;
}

function criarInternet(titulo, legenda) {
  const g = new THREE.Group();
  [[-24, -7, -12], [24, -9, -2], [-20, -8, 16], [22, -7, 20], [0, -14, 32]].forEach((p) => {
    const r = roteador();
    r.position.set(...p);
    r.lookAt(0, r.position.y, 0);
    g.add(r);
  });
  const nome = rotulo(titulo, 24, '#b6e8ff');
  nome.position.set(0, 18, 4);
  const texto = placa([{ t: legenda, tam: 50 }], 22, { resY: 240, centro: true });
  texto.position.set(0, 12, 4);
  g.add(nome, texto);
  return g;
}

function criarServidor() {
  const g = new THREE.Group();
  for (const [x, z] of [[-27, 4], [-17, 12], [17, 12], [27, 4]]) {
    const rack = caixa(9, 34, 9, 0x2c3654);
    rack.position.set(x, 5, z);
    g.add(rack);
    for (let linha = 0; linha < 11; linha++) {
      for (let col = 0; col < 3; col++) {
        const on = (linha * 3 + col + x + z) % 4 !== 0;
        const led = esfera(.2, on ? VERDE : OURO, on ? 1.8 : 1);
        led.position.set(x - 2.4 + col * 2.4, -9 + linha * 3, z - 4.65);
        led.userData.fase = linha * col;
        g.add(led);
      }
    }
  }
  const codigo = placa([
    { t: '@app.post("/chat")', cor: '#ffd479' },
    { t: 'async def chat(pedido: Pedido):' },
    { t: '    trechos = buscar(pedido.texto)' },
    { t: '    return gerar(pedido.texto, trechos)' },
  ], 24, { fonte: FONTE_CODIGO, tam: 46, resY: 330 });
  codigo.position.set(0, 13, 16);
  const nome = rotulo('Servidor Python', 22, '#ffd479');
  nome.position.set(0, 21.5, 16);
  g.add(codigo, nome);
  return g;
}

function criarEmbedding() {
  const g = new THREE.Group();
  const funil = new THREE.Mesh(new THREE.CylinderGeometry(10, 2.8, 15, 40, 1, true),
    new THREE.MeshStandardMaterial({ color: 0x9c6cff, emissive: 0x7040d0, emissiveIntensity: .55, side: THREE.DoubleSide, transparent: true, opacity: .55 }));
  funil.rotation.x = Math.PI / 2;
  funil.position.z = -3;
  g.add(funil);
  const entrada = placa([{ t: 'Texto', cor: '#aeb6cf', tam: 40 }, { t: PERGUNTA, tam: 48 }], 17);
  entrada.position.set(20, 8, -4);
  const saida = placa([{ t: 'Vetor (exemplo)', cor: '#cdb8ff', tam: 40 }, { t: '[0.12, -0.48, 0.91, 0.03, -0.27, ...]', tam: 46, fonte: FONTE_CODIGO }], 17);
  saida.position.set(-20, 8, 4);
  const nome = rotulo('Embeddings', 23, '#cdb8ff');
  nome.position.set(0, 16, 0);
  g.add(entrada, saida, nome);
  return g;
}

function criarVetorial(jogadorAncora) {
  const g = new THREE.Group();
  const quantidade = 420;
  const pontos = new THREE.InstancedMesh(new THREE.SphereGeometry(.34, 10, 8), new THREE.MeshBasicMaterial({ color: 0x8aa0ff }), quantidade);
  const m = new THREE.Matrix4();
  const v = new THREE.Vector3();
  for (let i = 0; i < quantidade; i++) {
    do { v.set(Math.random() - .5, Math.random() - .5, Math.random() - .5).multiplyScalar(90); } while (v.length() < 22 || v.z < -6);
    v.y *= .55; v.y += 10; v.z += 12;
    m.makeTranslation(v.x, v.y, v.z);
    pontos.setMatrixAt(i, m);
  }
  g.add(pontos);

  const nome = rotulo('Banco vetorial', 25, '#c6d2ff');
  nome.position.set(0, 26, 14);
  g.add(nome);

  const achados = [
    { pos: [-15, 7, 11], texto: 'Trocas: até 30 dias, com nota fiscal.' },
    { pos: [15, 8, 10], texto: 'Para trocar, leve o produto a uma das lojas.' },
    { pos: [0, 15, 13], texto: 'Produtos em promoção também podem ser trocados.' },
  ].map(({ pos, texto }) => {
    const ponto = esfera(1.1, OURO, 1.9);
    ponto.position.set(...pos);
    const halo = brilho(9, OURO, .8);
    halo.position.set(...pos);
    const rotuloTrecho = placa([{ t: texto, tam: 54 }], 15.5, { resY: 300, centro: true, borda: '#f2c14e' });
    rotuloTrecho.position.set(pos[0], pos[1] + 5.2, pos[2]);
    const linha = new THREE.Line(
      new THREE.BufferGeometry().setFromPoints([jogadorAncora, new THREE.Vector3(...pos)]),
      new THREE.LineBasicMaterial({ color: OURO, transparent: true, opacity: .9 }));
    g.add(ponto, halo, rotuloTrecho, linha);
    return { ponto, halo, rotuloTrecho, linha };
  });
  g.userData.acender = (t) => achados.forEach((a, i) => {
    const k = suave((t - .6 - i * .5) / .5);
    a.ponto.scale.setScalar(Math.max(k, .001));
    a.halo.material.opacity = .8 * k;
    a.rotuloTrecho.material.opacity = k;
    a.rotuloTrecho.visible = k > .01;
    a.linha.material.opacity = .9 * k;
  });
  return g;
}

function criarRAG() {
  const g = new THREE.Group();
  const secoes = [
    { y: 22.5, x: -32, linhas: [{ t: 'Instruções', cor: '#ff9fb2', tam: 44 }, { t: 'Responda usando os documentos da loja.', tam: 44 }] },
    { y: 15, x: 32, linhas: [{ t: 'Trechos encontrados', cor: '#f2c14e', tam: 44 }, { t: 'Trocas: até 30 dias, com nota fiscal. Para trocar, leve o produto a uma das lojas.', tam: 40 }] },
    { y: 7.5, x: -32, linhas: [{ t: 'Pergunta', cor: '#9ff5c4', tam: 44 }, { t: PERGUNTA, tam: 44 }] },
  ].map((s) => {
    const p = placa(s.linhas, 28, { resX: 1024, resY: 250 });
    g.add(p);
    return { ...s, p };
  });
  const nome = rotulo('Prompt', 13, '#ffffff');
  nome.position.set(0, 29, 14);
  g.add(nome);
  g.userData.montar = (t) => secoes.forEach((s, i) => {
    const k = suave((t - .3 - i * 1.4) / .9);
    s.p.position.set(s.x * (1 - k), s.y, 14);
    s.p.material.opacity = k;
    s.p.visible = k > .01;
  });
  return g;
}

function criarLLM() {
  const g = new THREE.Group();
  const chip = caixa(56, 3, 44, 0x12182a, COR, .12);
  chip.position.set(0, -6, 14);
  g.add(chip);
  for (let i = 0; i < 18; i++) {
    for (const lado of [-1, 1]) {
      const pino = caixa(1.1, .7, 3, OURO, OURO, .35);
      pino.position.set(-25.5 + i * 3, -6, 14 + lado * 23.4);
      g.add(pino);
    }
  }
  const camadas = [5, 7, 7, 5];
  const nos = [];
  const segmentos = [];
  camadas.forEach((n, c) => {
    for (let i = 0; i < n; i++) {
      const p = new THREE.Vector3(-21 + c * 14, 7 + (i - (n - 1) / 2) * 2.6, 18);
      const no = esfera(.8, COR, 1.4);
      no.position.copy(p);
      no.userData.fase = c * 1.4 + i * .6;
      g.add(no);
      nos.push(no);
      if (c > 0) {
        const anterior = nos.filter((x) => Math.abs(x.position.x - (p.x - 14)) < .01);
        for (const a of anterior) segmentos.push(a.position.clone(), p.clone());
      }
    }
  });
  g.add(new THREE.LineSegments(new THREE.BufferGeometry().setFromPoints(segmentos),
    new THREE.LineBasicMaterial({ color: COR, transparent: true, opacity: .22 })));

  const nome = rotulo('Modelo de linguagem', 27, '#ffd2da');
  nome.position.set(0, 32, 14);
  const saida = placa([{ t: 'Cada pedaço é um token', cor: '#ffb3c1', tam: 42 }], 33, { resY: 270 });
  saida.position.set(0, 24, 14);
  g.add(nome, saida);
  let mostrados = -1;
  g.userData.gerar = (t) => {
    nos.forEach((n) => n.material.color.setHex(COR).multiplyScalar(1 + 1.8 * Math.max(0, Math.sin(t * 4 - n.userData.fase))));
    const n = Math.min(TOKENS.length, Math.floor(Math.max(t - .8, 0) / .42));
    if (n !== mostrados) {
      mostrados = n;
      saida.userData.redesenhar([
        { t: 'Cada pedaço é um token', cor: '#ffb3c1', tam: 40 },
        { t: TOKENS.slice(0, n).join(' | ') || ' ', tam: 44 },
      ]);
    }
  };
  return g;
}

function criarSQL() {
  const g = new THREE.Group();
  for (let i = 0; i < 3; i++) {
    const disco = new THREE.Mesh(new THREE.CylinderGeometry(7, 7, 4.2, 40),
      new THREE.MeshStandardMaterial({ color: 0x24406b, metalness: .5, roughness: .35, emissive: AZUL, emissiveIntensity: .16 }));
    disco.position.set(-16, 2 + i * 5.2, 10);
    g.add(disco);
  }
  const nome = rotulo('Banco de dados', 22, '#b6e8ff');
  nome.position.set(0, 23, 10);
  const tabela = placa([
    { t: 'conversas', cor: '#b6e8ff', tam: 40, peso: 700 },
    { t: `cliente: ${PERGUNTA}`, tam: 38 },
    { t: `chatbot: ${RESPOSTA}`, tam: 38 },
  ], 29, { resY: 400 });
  tabela.position.set(10, 11, 10);
  g.add(nome, tabela);
  return g;
}

export function criarMundoChatbot(cena, def) {
  cena.background = new THREE.Color(0x05040c);
  cena.fog = new THREE.FogExp2(0x07040c, .0026);
  cena.add(ceuInterior(COR));
  cena.add(estrelas(700, 900, 2));
  cena.add(new THREE.HemisphereLight(0xcfd8ff, 0x201018, 1.3));
  const sol = new THREE.DirectionalLight(0xffffff, 1.7);
  sol.position.set(.4, 1, .3);
  cena.add(sol);
  const chao = new THREE.GridHelper(1700, 110, 0x7a2a42, 0x2e1524);
  chao.position.y = -48;
  chao.material.transparent = true;
  chao.material.opacity = .55;
  cena.add(chao);

  // Um anel fechado: a viagem termina no mesmo celular em que começou.
  const n = def.estacoes.length - 1;
  const R = 245;
  const alturas = [0, 7, -5, 9, 2, 10, -3, 11, 3, -4];
  const pontos = Array.from({ length: n }, (_, i) => {
    const a = i / n * Math.PI * 2;
    return new THREE.Vector3(Math.cos(a) * R, alturas[i], Math.sin(a) * R);
  });
  const curva = new THREE.CatmullRomCurve3(pontos, true, 'centripetal');
  curva.arcLengthDivisions = 1500;

  const amostras = 3000;
  const posicoesS = pontos.map((p) => {
    let melhor = 0; let menor = Infinity;
    for (let i = 0; i <= amostras; i++) {
      const d = curva.getPointAt(i / amostras).distanceToSquared(p);
      if (d < menor) { menor = d; melhor = i / amostras; }
    }
    return melhor;
  });
  posicoesS[0] = 0;
  posicoesS.push(1);

  const ancorar = (objeto, s) => {
    const pos = curva.getPointAt(s % 1);
    objeto.position.copy(pos);
    objeto.lookAt(pos.clone().add(curva.getTangentAt(s % 1)));
    cena.add(objeto);
    return objeto;
  };

  // O trilho de luz, com pulsos de dados correndo por ele.
  cena.add(new THREE.Mesh(new THREE.TubeGeometry(curva, 900, .09, 6, true),
    new THREE.MeshBasicMaterial({ color: new THREE.Color(COR).multiplyScalar(.8) })));
  const qtdPulsos = 46;
  const pulsos = new THREE.InstancedMesh(new THREE.SphereGeometry(.3, 8, 6), new THREE.MeshBasicMaterial({ color: new THREE.Color(0xffffff).multiplyScalar(1.5) }), qtdPulsos);
  pulsos.frustumCulled = false;
  cena.add(pulsos);

  // Túneis de fibra nos dois trechos de internet, com pacotes passando.
  const trechos = [
    [posicoesS[1] + .015, posicoesS[2] - .035], [posicoesS[2] + .035, posicoesS[3] - .025],
    [posicoesS[8] + .025, posicoesS[9] - .035], [posicoesS[9] + .035, 1 - .018],
  ];
  for (const [a, b] of trechos) {
    const comprimento = (b - a) * curva.getLength();
    const aneis = Math.floor(comprimento / 13);
    for (let i = 0; i <= aneis; i++) {
      const anel = new THREE.Mesh(new THREE.TorusGeometry(10, .16, 8, 48), new THREE.MeshBasicMaterial({ color: new THREE.Color(AZUL).multiplyScalar(i % 4 === 0 ? 1.5 : .55) }));
      ancorar(anel, a + (b - a) * i / aneis);
    }
  }
  const qtdPacotes = 90;
  const pacotes = new THREE.InstancedMesh(new THREE.BoxGeometry(.7, .7, .7), new THREE.MeshBasicMaterial({ color: new THREE.Color(AZUL).multiplyScalar(1.5) }), qtdPacotes);
  pacotes.frustumCulled = false;
  cena.add(pacotes);
  const dadosPacotes = Array.from({ length: qtdPacotes }, (_, i) => ({
    trecho: i % trechos.length, f: Math.random(), vel: .05 + Math.random() * .07,
    ax: (Math.random() - .5) * 13, ay: (Math.random() - .5) * 13,
  }));

  const celular = ancorar(criarCelular(), 0);
  ancorar(criarTLS(), posicoesS[1]);
  ancorar(criarInternet('Internet', 'Roteadores encaminham cada pacote'), posicoesS[2]);
  const servidor = ancorar(criarServidor(), posicoesS[3]);
  ancorar(criarEmbedding(), posicoesS[4]);
  const qVetorial = new THREE.Vector3(0, 0, 0);
  const vetorial = ancorar(criarVetorial(qVetorial), posicoesS[5]);
  const rag = ancorar(criarRAG(), posicoesS[6]);
  const llm = ancorar(criarLLM(), posicoesS[7]);
  ancorar(criarSQL(), posicoesS[8]);
  ancorar(criarInternet('Volta pela internet', 'Os tokens chegam aos poucos'), posicoesS[9]);

  const jogador = criarJogador();
  cena.add(jogador.grupo);

  // A vista é [lado, altura, frente] em relação à estação. O olhar usa as mesmas direções.
  const cenas = [
    { vista: [0, 2, 68], olhar: [0, 8, 0], aoChegar: () => { celular.userData.mostrar(false); jogador.escrever(null); } },
    { vista: [5, 2, -38], olhar: [0, 7, 0], aoChegar: () => jogador.escrever(null) },
    { vista: [9, 2, -36], olhar: [0, 7, 4], aoChegar: () => jogador.escrever(null) },
    { vista: [0, 2, -27], olhar: [0, 9, 16], aoChegar: () => jogador.escrever(null) },
    { vista: [4, 2, -36], olhar: [0, 6, 0], aoChegar: () => jogador.escrever(null) },
    { vista: [0, 2, -28], olhar: [0, 11, 12], aoChegar: () => jogador.escrever(null) },
    { vista: [0, 2, -26], olhar: [0, 13, 14], aoChegar: () => jogador.escrever(null) },
    { vista: [0, 2, -34], olhar: [0, 13, 12], aoChegar: () => jogador.escrever(null) },
    { vista: [4, 2, -31], olhar: [0, 9, 10], aoChegar: () => jogador.escrever(null) },
    { vista: [9, 2, -36], olhar: [0, 7, 4], aoChegar: () => jogador.escrever(null) },
    { vista: [0, 2, 68], olhar: [0, 8, 0], aoChegar: () => { celular.userData.mostrar(true); jogador.escrever(null); } },
  ];

  const estacoes = cenas.map((c, i) => ({ ...c, s: posicoesS[i] }));
  const matriz = new THREE.Matrix4();
  const lado = new THREE.Vector3();
  const cima = new THREE.Vector3(0, 1, 0);

  return {
    curva, estacoes, jogador,
    atualizar(dt, t, jornada) {
      for (let i = 0; i < qtdPulsos; i++) {
        const p = curva.getPointAt((i / qtdPulsos + t * .012) % 1);
        matriz.makeTranslation(p.x, p.y, p.z);
        pulsos.setMatrixAt(i, matriz);
      }
      pulsos.instanceMatrix.needsUpdate = true;

      for (let i = 0; i < qtdPacotes; i++) {
        const d = dadosPacotes[i];
        const [a, b] = trechos[d.trecho];
        d.f = (d.f + d.vel * dt) % 1;
        const u = a + (b - a) * d.f;
        const p = curva.getPointAt(u);
        lado.crossVectors(cima, curva.getTangentAt(u)).normalize();
        matriz.makeTranslation(p.x + lado.x * d.ax, p.y + d.ay, p.z + lado.z * d.ax);
        pacotes.setMatrixAt(i, matriz);
      }
      pacotes.instanceMatrix.needsUpdate = true;

      servidor.children.forEach((c) => {
        if (c.userData.fase !== undefined) c.visible = Math.sin(t * 3 + c.userData.fase) > -.6;
      });

      // Cenas que acontecem enquanto você está parado nelas. Longe delas, voltam ao início.
      const naEstacao = (i) => (jornada.indice === i ? jornada.tempoNaEstacao : 0);
      vetorial.userData.acender(naEstacao(5));
      rag.userData.montar(naEstacao(6));
      llm.userData.gerar(jornada.indice === 7 ? jornada.tempoNaEstacao : (jornada.indice > 7 ? 99 : 0));
    },
  };
}

