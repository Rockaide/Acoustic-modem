function bits = texto_bits(txt)
%%%%%%%%%%%%%%%%%%%%%%  Texto -> vetor de bits   %%%%%%%%%%%%%%%%%%%%%%%%%%
%   txt  -- texto (ou vetor de valores 0..255)
%   bits -- 8 bits por caractere, bit menos significativo primeiro
%           (mesma convencao de de2bi usada no transmissor)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
v = double(char(txt));
v = v(:);
B = mod(floor(v * 2.^(-(0:7))), 2);         % uma linha por caractere, LSB primeiro
bits = reshape(B', 1, []);
end
