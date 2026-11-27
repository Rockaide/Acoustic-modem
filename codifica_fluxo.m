function [c, quadro] = codifica_fluxo(txt)
%%%%%%%%%%%%%%%%%%%%%%  Codificacao de um fluxo   %%%%%%%%%%%%%%%%%%%%%%%%%
%   txt    -- texto do fluxo (ate 255 caracteres)
%
%   c      -- bits codificados, prontos para o MUX
%   quadro -- bits protegidos pelo CRC, antes do Hamming:
%             [tamanho (8) | dados (8*n) | CRC (16)]
%
% Ordem das operacoes (o receptor desfaz na ordem inversa):
%   1) texto -> bits, com um byte de tamanho no inicio
%   2) CRC-16 sobre [tamanho | dados]           (deteccao)
%   3) Hamming (7,4) sobre [tamanho | dados | CRC] (correcao)
% Assim, no receptor, o Hamming tenta corrigir os erros primeiro e o CRC
% verifica o resultado: se ainda houver erro, o fluxo e' rejeitado.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

txt = char(txt);
if length(txt) > 255
  error('codifica_fluxo: o fluxo tem mais de 255 caracteres');
end

quadro = crc_gen(texto_bits([char(length(txt)) txt]));
c = hamming_enc(quadro);   % 8*(n+1)+16 e' multiplo de 4: sem preenchimento

end
