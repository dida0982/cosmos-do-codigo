// Música do espaço: composição original do projeto, sintetizada ao vivo, sem arquivos de áudio.
// O estilo lembra jogos antigos e calmos, mas a melodia não vem de nenhum jogo existente.

const BPM = 66;
const OITAVA = 60 / BPM / 2; // Duração de uma colcheia, em segundos.
const VOLUME = .9;
const COLCHEIAS_POR_COMPASSO = 8;

const frequencia = (midi) => 440 * 2 ** ((midi - 69) / 12);

// Um acorde por compasso, em notas MIDI: fundamental, terça, quinta e sétima.
const F = [53, 57, 60, 64];
const C = [48, 55, 60, 64];
const Dm = [50, 57, 60, 65];
const G = [55, 59, 62, 65];
const Am = [45, 57, 60, 64];
const Em = [52, 55, 59, 62];
const ACORDES = [F, C, Dm, G, F, Am, Dm, G, Am, Em, F, C, Dm, Am, F, G];

// Melodia: [colcheia em que começa, nota MIDI, duração em colcheias].
const MELODIA = [
  [0, 81, 3], [3, 79, 1], [4, 76, 4],
  [8, 79, 2], [10, 76, 2], [12, 74, 4],
  [16, 77, 3], [19, 76, 1], [20, 74, 2], [22, 69, 2],
  [24, 71, 2], [26, 74, 2], [28, 79, 4],
  [32, 81, 2], [34, 84, 2], [36, 81, 2], [38, 79, 2],
  [40, 76, 4], [44, 79, 2], [46, 76, 2],
  [48, 74, 3], [51, 72, 1], [52, 69, 4],
  [56, 71, 4], [60, 74, 4],
  [64, 72, 3], [67, 76, 1], [68, 81, 4],
  [72, 79, 3], [75, 76, 1], [76, 71, 4],
  [80, 72, 2], [82, 77, 2], [84, 81, 2], [86, 84, 2],
  [88, 79, 6], [94, 76, 2],
  [96, 77, 2], [98, 76, 2], [100, 74, 4],
  [104, 72, 2], [106, 76, 2], [108, 69, 4],
  [112, 69, 2], [114, 72, 2], [116, 77, 4],
  [120, 74, 4], [124, 71, 2], [126, 74, 2],
];
const TOTAL_COLCHEIAS = ACORDES.length * COLCHEIAS_POR_COMPASSO;
const ARPEJO = [0, 2, 1, 3, 2, 1, 3, 2];

export class Musica {
  constructor() {
    this.ctx = null;
    this.tocando = false;
    this.proxima = 0; // Próxima colcheia a agendar.
    this.tempoDaProxima = 0;
  }

  iniciarContexto() {
    if (this.ctx) return;
    this.ctx = new AudioContext();
    this.mestre = this.ctx.createGain();
    this.mestre.gain.value = 0;
    this.analisador = this.ctx.createAnalyser();
    this.analisador.fftSize = 2048;
    this.mestre.connect(this.analisador);
    this.analisador.connect(this.ctx.destination);

    // Eco suave, que dá a sensação de espaço aberto.
    this.eco = this.ctx.createDelay(2);
    this.eco.delayTime.value = OITAVA * 3;
    const retorno = this.ctx.createGain();
    retorno.gain.value = .34;
    this.eco.connect(retorno);
    retorno.connect(this.eco);
    const saidaEco = this.ctx.createGain();
    saidaEco.gain.value = .5;
    this.eco.connect(saidaEco);
    saidaEco.connect(this.mestre);
  }

  nota({ midi, inicio, duracao, tipo, volume, filtro = 6000, comEco = false, vibrato = false }) {
    const { ctx } = this;
    const osc = ctx.createOscillator();
    osc.type = tipo;
    osc.frequency.value = frequencia(midi);
    const envelope = ctx.createGain();
    const ataque = Math.min(.03, duracao / 3);
    const fim = inicio + duracao;
    envelope.gain.setValueAtTime(0, inicio);
    envelope.gain.linearRampToValueAtTime(volume, inicio + ataque);
    envelope.gain.setTargetAtTime(volume * .55, inicio + ataque, duracao * .35);
    envelope.gain.setTargetAtTime(0, fim, .12);
    const passaBaixa = ctx.createBiquadFilter();
    passaBaixa.type = 'lowpass';
    passaBaixa.frequency.value = filtro;
    osc.connect(passaBaixa);
    passaBaixa.connect(envelope);
    envelope.connect(this.mestre);
    if (comEco) envelope.connect(this.eco);
    const parada = fim + .8;
    if (vibrato && duracao > OITAVA * 1.5) {
      const lfo = ctx.createOscillator();
      lfo.frequency.value = 5;
      const prof = ctx.createGain();
      prof.gain.setValueAtTime(0, inicio + duracao * .45);
      prof.gain.linearRampToValueAtTime(4, inicio + duracao * .8);
      lfo.connect(prof);
      prof.connect(osc.detune);
      lfo.start(inicio);
      lfo.stop(parada);
    }
    osc.start(inicio);
    osc.stop(parada);
  }

  agendarColcheia(n, t) {
    const posicao = n % TOTAL_COLCHEIAS;
    const compasso = Math.floor(posicao / COLCHEIAS_POR_COMPASSO);
    const dentro = posicao % COLCHEIAS_POR_COMPASSO;
    const acorde = ACORDES[compasso];
    if (dentro === 0) {
      this.nota({ midi: acorde[0] - 12, inicio: t, duracao: OITAVA * 7, tipo: 'triangle', volume: .17, filtro: 700 });
      for (const m of acorde.slice(1)) {
        this.nota({ midi: m, inicio: t, duracao: OITAVA * 7.5, tipo: 'sine', volume: .028, filtro: 1500 });
      }
    }
    const indice = ARPEJO[dentro];
    this.nota({ midi: acorde[indice] + 12, inicio: t, duracao: OITAVA * 1.2, tipo: 'triangle', volume: .05, filtro: 2400, comEco: true });
    for (const [inicio, midi, duracao] of MELODIA) {
      if (inicio === posicao) {
        this.nota({ midi, inicio: t, duracao: duracao * OITAVA, tipo: 'square', volume: .038, filtro: 1900, comEco: true, vibrato: true });
      }
    }
  }

  agendar() {
    // Agenda com folga, para a música não falhar se a aba perder o foco.
    while (this.tempoDaProxima < this.ctx.currentTime + 1.6) {
      this.agendarColcheia(this.proxima, this.tempoDaProxima);
      this.proxima += 1;
      this.tempoDaProxima += OITAVA;
    }
  }

  tocar() {
    this.iniciarContexto();
    if (this.tocando) return;
    this.tocando = true;
    this.ctx.resume();
    clearTimeout(this.desligar);
    if (!this.relogio) {
      this.tempoDaProxima = this.ctx.currentTime + .15;
      this.agendar();
      this.relogio = setInterval(() => this.agendar(), 250);
    }
    const g = this.mestre.gain;
    g.cancelScheduledValues(this.ctx.currentTime);
    g.setTargetAtTime(VOLUME, this.ctx.currentTime, .9);
  }

  parar() {
    if (!this.tocando) return;
    this.tocando = false;
    const g = this.mestre.gain;
    g.cancelScheduledValues(this.ctx.currentTime);
    g.setTargetAtTime(0, this.ctx.currentTime, .35);
    // Mantém a posição na música: ao voltar para o espaço, ela continua de onde parou.
    this.desligar = setTimeout(() => {
      clearInterval(this.relogio);
      this.relogio = null;
    }, 2500);
  }

  /** Maior amplitude atual da saída, de 0 a 1. Serve para o teste automático. */
  nivel() {
    if (!this.analisador) return 0;
    const dados = new Float32Array(this.analisador.fftSize);
    this.analisador.getFloatTimeDomainData(dados);
    return dados.reduce((maior, v) => Math.max(maior, Math.abs(v)), 0);
  }
}
