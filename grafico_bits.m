function grafico_bits(r, titulo, crc_ok, arq)
%%%%%%%%%%%%%%%%  Grafico dos bits de um fluxo: canal e Hamming  %%%%%%%%%%
%   r      -- struct de tabela_bits.m (vetores .E, .R, .C e mascaras)
%   titulo -- primeira linha do titulo (ex.: 'RX - TDM - Fluxo 1: "OLA"')
%   crc_ok -- 1 se o fluxo passou no CRC, 0 se foi rejeitado
%   arq    -- caminho do PNG a salvar
%
% Tres linhas com os bits do canal (palavras de Hamming de 7 bits separadas
% por linhas pontilhadas):
%   1) esperado: mensagem de parametros.m codificada (CRC-16 + Hamming)
%   2) recebido do canal, antes da correcao: x vermelho = erro do canal
%   3) depois do Hamming: circulo verde = bit corrigido pelo Hamming,
%      quadrado magenta = bit certo invertido pelo Hamming (2 erros na
%      mesma palavra), x vermelho = erro que restou
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

N = r.n;
i = 1:N;
if crc_ok
  crc = 'CRC OK';
else
  crc = 'CRC REJEITADO';
end

fig = figure('Position', [100 100 1000 620]);

% 1) esperado
subplot(3, 1, 1);
desenha(i, r.E, N);
title({titulo, sprintf('Esperado: %d bits no canal (CRC-16 + Hamming 7,4)', N)}, ...
      'Interpreter', 'none');

% 2) recebido do canal
subplot(3, 1, 2);
desenha(i, r.R, N);
hold on;
if any(r.m_canal)
  plot(i(r.m_canal), 1.3*ones(1, sum(r.m_canal)), 'rx', 'MarkerSize', 9, 'LineWidth', 2);
end
hold off;
title(sprintf('Recebido do canal: %d erros (BER do canal = %.4f)', r.canal, r.canal/N), ...
      'Interpreter', 'none');

% 3) depois do Hamming
subplot(3, 1, 3);
desenha(i, r.C, N);
hold on;
if any(r.m_certos)
  plot(i(r.m_certos), r.C(r.m_certos), 'o', 'Color', [0 0.6 0], ...
       'MarkerSize', 9, 'LineWidth', 2);
end
if any(r.m_errados)
  plot(i(r.m_errados), r.C(r.m_errados), 's', 'Color', [0.8 0 0.8], ...
       'MarkerSize', 10, 'LineWidth', 2);
end
if any(r.m_restam)
  plot(i(r.m_restam), 1.3*ones(1, sum(r.m_restam)), 'rx', 'MarkerSize', 9, 'LineWidth', 2);
end
hold off;
t3 = ['Depois do Hamming: ' qtd(r.certos, 'bit corrigido', 'bits corrigidos')];
if r.errados > 0
  t3 = [t3 ', ' qtd(r.errados, 'bit certo invertido', 'bits certos invertidos')];
end
title(sprintf('%s, %s - %s', t3, qtd(r.restam, 'erro restante', 'erros restantes'), crc), ...
      'Interpreter', 'none');
xlabel('Indice do bit no canal (linhas pontilhadas: palavras de Hamming de 7 bits)');

print(fig, arq, '-dpng', '-r100');
disp(['Grafico salvo em: ' arq]);

end

function desenha(i, v, N)
% bits validos em hastes; separadores das palavras de Hamming; NaN = nao chegou
ok = ~isnan(v);
xs = 7.5:7:N;
if ~isempty(xs)
  plot([xs; xs], repmat([-0.2; 1.45], 1, numel(xs)), ':', 'Color', [0.7 0.7 0.7]);
end
hold on;
if any(ok)
  azul = [0 0.45 0.74];
  h = stem(i(ok), v(ok), 'filled', 'MarkerSize', 3, 'Color', azul);
  set(h, 'MarkerFaceColor', azul, 'MarkerEdgeColor', azul);
end
hold off;
ylim([-0.2 1.45]); xlim([0 N + 1]);
set(gca, 'YTick', [0 1]);
ylabel('Bit');
end

function s = qtd(n, um, varios)
% '1 bit corrigido' / '3 bits corrigidos'
if n == 1
  s = sprintf('%d %s', n, um);
else
  s = sprintf('%d %s', n, varios);
end
end
