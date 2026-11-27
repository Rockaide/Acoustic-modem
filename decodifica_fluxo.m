function [txt, err_crc, n_corr, quadro, n_cod] = decodifica_fluxo(c)
%%%%%%%%%%%%%%%%%%%%%%  Decodificacao de um fluxo   %%%%%%%%%%%%%%%%%%%%%%%
%   c       -- bits do fluxo vindos do DEMUX (pode ter bits sobrando no
%              final: preenchimento do TDM, preambulo final, ruido)
%
%   txt     -- texto recuperado (so e' confiavel se err_crc == 0)
%   err_crc -- 1 se o fluxo foi rejeitado pelo CRC (ou chegou incompleto)
%   n_corr  -- numero de palavras de 7 bits corrigidas pelo Hamming
%   quadro  -- bits apos a correcao: [tamanho | dados | CRC]
%   n_cod   -- numero de bits codificados que o fluxo ocupa
%
% Ordem inversa a de codifica_fluxo.m:
%   1) Hamming nas 2 primeiras palavras -> byte de tamanho n
%   2) Hamming no fluxo inteiro: 7*(8*(n+1)+16)/4 bits
%   3) CRC: se a correcao nao bastou, o fluxo e' rejeitado
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

c = double(c(:)');
txt = ''; err_crc = 1; n_corr = 0; quadro = []; n_cod = 0;

if length(c) < 14                           % nem o byte de tamanho chegou
  return;
end

% 1) byte de tamanho (primeiras 2 palavras de Hamming = 8 bits)
n = hamming_dec(c(1:14)) * 2.^(0:7)';       % bit menos significativo primeiro

% 2) correcao de erros no fluxo inteiro
n_quadro = 8*(n+1) + 16;                    % bits antes do Hamming
n_cod = n_quadro/4*7;                       % bits depois do Hamming
if length(c) < n_cod                        % fluxo truncado: decodifica o
  n_cod = floor(length(c)/7)*7;             % que chegou, mas rejeita
  [quadro, n_corr] = hamming_dec(c(1:n_cod));
  txt = bits_texto(quadro(9:end));
  return;
end
[quadro, n_corr] = hamming_dec(c(1:n_cod), n_quadro);

% 3) deteccao de erros
[dados, err_crc] = crc_check(quadro);
err_crc = double(err_crc ~= 0);
txt = bits_texto(dados(9:end));

end
