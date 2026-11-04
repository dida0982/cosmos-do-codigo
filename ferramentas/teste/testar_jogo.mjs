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
      await pagina.goto(`${url}?jornada=14&estacao=${i}`);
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
    await ateQue((e) => e.estado === 'jornada');
    conferir(true, 'Enter perto do planeta entra na jornada');
    await espera(1500);
    await foto('04_dentro_estacao_0');

    // Segurar a seta: precisa parar em cada estação, na ordem, e exigir soltar a tecla.
    let ordemOk = true;
    for (let i = 1; i <= 10; i++) {
      await pagina.keyboard.down('ArrowRight');
      if (i === 2) { await espera(1200); await foto('05_viajando'); }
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
    await foto('06_resposta_na_tela');

    await pagina.keyboard.down('ArrowRight');
    await ateQue((x) => x.estado === 'cosmos', 30000);
    await pagina.keyboard.up('ArrowRight');
    await espera(1500);
    const fim = await estado();
    conferir(fim.concluidos.includes(14), 'ao sair, o planeta IA fica marcado como concluído');
    conferir(fim.alvo === 'Python', `o próximo destino é Python (agora: ${fim.alvo})`);
    await foto('07_de_volta_ao_cosmos');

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
