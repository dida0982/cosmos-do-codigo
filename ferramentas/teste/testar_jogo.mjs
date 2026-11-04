// Joga de verdade, com teclas reais no Chrome: decola, entra no planeta, percorre a jornada e sai.
// Uso, de dentro de ferramentas/teste: node testar_jogo.mjs <pasta para as capturas> [--so-estacoes]
import { mkdirSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { chromium } from 'playwright-core';
import { iniciar } from '../../jogo/servidor.mjs';

const pasta = resolve(process.argv[2] ?? 'capturas');
const soEstacoes = process.argv.includes('--so-estacoes');
mkdirSync(pasta, { recursive: true });
const PORTA = 8399;
const servidor = await iniciar(PORTA);

const navegador = await chromium.launch({
  executablePath: 'C:/Program Files/Google/Chrome/Application/chrome.exe',
  headless: true,
  args: ['--use-angle=d3d11', '--enable-gpu', '--ignore-gpu-blocklist', '--autoplay-policy=no-user-gesture-required'],
});
const pagina = await navegador.newPage({ viewport: { width: 1280, height: 720 } });
const erros = [];
pagina.on('pageerror', (e) => erros.push(`pageerror: ${e.message}`));
pagina.on('console', (m) => { if (m.type() === 'error') erros.push(`console: ${m.text()}`); });
pagina.on('requestfailed', (r) => erros.push(`falhou: ${r.url()}`));
pagina.on('response', (r) => { if (r.status() >= 400) erros.push(`${r.status()}: ${r.url()}`); });

const estado = () => pagina.evaluate(() => window.__cosmos?.estado());
const foto = (nome) => pagina.screenshot({ path: join(pasta, `${nome}.png`) });
const espera = (ms) => pagina.waitForTimeout(ms);
const ateQue = async (cond, limite = 60000) => {
  const fim = Date.now() + limite;
  for (;;) {
    const e = await estado();
    if (e && cond(e)) return e;
    if (Date.now() > fim) throw new Error(`tempo esgotado. Estado: ${JSON.stringify(e)}`);
    await espera(100);
  }
};
const url = `http://127.0.0.1:${PORTA}/jogo/`;

let falhou = false;
const conferir = (ok, texto) => { console.log(`${ok ? 'ok   ' : 'FALHA'} ${texto}`); if (!ok) falhou = true; };

try {
  if (soEstacoes) {
    for (let i = 0; i <= 10; i++) {
      await pagina.goto(`${url}?jornada=ia-chatbot&estacao=${i}`);
      await ateQue((e) => e.estado === 'jornada');
      await espera(i === 7 ? 7000 : i === 6 ? 5500 : i === 5 ? 3000 : 1500);
      await foto(`estacao_${String(i).padStart(2, '0')}`);
    }
  } else {
    await pagina.goto(url);
    await ateQue((e) => e.estado === 'abertura');
    await espera(1500);
    await foto('01_abertura');
    await pagina.keyboard.press('Enter');
    await ateQue((e) => e.estado === 'cosmos');
    await espera(1200);
    await foto('02_cosmos');

    // A música precisa estar soando de verdade, e sem saturar.
    let maiorNivel = 0;
    for (let i = 0; i < 40; i++) { maiorNivel = Math.max(maiorNivel, (await estado()).musica.nivel); await espera(100); }
    conferir((await estado()).musica.tocando && maiorNivel > .01, `a música toca no espaço (nível máximo ${maiorNivel.toFixed(3)})`);
    conferir(maiorNivel < .98, 'a música não satura');
    await pagina.keyboard.press('KeyM');
    await espera(2500);
    const semSom = await estado();
    conferir(!semSom.musica.tocando && semSom.musica.nivel < .02, `M desliga a música (nível ${semSom.musica.nivel.toFixed(3)})`);
    await pagina.keyboard.press('KeyM');
    await espera(300);

    // Pilotar: acelerar, virar e usar o botão de apontar para o destino.
    const antes = (await estado()).distancia;
    await pagina.keyboard.down('KeyF');
    await espera(1000);
    await pagina.keyboard.up('KeyF');
    await pagina.keyboard.down('ArrowUp');
    const pertoIA = await ateQue((e) => e.perto === 'Inteligência Artificial', 30000).catch(() => null);
    await pagina.keyboard.up('ArrowUp');
    conferir(pertoIA !== null, `pilotando, a nave chega perto do planeta IA (distância inicial ${antes.toFixed(0)})`);
    await espera(300);
    await foto('03_perto_do_planeta');

    await pagina.keyboard.press('Enter');
    await ateQue((e) => e.estado === 'superficie');
    conferir(true, 'Enter perto do planeta pousa na superfície');
    conferir(!(await estado()).musica.tocando, 'a música para ao pousar');
    await espera(1200);
    await foto('04_superficie');

    // Andar a pé até o portal do tema pronto.
    conferir((await estado()).alvoSuperficie === 'chatbot', 'o primeiro destino a pé é o tema pronto');
    await pagina.keyboard.down('KeyF');
    await espera(700);
    await pagina.keyboard.up('KeyF');
    await pagina.keyboard.down('ArrowUp');
    await espera(1500);
    await foto('05_andando');
    const noPortal = await ateQue((e) => e.pertoSuperficie === 'chatbot', 30000).catch(() => null);
    await pagina.keyboard.up('ArrowUp');
    conferir(noPortal !== null, 'andando, o personagem chega ao portal do chatbot');
    await espera(500);
    await foto('06_no_portal');
    await pagina.keyboard.press('Enter');
    await ateQue((e) => e.estado === 'jornada');
    conferir(true, 'Enter no portal abre o tema');
    await espera(1500);
    await foto('07_dentro_do_tema');

    // Segurar a seta: precisa parar em cada estação, na ordem, e exigir soltar a tecla.
    let ordemOk = true;
    for (let i = 1; i <= 10; i++) {
      await pagina.keyboard.down('ArrowRight');
      if (i === 2) { await espera(1200); await foto('08_viajando'); }
      const e = await ateQue((x) => x.indice === i, 90000);
      ordemOk = ordemOk && e.indice === i;
      await espera(400);
      const parado = await estado();
      if (parado.indice !== i || parado.v !== 0) { ordemOk = false; console.log('não parou', parado); }
      await pagina.keyboard.up('ArrowRight');
      await espera(200);
    }
    conferir(ordemOk, 'segurar a seta passa pelas 11 estações, na ordem, e para em cada uma');

    await pagina.keyboard.down('ArrowLeft');
    await ateQue((x) => x.indice === 9, 30000);
    await pagina.keyboard.up('ArrowLeft');
    await espera(200);
    conferir((await estado()).indice === 9, 'a seta para a esquerda volta uma estação');
    await pagina.keyboard.down('ArrowRight');
    await ateQue((x) => x.indice === 10, 30000);
    await pagina.keyboard.up('ArrowRight');
    await espera(1500);
    await foto('09_resposta_na_tela');

    await pagina.keyboard.down('ArrowRight');
    await ateQue((x) => x.estado === 'superficie', 30000);
    await pagina.keyboard.up('ArrowRight');
    await espera(1200);
    let e2 = await estado();
    conferir(e2.temasFeitos.includes('14:chatbot'), 'ao terminar, o tema fica concluído e você volta à superfície');
    await foto('10_de_volta_a_superficie');

    // Um tema ainda não construído mostra aviso e não abre.
    conferir(e2.alvoSuperficie === 'nave', 'sem outros temas prontos, o destino passa a ser a nave');
    await pagina.keyboard.press('Tab');
    conferir((await estado()).alvoSuperficie === 'chatbot', 'Tab troca o destino');
    await pagina.keyboard.press('Tab');
    conferir((await estado()).alvoSuperficie === 'rede-neural', 'Tab chega a um tema em breve');
    await pagina.keyboard.down('KeyF');
    await espera(800);
    await pagina.keyboard.up('KeyF');
    await pagina.keyboard.down('ArrowUp');
    await pagina.keyboard.down('ShiftLeft');
    const noEmBreve = await ateQue((e) => e.pertoSuperficie === 'rede-neural', 40000).catch(() => null);
    await pagina.keyboard.up('ShiftLeft');
    await pagina.keyboard.up('ArrowUp');
    conferir(noEmBreve !== null, 'o personagem chega ao portal de um tema em breve');
    await espera(600);
    await foto('11_tema_em_breve');
    await pagina.keyboard.press('Enter');
    await espera(800);
    e2 = await estado();
    conferir(e2.estado === 'superficie' && /construído/.test(e2.aviso ?? ''), 'um tema em breve avisa e não abre');

    // Voltar a pé até a nave e decolar.
    for (let i = 0; i < 6 && (await estado()).alvoSuperficie !== 'nave'; i++) await pagina.keyboard.press('Tab');
    await pagina.keyboard.down('KeyF');
    await espera(800);
    await pagina.keyboard.up('KeyF');
    await pagina.keyboard.down('ArrowUp');
    await pagina.keyboard.down('ShiftLeft');
    const naNave = await ateQue((e) => e.pertoSuperficie === 'nave', 40000).catch(() => null);
    await pagina.keyboard.up('ShiftLeft');
    await pagina.keyboard.up('ArrowUp');
    conferir(naNave !== null, 'o personagem volta a pé até a nave');
    await pagina.keyboard.press('Enter');
    await ateQue((x) => x.estado === 'cosmos', 15000);
    await espera(1500);
    const fim = await estado();
    conferir(fim.concluidos.includes(14), 'com todos os temas prontos feitos, o planeta conta como concluído');
    conferir(fim.alvo === 'Python', `o próximo destino é Python (agora: ${fim.alvo})`);
    conferir(fim.musica.tocando, 'a música volta ao decolar');
    await foto('12_de_volta_ao_cosmos');

    await pagina.reload();
    await ateQue((e) => e.estado === 'abertura');
    conferir((await estado()).concluidos.includes(14), 'o progresso continua salvo depois de recarregar');
  }
} catch (e) {
  conferir(false, e.message);
  await foto('erro').catch(() => {});
}
conferir(erros.length === 0, `sem erros no navegador${erros.length ? `:\n  ${erros.join('\n  ')}` : ''}`);
const gpu = await pagina.evaluate(() => {
  const g = document.createElement('canvas').getContext('webgl2');
  const i = g?.getExtension('WEBGL_debug_renderer_info');
  return i ? g.getParameter(i.UNMASKED_RENDERER_WEBGL) : 'desconhecida';
}).catch(() => 'desconhecida');
console.log(`GPU usada no teste: ${gpu}`);
await navegador.close();
servidor.close();
process.exit(falhou ? 1 : 0);
