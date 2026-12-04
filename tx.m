function tx(MODO)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Transmissor: gera o sinal e toca na placa de som.
%   MODO -- (opcional) 'TDM' ou 'FDM'; padrao em parametros.m
%
% Uso no Octave/MATLAB:   tx           tx('FDM')
% Uso no terminal:        octave --eval "tx('FDM')"
%                         matlab -batch "tx('FDM')"
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if nargin < 1
    MODO = '';
end
parametros; % msg, RB, Fp, Fa e MODO (se nao foi passado) - ver parametros.m
instante = now; % data/hora da execucao (vai no grafico salvo)

OCTAVE = exist('OCTAVE_VERSION', 'builtin') ~= 0; % 1 no Octave, 0 no MATLAB

if OCTAVE == 1
  pkg load signal;
end

fprintf('-> Transmissor (%s): %d fluxos, %d bps, Fa = %d Hz\n', MODO, numel(msg), RB, Fa);
ytx = transmissor(msg, RB, Fp, Fa, MODO);

fprintf('-> Sinal pronto: %d amostras (%.2f s)\n', length(ytx), length(ytx)/Fa);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Transmissao do sinal usando a placa de som        %
% A reproducao bloqueia ate o fim: dentro de uma funcao (ou com
% matlab -batch) o audio pararia assim que a funcao terminasse.
fprintf('-> Tocando o sinal na placa de som...\n');
if OCTAVE == 1
    soundsc(ytx,Fa);
else % MATLAB
    p = audioplayer(ytx, Fa);
    playblocking(p);
end
fprintf('-> Transmissao concluida.\n');

% grafico do sinal transmitido (uma cor por portadora), salvo em graficos/
fprintf('-> Salvando o grafico...\n');
salva_grafico(ytx, Fa, Fp, MODO, msg, 'TX', instante);

end
