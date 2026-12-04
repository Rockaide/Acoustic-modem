%%%%%%%%%%%%%%%%%%%%%%  Parametros do enlace   %%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Usado por tx.m, rx.m e teste.m: transmissor e receptor precisam dos
% mesmos valores. Para trocar a multiplexacao, mude so MODO.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% 'TDM' (divisao no tempo) ou 'FDM' (na frequencia). Se MODO ja existir
% (ex.: passado como parametro para tx('FDM') ou rx('FDM')), ele e' mantido.
if ~exist('MODO', 'var') || isempty(MODO)
    MODO = 'TDM';
end
MODO = upper(MODO);
if ~any(strcmp(MODO, {'TDM', 'FDM'}))
    error('parametros: MODO deve ser ''TDM'' ou ''FDM'' (recebido ''%s'')', MODO);
end

msg = {'MUITAS UNIDADES', 'DE SEXO'};      % um texto por fluxo
RB = 100;                   % taxa de bits (bps), por fluxo no FDM
Fa = 8000;                  % frequencia ou taxa de amostragem

if strcmp(MODO, 'TDM')
    Fp = 2000;              % uma portadora para o quadro TDM
else
    Fp = [4500 6500];       % uma portadora por fluxo; cada fluxo ocupa
                            % (1+r)*RB = 150 Hz em torno da sua portadora
end
