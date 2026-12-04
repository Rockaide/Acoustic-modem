function rx(MODO, arquivo)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Receptor: grava o audio do microfone e decodifica os fluxos.
%   MODO    -- (opcional) 'TDM' ou 'FDM'; padrao em parametros.m.
%              Tem que ser o mesmo MODO usado no tx.
%   arquivo -- (opcional) WAV ja gravado: decodifica o arquivo em vez de
%              gravar do microfone (ex.: refazer os graficos depois do
%              laboratorio, ou testar com o sinal.wav salvo pelo tx)
%
% Cada execucao cria a pasta resultados/rx_<MODO>_<data-hora>/ com:
%   sinal.wav          audio gravado (ou copia do arquivo lido)
%   sinal.png          sinal no tempo e espectro, com os textos recebidos
%   fluxoK_bits.png    bits do fluxo K: esperado, recebido do canal e
%                      depois do Hamming (erros e correcoes marcados)
%   fluxoK_tabela.tex  tabela do fluxo K para o relatorio (\input no LaTeX)
%   log.txt            tudo o que foi impresso na tela
%
% Uso no Octave/MATLAB:   rx           rx('FDM')
%                         rx('TDM', 'resultados/tx_TDM_.../sinal.wav')
% Uso no terminal:        octave --eval "rx('FDM')"
%                         matlab -batch "rx('FDM')"
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if nargin < 1
    MODO = '';
end
if nargin < 2
    arquivo = '';
end

OCTAVE = exist('OCTAVE_VERSION', 'builtin') ~= 0; % 1 no Octave, 0 no MATLAB

if OCTAVE == 1
pkg load signal;
pkg load communications;
end

parametros; % msg, RB, Fp, Fa e MODO (se nao foi passado): os mesmos do tx (ver parametros.m)
instante = now; % data/hora da execucao (nome da pasta e titulo do grafico)
% msg: numero de fluxos (DEMUX do TDM) e mensagens esperadas, usadas so
% para contar os erros do canal. A correcao (Hamming) e a verificacao (CRC)
% nao dependem delas.
n_fl = numel(msg);

% pasta de resultados e registro da tela (log.txt)
pasta = pasta_resultado('RX', MODO, instante);
diary(fullfile(pasta, 'log.txt'));
fim_diary = onCleanup(@() diary('off')); % fecha o log mesmo se der erro
fprintf('-> Receptor (%s) - %s\n', MODO, datestr(instante, 'yyyy-mm-dd HH:MM:SS'));
fprintf('-> %d fluxos, %d bps, Fa = %d Hz, portadora(s): %s Hz\n', ...
        n_fl, RB, Fa, mat2str(Fp));

if isempty(arquivo)
    % captura do sinal de audio
    NS = 0;             % nivel de sinal
    NS_min = 0.1;       % nivel de sensibilidade - ajustar conforme necessario
    t_captura = 6;      % tempo de captura do sinal (TDM ~3,1 s; FDM ~2,1 s)

    % Cria o objeto gravador de audio
    % (Frequencia de amostragem = Fa, 16 bits, 1 canal/mono)
    recObj = audiorecorder(Fa, 16, 1);

    while NS < NS_min
        fprintf('-> Gravando %d s de audio...\n', t_captura);

        % Inicia a gravacao e bloqueia ate terminar o tempo (t_captura)
        recordblocking(recObj, t_captura);

        % Obtem a matriz de dados do audio gravado
        y = getaudiodata(recObj);
        plot(y); drawnow;
        if ~isempty(y)
            NS = max(y);
        end
        if NS < NS_min
            fprintf('   nivel maximo %.3f < %.3f (NS_min): nenhum sinal, gravando de novo\n', NS, NS_min);
        end
    end
    fprintf('-> Sinal detectado (nivel %.3f).\n', NS);
else
    fprintf('-> Lendo o sinal gravado de %s\n', arquivo);
    [y, fs] = audioread(arquivo);
    y = y(:, 1);
    if fs ~= Fa
        error('rx: %s tem Fa = %d Hz, mas parametros.m usa Fa = %d Hz', arquivo, fs, Fa);
    end
end
y = y(:);

% salva o audio junto com os resultados (evidencia do teste)
audiowrite(fullfile(pasta, 'sinal.wav'), y, Fa);
fprintf('-> Gravacao salva em %s\n', fullfile(pasta, 'sinal.wav'));

fprintf('\n-> Sinal com %d amostras (%.2f s). Iniciando o receptor (%s)...\n', ...
        numel(y), numel(y)/Fa, MODO);

% demodulacao + DEMUX -> Hamming -> CRC para cada fluxo
[txt, err_crc, fluxos_rx, cod_rx, n_corr] = receptor_2(y, RB, Fp, Fa, MODO, n_fl);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Tabela de bits de cada fluxo                 %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Esperado : mensagem de parametros.m codificada (CRC + Hamming)
% Recebido : bits que chegaram do canal
% Corrigido: palavras depois do Hamming (codificadas de novo para alinhar)
% Canal    : Recebido x Esperado  -> erros reais do canal
% Hamming  : Recebido x Corrigido -> o que o Hamming fez, sem usar o esperado
fprintf('-> Comparando com as mensagens esperadas (parametros.m)...\n');
res = cell(1, n_fl);
for k = 1:n_fl
    fprintf('\n=== %s, fluxo %d%s: bits por palavra de Hamming ===\n', MODO, k, porta_txt(MODO, Fp, k));
    esp = codifica_fluxo(msg{k});
    if isempty(fluxos_rx{k})
        cor = [];
    else
        cor = hamming_enc(fluxos_rx{k});
    end
    res{k} = tabela_bits(esp, cod_rx{k}, cor);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Resumo                                       %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% "antes da correcao" le so os bits de dados de cada palavra, sem corrigir,
% com o mesmo numero de caracteres do texto corrigido (ver texto_sem_correcao.m)
fprintf('\n==================== Resumo (%s) ====================\n', MODO);
estado = cell(1, n_fl);
for k = 1:n_fl
    r = res{k};
    antes = texto_sem_correcao(cod_rx{k}, numel(txt{k}));
    if err_crc(k)
        crc = 'REJEITADO (restaram erros depois do Hamming)';
        estado{k} = sprintf('"%s" (CRC REJEITADO)', imprimivel(txt{k}));
    else
        crc = 'OK';
        estado{k} = sprintf('"%s" (CRC OK)', imprimivel(txt{k}));
    end
    fprintf('Fluxo %d%s\n', k, porta_txt(MODO, Fp, k));
    fprintf('  Texto esperado                              : "%s"\n', msg{k});
    fprintf('  Texto antes da correcao                     : "%s"\n', imprimivel(antes));
    fprintf('  Texto depois da correcao                    : "%s"\n', imprimivel(txt{k}));
    fprintf('  Bits no canal (esperados)                   : %d\n', r.n);
    fprintf('  Erros do canal      (recebido x esperado)   : %d (BER = %.4f)\n', r.canal, r.canal/r.n);
    fprintf('  Bits invertidos pelo Hamming                : %d', r.hamming);
    if r.errados > 0
        fprintf('  (%d acertos, %d em bits que estavam certos)', r.certos, r.errados);
    end
    fprintf('\n');
    fprintf('  Erros restantes     (corrigido x esperado)  : %d\n', r.restam);
    fprintf('  CRC                                         : %s\n', crc);
end
fprintf('======================================================\n');
fprintf('O Hamming (7,4) corrige 1 erro por palavra. Com 2 erros na mesma palavra\n');
fprintf('ele inverte um terceiro bit (marcado com ! na tabela) e o CRC rejeita.\n\n');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Evidencias: graficos e tabelas               %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
fprintf('-> Salvando graficos e tabelas...\n');
% sinal gravado (uma cor por portadora), com os textos recebidos no titulo
salva_grafico(y, Fa, Fp, MODO, msg, 'RX', instante, ...
              ['Recebido: ' strjoin(estado, ' | ')], fullfile(pasta, 'sinal.png'));
for k = 1:n_fl
    rotulo = sprintf('Fluxo %d%s', k, porta_txt(MODO, Fp, k));
    % bits do canal: esperado, recebido e depois do Hamming
    grafico_bits(res{k}, sprintf('RX - %s - %s: "%s"', MODO, rotulo, msg{k}), ...
                 ~err_crc(k), fullfile(pasta, sprintf('fluxo%d_bits.png', k)));
    % tabela por campo (tamanho, caracteres, CRC) para o relatorio
    [~, quadro_esp] = codifica_fluxo(msg{k});
    tabela_latex(fullfile(pasta, sprintf('fluxo%d_tabela.tex', k)), ...
                 strrep(strrep(rotulo, ' (', ', '), ' Hz)', '~Hz'), msg{k}, quadro_esp, fluxos_rx{k}, ...
                 res{k}, err_crc(k), txt{k});
end
fprintf('-> Receptor concluido. Resultados em %s\n', pasta);

end

function s = imprimivel(s)
% troca caracteres nao imprimiveis por '?' (texto com erros)
s = char(s);
s(s < 32 | s > 126) = '?';
end

function s = porta_txt(MODO, Fp, k)
% ' (1500 Hz)' no FDM; vazio no TDM (uma portadora so)
if strcmp(MODO, 'FDM')
    s = sprintf(' (%d Hz)', Fp(k));
else
    s = '';
end
end
