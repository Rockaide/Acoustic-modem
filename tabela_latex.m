function tabela_latex(arq, rotulo, txt_esp, q_esp, q_rx, r, err_crc, txt_rx)
%%%%%%%%%%%%%%%%%%%%%%  Tabela de um fluxo em LaTeX   %%%%%%%%%%%%%%%%%%%%%
%   arq     -- caminho do .tex a salvar
%   rotulo  -- nome do fluxo (ex.: 'Fluxo 1' ou 'Fluxo 1, 1500~Hz')
%   txt_esp -- texto enviado (parametros.m)
%   q_esp   -- bits enviados antes do Hamming: [tamanho | dados | CRC]
%   q_rx    -- bits recebidos depois do Hamming (saida do receptor_2)
%   r       -- struct de tabela_bits.m (contagens no canal)
%   err_crc -- 1 se o fluxo foi rejeitado pelo CRC
%   txt_rx  -- texto recebido
%
% Escreve so o ambiente tabular, para usar dentro de um table do relatorio:
%   \begin{table}[H] \centering \small
%     \input{figs/rx_TDM_.../fluxo1_tabela.tex}
%     \caption{...} \label{...}
%   \end{table}
% Uma linha com os bits do canal (antes do Hamming) e uma por campo depois
% do Hamming (tamanho, cada caractere, CRC-16). Bits errados em vermelho
% (precisa do pacote xcolor); '-' = bit que nao chegou.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

txt_esp = char(txt_esp);
E = double(q_esp(:)');
N = numel(E);
Q = nan(1, N);
q = double(q_rx(:)');
n = min(N, numel(q));
Q(1:n) = q(1:n);

% campos: rotulo e indices dentro do quadro [tamanho | dados | CRC]
campos = {sprintf('Tamanho ($n = %d$)', numel(txt_esp)), 1:8};
for c = 1:numel(txt_esp)
  campos(end+1, :) = {['\texttt{"' escapa(txt_esp(c)) '"}'], 8*c + (1:8)};
end
campos(end+1, :) = {'CRC-16', N-15:N};

L = {};
L{end+1} = '\begin{tabular}{|l|c|c|c|}';
L{end+1} = '\hline';
L{end+1} = ['\textbf{Campo (' rotulo ': \texttt{"' escapa(txt_esp) '"})} & ' ...
            '\textbf{Enviado (TX)} & \textbf{Recuperado (RX)} & \textbf{Erros} \\ \hline'];
L{end+1} = sprintf('Bits do canal, antes do Hamming & %d bits & %d bits & %d \\\\ \\hline', ...
                   r.n, sum(~isnan(r.R)), r.canal);
for c = 1:size(campos, 1)
  idx = campos{c, 2};
  e = E(idx);
  v = Q(idx);
  n_err = sum(v ~= e);                      % NaN (nao chegou) conta como erro
  L{end+1} = sprintf('%s ap\\''os Hamming & \\texttt{%s} & \\texttt{%s} & %d \\\\ \\hline', ...
                     campos{c, 1}, bits_tex(e, e), bits_tex(v, e), n_err);
end
if err_crc
  crc = 'REJEITADO';
else
  crc = 'OK';
end
corr = qtd(r.certos, 'bit corrigido', 'bits corrigidos');
if r.errados > 0
  corr = [corr ' e ' qtd(r.errados, 'bit certo invertido', 'bits certos invertidos')];
end
txt_rx = char(txt_rx);
if numel(txt_rx) > 20                       % texto com erro pode vir longo
  txt_rx = [txt_rx(1:20) '...'];
end
% resumo: uma linha por item (cabe na largura da pagina)
resumo = {'BER do canal', strrep(sprintf('%.4f', r.canal/r.n), '.', ',');
          'Hamming (7,4)', corr;
          'Erros restantes (bits do canal)', sprintf('%d', r.restam);
          'CRC-16 (texto recebido)', sprintf('%s (\\texttt{"%s"})', crc, escapa(txt_rx))};
for c = 1:size(resumo, 1)
  L{end+1} = sprintf('\\textbf{%s} & \\multicolumn{3}{c|}{%s} \\\\ \\hline', resumo{c, :});
end
L{end+1} = '\end{tabular}';

fid = fopen(arq, 'w');
if fid < 0
  error('tabela_latex: nao foi possivel criar %s', arq);
end
fprintf(fid, '%s\n', L{:});
fclose(fid);
disp(['Tabela LaTeX salva em: ' arq]);

end

function s = bits_tex(v, e)
% bits como texto; errados (diferentes de e) em vermelho; NaN vira '-';
% um espaco a cada 8 bits
s = '';
for k = 1:numel(v)
  if isnan(v(k))
    b = '-';
  else
    b = char('0' + v(k));
  end
  if isnan(v(k)) || v(k) ~= e(k)
    b = ['\textcolor{red}{' b '}'];
  end
  if k > 1 && mod(k - 1, 8) == 0
    s = [s ' '];
  end
  s = [s b];
end
end

function s = escapa(s)
% texto recebido -> LaTeX: nao imprimiveis viram '?', especiais escapados
s = char(s);
s(s < 32 | s > 126) = '?';
out = '';
for k = 1:numel(s)
  switch s(k)
    case {'#', '$', '%', '&', '_', '{', '}'}
      out = [out '\' s(k)];
    case '\'
      out = [out '\textbackslash{}'];
    case '^'
      out = [out '\^{}'];
    case '~'
      out = [out '\~{}'];
    case '"'
      out = [out '\textquotedbl{}'];
    otherwise
      out = [out s(k)];
  end
end
s = out;
end

function s = qtd(n, um, varios)
% '1 bit corrigido' / '3 bits corrigidos'
if n == 1
  s = sprintf('%d %s', n, um);
else
  s = sprintf('%d %s', n, varios);
end
end
