%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Teste por SIMULACAO do sistema completo em canal com ruido: TDM x FDM
%
%  Para cada modo e cada relacao sinal-ruido (SNR), repete N_quadros vezes:
%    transmissor -> atraso aleatorio + ruido branco gaussiano -> receptor_2
%  e conta, para os dois fluxos:
%    - erros de bit no canal (antes do Hamming)
%    - erros de bit depois da correcao do Hamming
%    - fluxos aceitos pelo CRC e fluxos aceitos com erro (deveria ser 0)
%
%  A SNR e' a potencia media do sinal transmitido sobre a potencia do
%  ruido, na banda inteira de 0 a Fa/2. Com a mesma SNR os dois modos
%  gastam a mesma potencia; no FDM ela se divide entre as duas portadoras.
%
%  Cada decodificacao leva alguns segundos (laco de Costas amostra a
%  amostra); aumente N_quadros para resultados com mais significancia.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear; clc;
addpath(fullfile(fileparts(mfilename('fullpath')), '..'));

msg = {'OLA', 'UFSM'};
RB = 100; Fa = 8000;
modos = {'TDM', 2000; 'FDM', [1500 2500]};
SNR_dB = [0 -5 -8 -10 -12];
N_quadros = 5;
rng(1);

% bits diferentes entre tx e rx; bits que nao chegaram contam como errados
% (funcao anonima: roda igual no MATLAB e no Octave)
n_cmp = @(tx, rx) min(numel(tx), numel(rx));
nerros = @(tx, rx) sum(tx(1:n_cmp(tx,rx)) ~= rx(1:n_cmp(tx,rx))) + numel(tx) - n_cmp(tx,rx);

fprintf('Modo | SNR (dB) | BER canal | BER apos Hamming | Fluxos aceitos | Aceitos com erro\n');
for m = 1:size(modos, 1)
  modo = modos{m,1}; Fp = modos{m,2};
  [y, cod_tx, fl_tx] = transmissor(msg, RB, Fp, Fa, modo);
  P = mean(y.^2);
  for s = SNR_dB
    e_canal = 0; n_canal = 0; e_corr = 0; n_corr = 0; aceitos = 0; ruins = 0;
    for q = 1:N_quadros
      atraso = randi([800 1600]);                      % 0,1 a 0,2 s de silencio
      r = [zeros(1, atraso) y zeros(1, 1600)];
      r = r + sqrt(P/10^(s/10))*randn(size(r));
      [~, txt, err, fl_rx, cod_rx] = evalc('receptor_2(r, RB, Fp, Fa, modo, 2)');
      for k = 1:2
        e_canal = e_canal + nerros(cod_tx{k}, cod_rx{k}); n_canal = n_canal + numel(cod_tx{k});
        ek = nerros(fl_tx{k}, fl_rx{k});
        e_corr = e_corr + ek; n_corr = n_corr + numel(fl_tx{k});
        aceitos = aceitos + ~err(k);
        ruins = ruins + (~err(k) && ek > 0);
      end
    end
    fprintf('%s  |   %3d    |  %.4f   |      %.4f      |     %2d/%2d      |       %d\n', ...
            modo, s, e_canal/n_canal, e_corr/n_corr, aceitos, 2*N_quadros, ruins);
  end
end
