function c = hamming_enc(bits)
%%%%%%%%%%%%%%%%%%%%%%  Codificador de Hamming (7,4)   %%%%%%%%%%%%%%%%%%%%
%   bits -- vetor de bits (0/1) a ser protegido
%   c    -- bits codificados: cada grupo de 4 bits de dados vira uma
%           palavra de 7 bits. Se length(bits) nao for multiplo de 4,
%           completa com zeros no final (o decodificador remove o
%           preenchimento se receber o numero de bits original).
%
% Ordem dos bits na palavra (posicoes 1 a 7):  p1 p2 d1 p3 d2 d3 d4
%   p1 = d1 xor d2 xor d4   (verifica as posicoes 1,3,5,7)
%   p2 = d1 xor d3 xor d4   (verifica as posicoes 2,3,6,7)
%   p3 = d2 xor d3 xor d4   (verifica as posicoes 4,5,6,7)
% Com essa ordem, a sindrome calculada no receptor e' diretamente a
% posicao do bit errado (ver hamming_dec.m).
%
% Implementacao propria (sem toolbox), igual no MATLAB e no Octave.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Matriz geradora G (4x7): linha k = palavra-codigo do bit de dado d_k
G = [1 1 1 0 0 0 0;    % d1 -> p1, p2, posicao 3
     1 0 0 1 1 0 0;    % d2 -> p1, p3, posicao 5
     0 1 0 1 0 1 0;    % d3 -> p2, p3, posicao 6
     1 1 0 1 0 0 1];   % d4 -> p1, p2, p3, posicao 7

bits = double(bits(:)');                    % garante vetor linha
n_pad = mod(-length(bits), 4);              % bits de preenchimento
bits = [bits zeros(1, n_pad)];

D = reshape(bits, 4, [])';                  % uma palavra de dados por linha
C = mod(D*G, 2);                            % codificacao em modulo 2
c = reshape(C', 1, []);                     % volta para vetor linha

end
