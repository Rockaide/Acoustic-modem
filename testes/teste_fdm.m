%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Teste da multiplexacao: FDM com portadoras de 1500 e 2500 Hz
%
%  Teste por SIMULACAO: o sinal do transmissor vai direto ao receptor, sem
%  canal acustico e sem ruido.
%
%  1) Espectro do sinal FDM: duas faixas de ~150 Hz, uma por portadora
%  2) "OLA" e "UFSM" ao mesmo tempo: cada fluxo recuperado na sua portadora
%  3) Separacao: so o fluxo 1 e' transmitido -> o fluxo 1 sai igual ao do
%     item 2 e a portadora de 2500 Hz nao tem nada (fluxo 2 rejeitado)
%  4) Erros introduzidos nos bits antes da modulacao:
%     fluxo 1 com 1 erro por palavra (corrigido), fluxo 2 com 2 erros na
%     mesma palavra (rejeitado pelo CRC); um fluxo nao afeta o outro
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear; clc;
addpath(fullfile(fileparts(mfilename('fullpath')), '..'));
OCTAVE = exist('OCTAVE_VERSION', 'builtin') ~= 0;
if OCTAVE == 1
  pkg load signal;
end

passou = true;
txt_crc = {'OK', 'REJEITADO'};       % indexado por err_crc + 1
txt_res = {'FALHOU', 'PASSOU'};      % indexado por passou + 1
msg = {'OLA', 'UFSM'};
RB = 100; Fa = 8000; Fp = [1500 2500];

%% 1) Espectro
fprintf('===== 1) Espectro do sinal FDM =====\n');
y = transmissor(msg, RB, Fp, Fa, 'FDM');
[P, f] = pwelch(y, hanning(1024), [], 1024, Fa);
PdB = 10*log10(P/max(P));
for k = 1:2
  banda = abs(f - Fp(k)) <= 75;
  fprintf('Faixa de %d Hz (+-75 Hz): pico de %.1f dB\n', Fp(k), max(PdB(banda)));
end
fprintf('Entre as faixas (1700 a 2300 Hz): pico de %.1f dB\n', max(PdB(f >= 1700 & f <= 2300)));
figure;
plot(f, PdB); grid on; xlim([0 Fa/2]);
xlabel('Frequencia (Hz)'); ylabel('DEP (dB, relativa ao pico)');
title('Sinal FDM: fluxo 1 em 1500 Hz e fluxo 2 em 2500 Hz');

%% 2) Os dois fluxos ao mesmo tempo
fprintf('\n===== 2) "OLA" e "UFSM" ao mesmo tempo =====\n');
[~, txt, err, fl_rx] = evalc('receptor_2(y, RB, Fp, Fa, ''FDM'')');
for k = 1:2
  fprintf('Portadora %d Hz: "%s" | CRC: %s\n', Fp(k), txt{k}, txt_crc{err(k)+1});
  passou = passou && strcmp(txt{k}, msg{k}) && ~err(k);
end
fl1_juntos = fl_rx{1};

%% 3) So o fluxo 1
fprintf('\n===== 3) So o fluxo 1 e'' transmitido =====\n');
y1 = transmissor(msg(1), RB, Fp(1), Fa, 'FDM');
[~, txt, err, fl_rx] = evalc('receptor_2(y1, RB, Fp, Fa, ''FDM'')');
fprintf('Portadora %d Hz: "%s" | CRC: %s\n', Fp(1), txt{1}, txt_crc{err(1)+1});
fprintf('Portadora %d Hz: CRC: %s (nenhum sinal nessa faixa)\n', Fp(2), txt_crc{err(2)+1});
fprintf('Fluxo 1 igual ao recebido junto com o fluxo 2: %d\n', isequal(fl_rx{1}, fl1_juntos));
passou = passou && strcmp(txt{1}, msg{1}) && ~err(1) && err(2) && isequal(fl_rx{1}, fl1_juntos);

%% 4) Erros introduzidos antes da modulacao
fprintf('\n===== 4) Erros introduzidos nos fluxos =====\n');
for k = 1:2
  cod{k} = codifica_fluxo(msg{k});
end
rng(1);
n_pal = numel(cod{1})/7;
pos1 = (0:n_pal-1)*7 + randi(7, 1, n_pal);   % 1 erro em cada palavra
cod{1}(pos1) = 1 - cod{1}(pos1);
pos2 = 3*7 + [2 5];                           % 2 erros na 4a palavra
cod{2}(pos2) = 1 - cod{2}(pos2);
fprintf('Fluxo 1: %d erros (1 por palavra) | Fluxo 2: 2 erros na palavra 4\n', numel(pos1));
% mesmo sinal que o transmissor monta no FDM, a partir dos bits com erro
for k = 1:2
  s{k} = modulador(cod{k}, RB, Fp(k), Fa);
end
ye = zeros(1, max(numel(s{1}), numel(s{2})));
for k = 1:2
  ye(1:numel(s{k})) = ye(1:numel(s{k})) + s{k}/2;
end
[~, txt, err, ~, ~, n_corr] = evalc('receptor_2(ye, RB, Fp, Fa, ''FDM'')');
for k = 1:2
  fprintf('Fluxo %d: %2d palavras corrigidas | CRC: %s | "%s"\n', k, n_corr(k), txt_crc{err(k)+1}, txt{k});
end
passou = passou && strcmp(txt{1}, msg{1}) && ~err(1) && n_corr(1) == n_pal && err(2);

fprintf('\n===== RESULTADO: %s =====\n', txt_res{passou+1});
