%%%%%%%%%%%%%%%%%%%%%%  Parametros do enlace   %%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Usado por tx.m, rx.m e teste.m: transmissor e receptor precisam dos
% mesmos valores. Para trocar a multiplexacao, mude so MODO.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

MODO = 'TDM';               % 'TDM' (divisao no tempo) ou 'FDM' (na frequencia)

msg = {'OLA', 'UFSM'};      % um texto por fluxo
RB = 100;                   % taxa de bits (bps), por fluxo no FDM
Fa = 8000;                  % frequencia ou taxa de amostragem

if strcmp(MODO, 'TDM')
    Fp = 2000;              % uma portadora para o quadro TDM
else
    Fp = [1500 2500];       % uma portadora por fluxo; cada fluxo ocupa
                            % (1+r)*RB = 150 Hz em torno da sua portadora
end
