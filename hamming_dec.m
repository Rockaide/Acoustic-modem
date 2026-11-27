function [bits, n_corr, pos_corr] = hamming_dec(c, n_bits)
%%%%%%%%%%%%%%%%%%%%%%  Decodificador de Hamming (7,4)   %%%%%%%%%%%%%%%%%%
%   c        -- bits recebidos (palavras de 7 bits, ver hamming_enc.m)
%   n_bits   -- (opcional) numero de bits de dados originais; remove o
%               preenchimento colocado pelo codificador
%
%   bits     -- bits de dados decodificados
%   n_corr   -- numero de palavras em que um bit foi corrigido
%   pos_corr -- indices (em c) dos bits que foram invertidos na correcao
%
% Para cada palavra r, calcula a sindrome s = H*r' (modulo 2). As colunas
% de H sao os numeros 1..7 em binario, entao s lida em binario e' a
% posicao do bit errado (s = 0 -> nenhum erro detectado).
%
% Limite do codigo: distancia minima 3 -> corrige 1 erro por palavra de
% 7 bits. Com 2 erros na mesma palavra a sindrome aponta para um terceiro
% bit e a palavra e' "corrigida" para o valor errado (erro nao percebido
% pelo Hamming; por isso o CRC continua sendo verificado depois).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Matriz de verificacao de paridade H (3x7): coluna k = k em binario
% (primeira linha = bit menos significativo)
H = [1 0 1 0 1 0 1;
     0 1 1 0 0 1 1;
     0 0 0 1 1 1 1];

c = double(c(:)');
n_extra = mod(length(c), 7);
if n_extra ~= 0                             % quadro truncado: descarta a
  c = c(1:end-n_extra);                     % palavra incompleta do final
end

R = reshape(c, 7, [])';                     % uma palavra recebida por linha
S = mod(R*H', 2);                           % sindromes (uma por linha)
pos = S*[1; 2; 4];                          % posicao do erro (0 = sem erro)

% correcao: inverte o bit indicado pela sindrome em cada palavra
w = find(pos > 0);                          % palavras corrigidas
for k = w'
  R(k, pos(k)) = 1 - R(k, pos(k));
end
n_corr = length(w);
pos_corr = ((w - 1)*7 + pos(w))';           % indices no vetor c

% extrai os bits de dados (posicoes 3, 5, 6, 7)
bits = reshape(R(:, [3 5 6 7])', 1, []);

if nargin >= 2 && n_bits < length(bits)
  bits = bits(1:n_bits);                    % remove o preenchimento
end

end
