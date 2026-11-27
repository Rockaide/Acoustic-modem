function fluxos = tdm_demux(bits, n_fluxos, tam_slot)
%%%%%%%%%%%%%%%%%%%%%%  Demultiplexador TDM   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   bits     -- bits recebidos a partir do inicio do quadro TDM
%   n_fluxos -- numero de fluxos multiplexados
%   tam_slot -- (opcional) bits por slot; padrao 7, igual ao tdm_mux.m
%
%   fluxos   -- cell array {f1, f2, ...}: o fluxo k recebe o k-esimo slot
%               de cada rodada. Bits que nao completam uma rodada no final
%               sao descartados. Cada fluxo pode conter bits de
%               preenchimento (e do preambulo final) depois do fim dos
%               dados; quem remove e' decodifica_fluxo.m, pelo tamanho.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if nargin < 3
  tam_slot = 7;
end

bits = double(bits(:)');
n_rodadas = floor(numel(bits)/(n_fluxos*tam_slot));
B = reshape(bits(1:n_rodadas*n_fluxos*tam_slot), tam_slot, n_fluxos, n_rodadas);

fluxos = cell(1, n_fluxos);
for k = 1:n_fluxos
  fluxos{k} = reshape(B(:, k, :), 1, []);
end

end
