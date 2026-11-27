function txt = bits_texto(bits)
%%%%%%%%%%%%%%%%%%%%%%  Vetor de bits -> texto   %%%%%%%%%%%%%%%%%%%%%%%%%%
%   bits -- 8 bits por caractere, bit menos significativo primeiro
%           (bits que nao completam um byte no final sao descartados)
%   txt  -- texto correspondente
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
bits = double(bits(:)');
n = floor(length(bits)/8);
B = reshape(bits(1:8*n), 8, n)';
txt = char((B * 2.^(0:7)')');
end
