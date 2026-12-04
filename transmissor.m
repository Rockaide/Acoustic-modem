function [y,cod,fluxos] = transmissor(msg, RB, Fp, Fa, modo)

%%%%%%%%%%%%%%%%%%%%%%  Entrada do transmissor   %%%%%%%%%%%%%%%%
%   msg  -- Dados a serem transmitidos: cell array com o texto de cada
%           fluxo, ex. {'OLA', 'UFSM'} (um texto simples vira um fluxo so)
%   RB   -- Taxa de bits
%   Fp   -- Frequencia da portadora. TDM: uma portadora (ex. 2000).
%           FDM: uma portadora por fluxo (ex. [1500 2500])
%   Fa   -- Frequencia de amostragem da placa de som
%   modo -- (opcional) 'TDM' (padrao) ou 'FDM'
%%%%%%%%%%%%%%%%%%%%%%  Saida do transmissor   %%%%%%%%%%%%%%%%%%
%   y      -- Sinal modulado (amostras de audio)
%   cod    -- Bits de cada fluxo apos CRC e Hamming (o que vai ao canal)
%   fluxos -- Bits de cada fluxo protegidos pelo CRC, antes do Hamming
%             (tamanho | dados | CRC), para comparacao no receptor
%
% Ordem das operacoes:
%   fluxo k: texto -> [tamanho | dados] -> CRC-16 -> Hamming (7,4)
%   TDM: fluxos -> MUX (slots no tempo) -> modulador (uma portadora)
%   FDM: fluxo k -> modulador (portadora Fp(k)) -> soma dos sinais
%   modulador: preambulo + SFD -> polar -> cosseno levantado -> BPSK
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Exemplo de uso
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% msg = {'OLA', 'UFSM'};
% RB = 100;
% Fa = 8000;
% y_tdm = transmissor(msg, RB, 2000, Fa, 'TDM');
% y_fdm = transmissor(msg, RB, [1500 2500], Fa, 'FDM');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Transmissao do sinal usando a placa de som        %
% soundsc(y_tdm,Fa);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Inicio
if nargin < 5
modo = 'TDM';
end
if ~iscell(msg)
msg = {msg};            % texto simples: um fluxo so
end
n_fluxos = numel(msg);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Codificacao de cada fluxo                     %
%  texto -> [tamanho | dados] -> CRC -> Hamming  %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cod = cell(1, n_fluxos);
fluxos = cell(1, n_fluxos);
for k = 1:n_fluxos
fprintf('-> Fluxo %d "%s": aplicando CRC-16 e Hamming (7,4)...\n', k, msg{k});
[cod{k}, fluxos{k}] = codifica_fluxo(msg{k});   % ver codifica_fluxo.m
fprintf('   %d bits de dados -> %d bits com CRC -> %d bits com Hamming\n', ...
        numel(fluxos{k}) - 16, numel(fluxos{k}), numel(cod{k}));
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Multiplexacao e modulacao                     %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
switch upper(modo)
case 'TDM'   % divisao no tempo: slots de 7 bits, uma portadora
  fprintf('-> Multiplexando no tempo (TDM, slots de 7 bits) e modulando...\n');
  [y, quadro] = modulador(tdm_mux(cod), RB, Fp(1), Fa);
  fprintf('   TDM: quadro de %d simbolos na portadora de %d Hz\n', length(quadro), Fp(1));
case 'FDM'   % divisao na frequencia: uma portadora por fluxo, ao mesmo tempo
  if numel(Fp) < n_fluxos
    error('transmissor: o FDM precisa de uma portadora por fluxo');
  end
  sinais = cell(1, n_fluxos);
  for k = 1:n_fluxos
    fprintf('-> Modulando o fluxo %d na portadora de %d Hz (FDM)...\n', k, Fp(k));
    [sinais{k}, quadro] = modulador(cod{k}, RB, Fp(k), Fa);
    fprintf('   quadro de %d simbolos\n', length(quadro));
  end
  fprintf('-> Somando as portadoras...\n');
  % soma dos sinais (o mais curto e' completado com silencio); cada fluxo
  % fica com 1/N da amplitude para a soma ter a mesma escala do TDM
  y = zeros(1, max(cellfun(@numel, sinais)));
  for k = 1:n_fluxos
    y(1:numel(sinais{k})) = y(1:numel(sinais{k})) + sinais{k}/n_fluxos;
  end
otherwise
  error('transmissor: modo deve ser ''TDM'' ou ''FDM''');
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Normalizacao                                  %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Pico em 0,9, como o soundsc faz ao tocar: o audioplayer (MATLAB) e o
% audiowrite nao saturam, e as simulacoes usam a mesma escala de uma
% gravacao real (o laco de Costas e o sincronismo cedo-tarde dependem da
% amplitude do sinal).
y = 0.9*y/max(abs(y));

end
