%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Curva BER x SNR por SIMULACAO: TDM x FDM, antes e depois do Hamming
%
%  Mesmo canal de teste_canal.m (atraso aleatorio + ruido branco gaussiano),
%  com mais pontos de SNR e mais quadros por ponto. Para cada modo e SNR:
%  BER do canal, BER depois do Hamming, fluxos aceitos pelo CRC-16 e
%  fluxos aceitos com erro (deveria ser 0). Ver simula_ber_snr.m.
%
%  Saidas (na pasta resultados/):
%    curva_ber_snr.png  grafico (plota_ber_snr.m)
%    curva_ber_snr.mat  resultados numericos (struct res)
%
%  Demora: cada decodificacao leva alguns segundos (laco de Costas amostra
%  a amostra), ~45 min no total. Como a semente e' fixada por modo e SNR,
%  pontos simulados em separado (ex.: em varias sessoes) dao o mesmo valor.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear; clc;
raiz = fullfile(fileparts(mfilename('fullpath')), '..');
addpath(raiz);
if exist('OCTAVE_VERSION', 'builtin') ~= 0
  pkg load signal;
end

msg = {'OLA', 'UFSM'};
RB = 100; Fa = 8000;
SNR_dB = -14:1:0;
N_quadros = 20;

res.TDM = simula_ber_snr('TDM', 2000, SNR_dB, N_quadros, msg, RB, Fa);
res.FDM = simula_ber_snr('FDM', [1500 2500], SNR_dB, N_quadros, msg, RB, Fa);

pasta = fullfile(raiz, 'resultados');
if ~exist(pasta, 'dir')
  mkdir(pasta);
end
save(fullfile(pasta, 'curva_ber_snr.mat'), 'res', 'SNR_dB', 'N_quadros');
plota_ber_snr(res, RB, Fa, fullfile(pasta, 'curva_ber_snr.png'));

fprintf('\nModo | SNR (dB) | BER canal | BER Hamming | Aceitos | Aceitos com erro\n');
for md = {'TDM', 'FDM'}
  r = res.(md{1});
  for i = 1:numel(r.snr)
    fprintf('%s  |   %3d    |  %.4f   |   %.4f    |  %2d/%2d  |  %d\n', md{1}, r.snr(i), ...
            r.ber_canal(i), r.ber_ham(i), r.aceitos(i), r.n_fluxos(i), r.ruins(i));
  end
end
fprintf('Total de fluxos aceitos com erro: %d de %d\n', ...
        sum(res.TDM.ruins) + sum(res.FDM.ruins), sum(res.TDM.n_fluxos) + sum(res.FDM.n_fluxos));
