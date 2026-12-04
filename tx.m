function tx(MODO, tocar)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Transmissor: gera o sinal e toca na placa de som.
%   MODO  -- (opcional) 'TDM' ou 'FDM'; padrao em parametros.m
%   tocar -- (opcional) 0 para so gerar os arquivos, sem tocar; padrao 1
%
% Cada execucao cria a pasta resultados/tx_<MODO>_<data-hora>/ com:
%   sinal.wav  sinal transmitido (pode ser decodificado com rx(MODO, arquivo))
%   sinal.png  sinal no tempo (uma linha por portadora) e espectro
%   log.txt    tudo o que foi impresso na tela
%
% Uso no Octave/MATLAB:   tx           tx('FDM')       tx('TDM', 0)
% Uso no terminal:        octave --eval "tx('FDM')"
%                         matlab -batch "tx('FDM')"
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if nargin < 1
    MODO = '';
end
if nargin < 2
    tocar = 1;
end
parametros; % msg, RB, Fp, Fa e MODO (se nao foi passado) - ver parametros.m
instante = now; % data/hora da execucao (nome da pasta e titulo do grafico)

OCTAVE = exist('OCTAVE_VERSION', 'builtin') ~= 0; % 1 no Octave, 0 no MATLAB

if OCTAVE == 1
  pkg load signal;
end

% pasta de resultados e registro da tela (log.txt)
pasta = pasta_resultado('TX', MODO, instante);
diary(fullfile(pasta, 'log.txt'));
fim_diary = onCleanup(@() diary('off')); % fecha o log mesmo se der erro

fprintf('-> Transmissor (%s) - %s\n', MODO, datestr(instante, 'yyyy-mm-dd HH:MM:SS'));
fprintf('-> %d fluxos, %d bps, Fa = %d Hz, portadora(s): %s Hz\n', ...
        numel(msg), RB, Fa, mat2str(Fp));
[ytx, cod_tx] = transmissor(msg, RB, Fp, Fa, MODO);
for k = 1:numel(msg)
    fprintf('   fluxo %d: "%s" -> %d bits no canal (CRC-16 + Hamming 7,4)\n', ...
            k, msg{k}, numel(cod_tx{k}));
end

fprintf('-> Sinal pronto: %d amostras (%.2f s)\n', length(ytx), length(ytx)/Fa);
audiowrite(fullfile(pasta, 'sinal.wav'), ytx(:), Fa);
fprintf('-> Sinal salvo em %s\n', fullfile(pasta, 'sinal.wav'));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Transmissao do sinal usando a placa de som        %
% A reproducao bloqueia ate o fim: dentro de uma funcao (ou com
% matlab -batch) o audio pararia assim que a funcao terminasse.
if tocar
    fprintf('-> Tocando o sinal na placa de som...\n');
    if OCTAVE == 1
        soundsc(ytx,Fa);
    else % MATLAB
        p = audioplayer(ytx, Fa);
        playblocking(p);
    end
    fprintf('-> Transmissao concluida.\n');
else
    fprintf('-> tocar = 0: sinal nao tocado, so os arquivos foram gerados.\n');
end

% grafico do sinal transmitido (uma cor por portadora)
fprintf('-> Salvando o grafico...\n');
salva_grafico(ytx, Fa, Fp, MODO, msg, 'TX', instante, '', fullfile(pasta, 'sinal.png'));
fprintf('-> Resultados em %s\n', pasta);

end
