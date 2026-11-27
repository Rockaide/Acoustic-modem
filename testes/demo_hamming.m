function demo_hamming(d, err)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Demonstracao visual do Hamming (7,4), passo a passo, para UMA palavra
%
%   d   -- 4 bits de dados              (padrao: [1 0 1 1])
%   err -- posicoes (1..7) a inverter   (padrao: 5; use [] para sem erro)
%
%  Exemplos:
%   demo_hamming                    % 1 erro na posicao 5
%   demo_hamming([1 0 1 1], [])     % sem erro
%   demo_hamming([0 1 1 0], 3)      % 1 erro em um bit de dado
%   demo_hamming([1 0 1 1], [2 6])  % 2 erros -> limite do codigo
%
%  ● = bit 1 (lampada acesa)   ○ = bit 0 (lampada apagada)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if nargin < 1, d = [1 0 1 1]; end
if nargin < 2, err = 5; end
addpath(fullfile(fileparts(mfilename('fullpath')), '..'));

H = [1 0 1 0 1 0 1;
     0 1 1 0 0 1 1;
     0 0 0 1 1 1 1];

c = hamming_enc(d);                         % palavra enviada
r = c; r(err) = 1 - r(err);                 % palavra recebida (com erros)
[d_hat, ~, pos_corr] = hamming_dec(r);      % decodificador real
rc = r; rc(pos_corr) = 1 - rc(pos_corr);    % palavra apos a correcao

fprintf('\n===== 1) Dados =====\n');
fprintf('  d1 d2 d3 d4 = %s\n', sprintf('%d ', d));

fprintf('\n===== 2) Codificacao (hamming_enc) =====\n');
fprintf('  posicao  :%s\n', sprintf('%3d', 1:7));
fprintf('  bit      :  p1 p2 d1 p3 d2 d3 d4\n');
fprintf('  enviado  :%s   (%s)\n', lampadas(c), sprintf('%d', c));

fprintf('\n===== 3) Canal =====\n');
if isempty(err)
  fprintf('  nenhum erro introduzido\n');
else
  fprintf('  erro introduzido na(s) posicao(oes): %s\n', sprintf('%d ', err));
end
fprintf('  recebido :%s   (%s)\n', lampadas(r), sprintf('%d', r));
fprintf('            %s\n', marcas(err, '^'));

fprintf('\n===== 4) Verificacoes (sindrome = H * recebido, mod 2) =====\n');
valor = [1 2 4];
s = zeros(1,3);
for i = 1:3
  grupo = find(H(i,:));
  soma = sum(r(grupo));
  s(i) = mod(soma, 2);
  if s(i), res = 'impar -> BANDEIRA'; else, res = 'par   -> ok'; end
  g_txt = sprintf('%d,', grupo);
  b_txt = sprintf('%d+', r(grupo));
  fprintf('  verif. %d (vale %d) olha %s: %s = %d -> %s\n', i, valor(i), ...
          g_txt(1:end-1), b_txt(1:end-1), soma, res);
end
p = s * valor';
fprintf('  sindrome [s1 s2 s3] = %s-> %d*1 + %d*2 + %d*4 = %d\n', ...
        sprintf('%d ', s), s(1), s(2), s(3), p);

fprintf('\n===== 5) Correcao (hamming_dec) =====\n');
if isempty(pos_corr)
  fprintf('  sindrome 0: nada a corrigir\n');
else
  fprintf('  inverte o bit da posicao %d\n', pos_corr);
end
fprintf('  recebido :%s\n', lampadas(r));
fprintf('  corrigido:%s\n', lampadas(rc));
fprintf('            %s\n', marcas(pos_corr, '*'));
fprintf('  enviado  :%s\n', lampadas(c));

fprintf('\n===== 6) Resultado =====\n');
fprintf('  dados enviados     (posicoes 3 5 6 7): %s\n', sprintf('%d ', d));
fprintf('  dados decodificados(posicoes 3 5 6 7): %s\n', sprintf('%d ', d_hat));
if isequal(d_hat, d)
  fprintf('  -> CORRETO\n\n');
else
  fprintf('  -> ERRADO: %d erros eh mais do que o codigo corrige (limite: 1 por palavra)\n\n', ...
          length(err));
end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Funcoes auxiliares de impressao              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function s = lampadas(b)
% desenha os 7 bits como lampadas, 3 colunas por bit
s = '';
for k = 1:length(b)
  if b(k), s = [s '  ●']; else, s = [s '  ○']; end
end
end

function s = marcas(pos, simbolo)
% linha com um simbolo embaixo das posicoes indicadas
s = repmat(' ', 1, 21);
s(3*pos) = simbolo;
end
