%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
parametros; % MODO, msg, RB, Fp, Fa (ver parametros.m)

OCTAVE = exist('OCTAVE_VERSION', 'builtin') ~= 0; % 1 no Octave, 0 no MATLAB

if OCTAVE == 1
  pkg load signal;
end

ytx = transmissor(msg, RB, Fp, Fa, MODO);

disp(['Tamanho do sinal: ' num2str(length(ytx)) ' amostras (' ...
      num2str(length(ytx)/Fa, '%.2f') ' s)'])

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Transmissao do sinal usando a placa de som        %
if OCTAVE == 1
    soundsc(ytx,Fa);
else % MATLAB
    p = audioplayer(ytx, Fa);
    play(p);
end

% grafico do sinal transmitido
t = (0:length(ytx) - 1)/Fa;
stem(t,ytx);



