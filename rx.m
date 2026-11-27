clear all; clc;

OCTAVE = exist('OCTAVE_VERSION', 'builtin') ~= 0; % 1 no Octave, 0 no MATLAB

if OCTAVE == 1
pkg load communications;
end

parametros; % MODO, msg, RB, Fp, Fa: os mesmos do tx.m (ver parametros.m)
msg_ref = msg; % fluxos conhecidos enviados pelo tx.m (referencia para a comparacao)

on = 1; % controle se opera ou nao em tempo real

%filename = 'sinal/sinal_rx_manual.wav';
filename = 'sinal/sinal_rx_manual_mic.wav';

if on == 1
    % captura do sinal de audio
    NS = 0;             % nivel de sinal
    NS_min = 0.1;       % nivel de sensibilidade - ajustar conforme necessario
    t_captura = 6;      % tempo de captura do sinal (TDM ~3,1 s; FDM ~2,1 s)

    % Cria o objeto gravador de áudio
    % (Frequência de amostragem = Fa, 16 bits, 1 canal/mono)
    recObj = audiorecorder(Fa, 16, 1);

    while NS < NS_min
        disp('Gravando áudio...');

        % Inicia a gravação e bloqueia o MATLAB até terminar o tempo (t_captura)
        recordblocking(recObj, t_captura);

        % Obtém a matriz de dados do áudio gravado
        y = getaudiodata(recObj);
        disp(NS)
        plot(y);
        if ~isempty(y)
            NS = max(y);
        end
    end

    disp(['Valor de deteccao do sinal: ' num2str(NS)]);


    % salva arquivo com sinal para usar no receptor
    audiowrite(filename, y, Fa);
else
    [y, fs] = audioread(filename);
    plot(y);
end

% demodulacao + DEMUX -> Hamming -> CRC para cada fluxo
[txt, err_crc, fluxos_rx, cod_rx] = receptor_2(y, RB, Fp, Fa, MODO, numel(msg_ref));

% sequencias conhecidas, geradas pelo mesmo transmissor
% (o transmissor so monta os bits e o sinal; quem toca o audio e' o tx.m)
[~, cod_tx, fluxos_tx] = transmissor(msg_ref, RB, Fp, Fa, MODO);

for k = 1:numel(msg_ref)
    % bits do canal, antes da correcao (com CRC e Hamming)
    disp(['=== ' MODO ', fluxo ' num2str(k) ': bits do canal, antes da correcao ===']);
    compara_bits(cod_tx{k}, cod_rx{k}(1:min(end, numel(cod_tx{k}))), 1);
    % depois da correcao do Hamming
    disp(['=== ' MODO ', fluxo ' num2str(k) ': depois da correcao ===']);
    compara_bits(fluxos_tx{k}, fluxos_rx{k});
    if err_crc(k)
        disp(['Fluxo ' num2str(k) ' rejeitado pelo CRC (texto recebido: "' txt{k} '")']);
    else
        disp(['Fluxo ' num2str(k) ' recebido: "' txt{k} '"']);
    end
end

