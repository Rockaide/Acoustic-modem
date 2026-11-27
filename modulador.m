function [y, quadro] = modulador(bits, RB, Fp, Fa)
%%%%%%%%%%%%%%%%%%%%%%  Modulador BPSK (camada do modem)   %%%%%%%%%%%%%%%%
%   bits   -- bits a transmitir (quadro TDM ou um fluxo do FDM)
%   RB     -- Taxa de bits
%   Fp     -- Frequencia da portadora
%   Fa     -- Frequencia de amostragem da placa de som
%
%   y      -- Sinal modulado (amostras de audio, vetor linha)
%   quadro -- Quadro completo em bits (PRE | SFD | bits | PRE)
%
% Enquadramento -> codificacao polar -> cosseno levantado -> BPSK.
% Trecho do transmissor do codigo-base, sem alteracoes no processamento.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

OCTAVE = exist('OCTAVE_VERSION', 'builtin') ~= 0; % 1 no Octave, 0 no MATLAB
if OCTAVE == 1
pkg load signal;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Preambulo do quadro                           %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
PRE = [ones(1,10) upsample(ones(1,15),2)];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Marcador de inicio do quadro  (SFD)           %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
SFD = [1 1 0 0 1 1 1 0 0 0 1 1 1 1 0 0 0 0 1 1 1 0 0 0 1 1 0 0 1 0 1 0];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Enquadramento                             %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
quadro = [PRE SFD double(bits(:)') PRE];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Codificacao polar em banda base             %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
s = [-1,1];
y = s(quadro+1);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Filtragem para formatacao de pulso          %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
r = 0.5;                              % Fator de decaimento (roll-off)
if OCTAVE == 1
RB_f = Fa/floor(Fa/RB);               % Ajuste da taxa de bits
num = rcosine(RB_f,Fa,'default',r);   % Projeto do filtro RC (raised-cosine filter)
y = rcosflt(y,RB_f,Fa,'filter',num)'; % Filtragem RC
else % MATLAB
sps = floor(Fa/RB);
h = rcosdesign(r, 6, sps);      % Raised cosine FIR filter design
%fvtool(h, 'Analysis', 'impulse')   % Visualize the filter
y = upfirdn(y, h, sps);
%plot(x)
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Modulacao em Banda Passante                     %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
t = (0:length(y) - 1)/Fa;
y = y.*cos(2*pi*Fp*t);              % Modulacao BPSK

end
