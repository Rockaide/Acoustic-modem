function pasta = pasta_resultado(origem, MODO, instante)
%%%%%%%%%%%%%%%%%%%%%%  Pasta de resultados de uma execucao   %%%%%%%%%%%%
%   origem   -- 'TX' ou 'RX'
%   MODO     -- 'TDM' ou 'FDM'
%   instante -- data/hora da execucao (valor de now)
%
%   pasta    -- resultados/<origem>_<MODO>_<data-hora>/ (criada se preciso)
%
% Cada execucao do tx.m ou do rx.m guarda ali o audio, os graficos, as
% tabelas e o registro do que foi impresso na tela (evidencias do teste).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

raiz = fullfile(fileparts(mfilename('fullpath')), 'resultados');
pasta = fullfile(raiz, sprintf('%s_%s_%s', lower(origem), MODO, ...
                               datestr(instante, 'yyyy-mm-dd_HH-MM-SS')));
if ~exist(pasta, 'dir')
  mkdir(pasta);
end

end
