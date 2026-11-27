function [bits, n_rodadas] = tdm_mux(fluxos, tam_slot)
%%%%%%%%%%%%%%%%%%%%%%  Multiplexador TDM   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   fluxos    -- cell array com os vetores de bits de cada fluxo {f1, f2, ...}
%   tam_slot  -- (opcional) bits por slot; padrao 7 = uma palavra de Hamming
%
%   bits      -- quadro TDM: rodadas com um slot de cada fluxo, na ordem
%                f1 f2 ... fN | f1 f2 ... fN | ...
%   n_rodadas -- numero de rodadas do quadro
%
% TDM sincrono: o fluxo k ocupa sempre o k-esimo slot de cada rodada, entao
% o receptor identifica cada fluxo pela posicao do slot, sem cabecalho.
% Quando um fluxo acaba antes dos outros, seus slots sao completados com
% zeros (o receptor descarta esses bits pelo tamanho de cada fluxo).
% O tamanho do slot deve ser o mesmo em tdm_demux.m.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if nargin < 2
  tam_slot = 7;
end

N = numel(fluxos);
n_rodadas = 0;
for k = 1:N
  n_rodadas = max(n_rodadas, ceil(numel(fluxos{k})/tam_slot));
end

% B(:, k, r) = slot do fluxo k na rodada r
B = zeros(tam_slot, N, n_rodadas);
for k = 1:N
  f = double(fluxos{k}(:)');
  f = [f zeros(1, n_rodadas*tam_slot - numel(f))];   % preenchimento
  B(:, k, :) = reshape(f, tam_slot, 1, n_rodadas);
end

bits = reshape(B, 1, []);                   % slot -> fluxo -> rodada

end
