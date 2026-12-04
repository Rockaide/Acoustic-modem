function txt = texto_sem_correcao(c, n_car)
%%%%%%%%%%%%%%%%%%%%%%  Texto de um fluxo SEM correcao   %%%%%%%%%%%%%%%%%%
%   c     -- bits do fluxo como chegaram do canal (palavras de Hamming 7,4)
%   n_car -- (opcional) numero de caracteres a extrair. Se nao for dado,
%            usa o byte de tamanho recebido (tambem sem correcao).
%
%   txt   -- texto obtido lendo so os bits de dados de cada palavra
%            (posicoes 3, 5, 6, 7), sem corrigir nada: mostra o que o canal
%            entregou antes do Hamming. Ver hamming_enc.m e codifica_fluxo.m.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

c = double(c(:)');
n_pal = floor(numel(c)/7);
txt = '';
if n_pal < 2                                % nem o byte de tamanho chegou
  return;
end

R = reshape(c(1:7*n_pal), 7, [])';          % uma palavra por linha
d = reshape(R(:, [3 5 6 7])', 1, []);       % bits de dados, sem correcao

if nargin < 2
  n_car = d(1:8) * 2.^(0:7)';               % byte de tamanho (LSB primeiro)
end
fim = min(8*(n_car + 1), 8*floor(numel(d)/8));
txt = bits_texto(d(9:fim));

end
