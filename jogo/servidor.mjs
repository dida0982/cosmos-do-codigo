// Servidor local mínimo. Atende só este computador (127.0.0.1) e só arquivos desta pasta do projeto.
import { createReadStream, existsSync, statSync } from 'node:fs';
import { createServer } from 'node:http';
import { extname, join, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const RAIZ = resolve(fileURLToPath(new URL('..', import.meta.url)));
export const PORTA_PADRAO = 8321;
const TIPOS = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.mp3': 'audio/mpeg',
  '.png': 'image/png',
};

export function iniciar(porta = PORTA_PADRAO) {
  const servidor = createServer((pedido, resposta) => {
    const caminho = decodeURIComponent(new URL(pedido.url, 'http://local').pathname);
    let arquivo = resolve(join(RAIZ, caminho));
    if (arquivo !== RAIZ && !arquivo.startsWith(RAIZ + sep)) {
      resposta.writeHead(403).end();
      return;
    }
    if (existsSync(arquivo) && statSync(arquivo).isDirectory()) arquivo = join(arquivo, 'index.html');
    if (!existsSync(arquivo)) {
      resposta.writeHead(404).end('Não encontrado');
      return;
    }
    resposta.writeHead(200, { 'Content-Type': TIPOS[extname(arquivo)] ?? 'application/octet-stream' });
    createReadStream(arquivo).pipe(resposta);
  });
  return new Promise((pronto) => servidor.listen(porta, '127.0.0.1', () => pronto(servidor)));
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  await iniciar();
  console.log(`Cosmos do Código: http://127.0.0.1:${PORTA_PADRAO}/jogo/`);
  console.log('Deixe esta janela aberta enquanto joga. Para encerrar, feche-a.');
}
