function arq = salva_grafico(y, Fa, Fp, MODO, msg, origem, instante, txt_rx)
%%%%%%%%%%%%%%%%%%%%%%  Grafico do sinal, salvo em PNG   %%%%%%%%%%%%%%%%%%
%   y        -- sinal (transmitido ou gravado)
%   Fa       -- frequencia de amostragem
%   Fp       -- portadora(s): TDM uma, FDM uma por fluxo
%   MODO     -- 'TDM' ou 'FDM'
%   msg      -- cell array com os textos (TX: enviados; RX: recebidos)
%   origem   -- 'TX' ou 'RX'
%   instante -- data/hora da execucao (valor de now)
%   txt_rx   -- (opcional, RX) cell array com os textos recebidos
%
%   arq      -- caminho do PNG salvo, em graficos/
%
% Uma linha por portadora, cada uma com a sua cor: no FDM cada componente
% e' separada com um passa-faixa em torno de Fp(k); no TDM ha uma so
% portadora (os fluxos se alternam no tempo). A ultima linha e' o espectro,
% com a faixa de cada portadora na mesma cor.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if nargin < 8
  txt_rx = {};
end
y = double(y(:)');
t = (0:numel(y)-1)/Fa;
cores = [0.00 0.45 0.74;     % azul
         0.85 0.33 0.10;     % laranja
         0.47 0.67 0.19;     % verde
         0.49 0.18 0.56];    % roxo
quando = datestr(instante, 'yyyy-mm-dd HH:MM:SS');
fdm = strcmp(MODO, 'FDM');
if fdm
  n_port = numel(msg);
else
  n_port = 1;
end
meia_banda = 200;            % Hz em torno de cada portadora (fluxo ~150 Hz)

fig = figure('Position', [100 100 1000 230*(n_port + 1)]);

%% Sinal no tempo, uma linha por portadora
for k = 1:n_port
  subplot(n_port + 1, 1, k);
  if fdm
    h = fir1(256, [Fp(k) - meia_banda, Fp(k) + meia_banda]/(Fa/2));
    comp = filtfilt(h, 1, y);
    rotulo = sprintf('Portadora %d Hz - fluxo %d: "%s"', Fp(k), k, imprimivel(msg{k}));
  else
    comp = y;
    rotulo = sprintf('Portadora %d Hz (TDM) - fluxos: %s', Fp(1), ...
                     strjoin(cellfun(@(s) ['"' imprimivel(s) '"'], msg, 'UniformOutput', false), ' + '));
  end
  plot(t, comp, 'Color', cores(k, :));
  grid on; xlim([0 max(t(end), eps)]);
  ylabel('Amplitude');
  if k == 1
    linhas = {sprintf('%s - %s - %s', origem, MODO, quando), rotulo};
    if ~isempty(txt_rx)
      linhas{end+1} = ['Recebido: ' strjoin(cellfun(@(s) ['"' imprimivel(s) '"'], ...
                       txt_rx, 'UniformOutput', false), ' | ')];
    end
    title(linhas, 'Interpreter', 'none');
  else
    title(rotulo, 'Interpreter', 'none');
  end
end
xlabel('Tempo (s)');

%% Espectro
subplot(n_port + 1, 1, n_port + 1);
[P, f] = pwelch(y, hanning(1024), [], 1024, Fa);
PdB = 10*log10(P/max(P) + eps);
plot(f, PdB, 'Color', [0.6 0.6 0.6]);
hold on;
for k = 1:n_port
  banda = abs(f - Fp(k)) <= meia_banda;
  plot(f(banda), PdB(banda), 'Color', cores(k, :), 'LineWidth', 2);
end
hold off;
grid on; xlim([0 Fa/2]);
xlabel('Frequencia (Hz)'); ylabel('DEP (dB)');
title('Espectro (cores = portadoras)', 'Interpreter', 'none');

%% Salva em graficos/<origem>_<MODO>_<data-hora>_<mensagens>.png
pasta = fullfile(fileparts(mfilename('fullpath')), 'graficos');
if ~exist(pasta, 'dir')
  mkdir(pasta);
end
% (no RX o texto pode vir com erros: limita a 20 caracteres por fluxo)
nomes = cellfun(@(s) regexprep(imprimivel(s(1:min(end, 20))), '[^A-Za-z0-9]+', '-'), ...
                msg, 'UniformOutput', false);
nome = sprintf('%s_%s_%s_%s.png', lower(origem), MODO, ...
               datestr(instante, 'yyyy-mm-dd_HH-MM-SS'), strjoin(nomes, '_'));
arq = fullfile(pasta, nome);
print(fig, arq, '-dpng', '-r100');
disp(['Grafico salvo em: ' arq]);

end

function s = imprimivel(s)
% troca caracteres nao imprimiveis por '?' (texto com erros)
s = char(s);
s(s < 32 | s > 126) = '?';
end
