function plota_ber_snr(res, RB, Fa, arq)
%%%%%%%%%%%%%%%%%%%%%%  Grafico da curva BER x SNR   %%%%%%%%%%%%%%%%%%%%%%
%   res -- struct com os campos .TDM e .FDM, cada um saida de simula_ber_snr
%   RB, Fa -- taxa de bits e frequencia de amostragem (para a curva teorica)
%   arq -- (opcional) caminho do PNG a salvar
%
% Em cima: BER do canal (antes do Hamming, linha cheia) e depois do Hamming
% (tracejada) para TDM e FDM, com a BER teorica do BPSK sem codificacao,
% Pb = Q(sqrt(2 Eb/N0)), Eb/N0 = SNR*(Fa/2)/RB. No FDM a potencia se divide
% entre as duas portadoras: Eb/N0 de cada fluxo e' a metade (-3 dB).
% Embaixo: porcentagem de fluxos aceitos pelo CRC-16.
% Pontos com BER nula nao aparecem na escala logaritmica.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

Q = @(x) 0.5*erfc(x/sqrt(2));
cor = struct('TDM', [0 0.45 0.74], 'FDM', [0.85 0.33 0.10]);
modos = {'TDM', 'FDM'};
divide = struct('TDM', 1, 'FDM', 2);

fig = figure('Position', [100 100 900 700]);

subplot(3, 1, [1 2]);
leg = {};
for m = 1:2
  md = modos{m}; r = res.(md); c = cor.(md);
  s_fino = linspace(min(r.snr), max(r.snr), 200);
  ebn0 = 10.^(s_fino/10)*(Fa/2)/RB/divide.(md);
  semilogy(s_fino, Q(sqrt(2*ebn0)), ':', 'Color', c, 'LineWidth', 1.2); hold on;
  leg{end+1} = sprintf('%s: BPSK teorico', md);
  semilogy(r.snr, nz(r.ber_canal), '-o', 'Color', c, 'LineWidth', 1.5, 'MarkerFaceColor', c);
  leg{end+1} = sprintf('%s: canal (antes do Hamming)', md);
  semilogy(r.snr, nz(r.ber_ham), '--s', 'Color', c, 'LineWidth', 1.5);
  leg{end+1} = sprintf('%s: depois do Hamming', md);
end
hold off; grid on;
ylim([1e-4 1]); xlim([min(res.TDM.snr) max(res.TDM.snr)]);
ylabel('BER');
title(sprintf('BER x SNR em simulacao AWGN (%d quadros, %d fluxos por ponto)', ...
              res.TDM.n_fluxos(1)/2, res.TDM.n_fluxos(1)));
legend(leg, 'Location', 'southwest');

subplot(3, 1, 3);
for m = 1:2
  md = modos{m}; r = res.(md);
  plot(r.snr, 100*r.aceitos./r.n_fluxos, '-o', 'Color', cor.(md), 'LineWidth', 1.5, ...
       'MarkerFaceColor', cor.(md)); hold on;
end
hold off; grid on;
ylim([0 105]); xlim([min(res.TDM.snr) max(res.TDM.snr)]);
xlabel('SNR (dB), potencia na banda de 0 a F_a/2');
ylabel('Aceitos pelo CRC (%)');
legend(modos, 'Location', 'southeast');

if nargin >= 4 && ~isempty(arq)
  print(fig, arq, '-dpng', '-r110');
  disp(['Grafico salvo em: ' arq]);
end

end

function v = nz(v)
% BER nula vira NaN (nao aparece na escala log)
v(v == 0) = NaN;
end
