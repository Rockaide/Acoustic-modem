# Modem acústico — Trabalho prático final

**UFSM00050 Comunicação de Dados — 2026/2** · Prof. Carlos Henrique Barriquello
**Equipe:** Vinícius Rocca e Filipe Eismann

Modem BPSK que transmite texto de um computador para outro pelo ar (alto-falante →
microfone), construído a partir do código-base da disciplina, com:

- **detecção de erros** — CRC-16, polinômio `z^16 + z^15 + z^2 + 1`;
- **correção de erros** — código de Hamming (7,4), que corrige 1 erro por palavra de 7 bits;
- **multiplexação** — TDM síncrono de 2 fluxos em *slots* de 7 bits (técnica escolhida pela
  equipe); FDM em duas portadoras disponível como comparação.

Ordem das operações em cada fluxo:

```
TX:  texto -> [tamanho | dados] -> CRC-16 -> Hamming (7,4) -> MUX (TDM ou FDM) -> modulador BPSK -> alto-falante
RX:  microfone -> demodulador -> DEMUX -> Hamming (corrige) -> CRC-16 (aceita ou rejeita) -> texto
```

---

## 1. Dependências

| Ambiente | Versão testada | Pacotes / toolboxes necessários |
|---|---|---|
| **GNU Octave** | 11.3 | `signal` (filtros, `xcorr`, `pwelch`, `upsample`) e `communications` (carregado pelo `rx.m`) |
| **MATLAB** | — | Signal Processing Toolbox e Communications Toolbox (`comm.CRCGenerator`/`comm.CRCDetector`) |

Instalação dos pacotes no Octave (uma vez só):

```matlab
pkg install -forge signal
pkg install -forge communications
```

Os scripts carregam os pacotes sozinhos (`pkg load`) e detectam automaticamente se estão no
Octave ou no MATLAB; o mesmo código roda nos dois.

**Hardware** (só para o teste acústico): placa de som com alto-falante no computador
transmissor e microfone no receptor. Pode ser o mesmo computador, em duas sessões do
Octave/MATLAB. Para conferir o áudio, `testes/teste_play.m` toca um som e
`testes/teste_rec.m` grava 10 s do microfone.

---

## 2. Pontos de entrada

Abra o Octave ou o MATLAB **na pasta deste código** (onde está este README).

| Ponto de entrada | Papel | Chamadas |
|---|---|---|
| **`tx.m`** | **Transmissor** — gera o sinal e toca na placa de som | `tx` · `tx('FDM')` · `tx('TDM', 0)` |
| **`rx.m`** | **Receptor** — grava do microfone, decodifica e compara com o esperado | `rx` · `rx('FDM')` · `rx('TDM', 'arquivo.wav')` |
| `teste.m` | Simulação sem canal: o sinal do transmissor vai direto ao receptor | `teste` |

- O argumento opcional `MODO` é `'TDM'` (padrão) ou `'FDM'` e **tem que ser o mesmo nos dois lados**.
- `tx('TDM', 0)` só gera os arquivos (sinal, gráfico), sem tocar o som.
- `rx('TDM', 'arquivo.wav')` decodifica um áudio já gravado em vez de usar o microfone.

As funções internas chamadas por eles são `transmissor.m` e `receptor_2.m` (multiplexação),
`modulador.m` e `demodulador.m` (modem BPSK) e `codifica_fluxo.m` e `decodifica_fluxo.m`
(CRC + Hamming de cada fluxo).

---

## 3. Instruções de execução

### 3.1 Transmissão acústica (teste principal)

1. No computador **receptor**, rode `rx` (ou `rx('FDM')`). Ele grava janelas de 6 s até
   detectar sinal.
2. Logo em seguida, no computador **transmissor**, rode `tx` (ou `tx('FDM')`). O quadro TDM
   dura cerca de 3,1 s; o FDM, 2,1 s.
3. O receptor mostra, para cada fluxo, a tabela de bits por palavra de Hamming e um resumo:
   texto antes e depois da correção, erros do canal, bits corrigidos, erros restantes e o
   resultado do CRC (`OK` ou `REJEITADO`).

Pelo terminal, sem abrir a interface:

```
octave --no-gui --eval "rx('TDM')"          matlab -batch "rx('TDM')"
octave --no-gui --eval "tx('TDM')"          matlab -batch "tx('TDM')"
```

### 3.2 Simulação, sem canal acústico

```matlab
teste                 % TDM ou FDM, conforme MODO em parametros.m
```

### 3.3 Repetir a decodificação de uma gravação

```matlab
rx('TDM', 'Resultados/rx_TDM_2026-12-04_15-00-41/sinal.wav')
```

### 3.4 Testes isolados e de desempenho (pasta `testes/`)

Rode da pasta do código, por exemplo `run('testes/teste_tdm.m')`. Os testes isolados terminam
imprimindo `PASSOU` ou `FALHOU`. Todos são **simulações em software**: os erros são
introduzidos de forma controlada, para que o resultado seja reproduzível.

| Script | O que verifica |
|---|---|
| `teste_crc.m` | CRC-16: 1 erro, todos os pares de erros, rajadas de até 16 bits, número ímpar de erros e o caso não detectável (padrão de erro igual ao polinômio gerador) |
| `teste_hamming.m` | Hamming (7,4): exemplo da síndrome, teste exaustivo com 0, 1 e 2 erros por palavra e combinação com o CRC |
| `teste_tdm.m` | MUX/DEMUX TDM: fluxos de tamanhos diferentes, 1 erro por *slot* (corrigido) e 2 erros em um *slot* (só aquele fluxo é rejeitado) |
| `teste_fdm.m` | Transmissão e recepção FDM dos dois fluxos |
| `teste_canal.m` | Sistema completo com atraso aleatório e ruído AWGN, TDM x FDM, 5 quadros por SNR (alguns minutos) |
| `curva_ber_snr.m` | Curva BER x SNR de −14 a 0 dB, 20 quadros por ponto, salva em `resultados/` (≈ 45 min) |
| `demo_hamming.m`, `demo_hamming_matriz.m` | Exemplos didáticos do Hamming |

---

## 4. Parâmetros

### 4.1 Parâmetros do enlace — `parametros.m`

Lido por `tx.m`, `rx.m` e `teste.m`; **transmissor e receptor precisam dos mesmos valores**.

| Parâmetro | Valor | Significado |
|---|---|---|
| `MODO` | `'TDM'` | Multiplexação: `'TDM'` ou `'FDM'` (o argumento de `tx`/`rx` tem prioridade) |
| `msg` | `{'OLA', 'UFSM'}` | Um texto por fluxo (até 255 caracteres cada) |
| `RB` | `100` bit/s | Taxa de bits (no FDM, por fluxo) |
| `Fa` | `8000` Hz | Frequência de amostragem da placa de som |
| `Fp` | `2000` Hz (TDM) · `[1500 2500]` Hz (FDM) | Portadora(s); no FDM, uma por fluxo, abaixo de `Fa/2` |

### 4.2 Parâmetros fixos no código

| Parâmetro | Valor | Onde |
|---|---|---|
| Tempo de cada janela de gravação (`t_captura`) | 6 s | `rx.m` |
| Nível mínimo para aceitar a gravação (`NS_min`) | 0,1 | `rx.m` |
| Pico do sinal transmitido | 0,9 (normalizado) | `transmissor.m` |
| Quadro | preâmbulo (40 bits) · SFD (32 bits) · dados · preâmbulo (40 bits) | `modulador.m` |
| Formatação de pulso | cosseno levantado, *roll-off* r = 0,5 | `modulador.m` |
| Laço de Costas | FIR de ordem 64, passo μ = 0,03 | `demodulador.m` |
| Passa-baixas após a demodulação | FIR de ordem 128, corte em 2·RB, fase zero (`filtfilt`) | `demodulador.m` |
| Sincronismo de símbolo | *early-late*, d = 1, tolerância 0,01 | `demodulador.m` |
| *Slot* TDM | 7 bits (uma palavra de Hamming) | `tdm_mux.m`, `tdm_demux.m` |
| Bits por caractere | 8, bit menos significativo primeiro | `texto_bits.m`, `bits_texto.m` |

Com as mensagens padrão, o fluxo `"OLA"` ocupa 84 bits no canal e `"UFSM"` 98 bits
([tamanho | dados | CRC] codificados pelo Hamming). O quadro TDM tem 308 símbolos (≈ 3,1 s).

---

## 5. Arquivos gerados

Cada execução de `tx`/`rx` cria `resultados/<tx|rx>_<MODO>_<data-hora>/` com:

| Arquivo | Conteúdo |
|---|---|
| `sinal.wav` | áudio transmitido (TX) ou gravado (RX) |
| `sinal.png` | forma de onda e espectro; no RX, com os textos recebidos e o resultado do CRC |
| `log.txt` | tudo o que foi impresso na tela |
| `fluxoK_bits.png` (RX) | bits do fluxo K: esperados, recebidos do canal e depois do Hamming, com erros e correções marcados |
| `fluxoK_tabela.tex` (RX) | tabela do fluxo K por campo (tamanho, caracteres, CRC), pronta para `\input` no LaTeX |

---

## 6. Evidências do teste acústico

A pasta `Resultados/` contém as gravações feitas em laboratório em 04/12/2026, com o microfone
de lapela a diferentes distâncias do alto-falante do computador transmissor e volume máximo:

| Pasta RX | Modo | Distância | Resultado |
|---|---|---|---|
| `rx_TDM_2026-12-04_15-00-41` | TDM | 20 cm | os dois fluxos sem erros, CRC OK |
| `rx_TDM_2026-12-04_15-02-08` | TDM | 60 cm | os dois fluxos sem erros, CRC OK |
| `rx_TDM_2026-12-04_15-02-45` | TDM | 1 m | perda de sincronismo, os dois fluxos rejeitados |
| `rx_TDM_2026-12-04_15-03-19` | TDM | 1 m (repetição) | perda de sincronismo, os dois fluxos rejeitados |
| `rx_TDM_2026-12-04_15-03-47` | TDM | 40 cm | os dois fluxos sem erros, CRC OK |
| `rx_FDM_2026-12-04_15-05-57` | FDM | 20 cm | os dois fluxos sem erros, CRC OK |
| `rx_FDM_2026-12-04_15-06-38` | FDM | 40 cm | os dois fluxos sem erros, CRC OK |
| `rx_FDM_2026-12-04_15-08-18` | FDM | 60 cm | fluxo 1 OK; fluxo 2 (2500 Hz) com 9 erros, rejeitado |
| `rx_FDM_2026-12-04_15-09-19` | FDM | 1 m | fluxo 1 OK; fluxo 2 (2500 Hz) com 10 erros, rejeitado |

As pastas `tx_*` correspondentes guardam o sinal transmitido. Os horários seguem o relógio do
computador do laboratório. A análise completa está no relatório.

---

## 7. Organização do código

| Camada | Arquivos |
|---|---|
| Pontos de entrada | `tx.m`, `rx.m`, `teste.m`, `parametros.m` |
| Multiplexação | `transmissor.m`, `receptor_2.m`, `tdm_mux.m`, `tdm_demux.m` |
| Fluxo (erros) | `codifica_fluxo.m`, `decodifica_fluxo.m`, `crc_gen.m`, `crc_check.m`, `hamming_enc.m`, `hamming_dec.m` |
| Modem | `modulador.m`, `demodulador.m`, `rcosflt.m`, `rcosine.m` |
| Texto ↔ bits | `texto_bits.m`, `bits_texto.m`, `texto_sem_correcao.m` |
| Evidências | `pasta_resultado.m`, `salva_grafico.m`, `tabela_bits.m`, `grafico_bits.m`, `tabela_latex.m`, `compara_bits.m` |
| Código-base original | `receptor_0.m`, `receptor_1.m` (receptores da disciplina, mantidos como referência) |
