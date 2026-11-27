% Teste por simulacao: o sinal do transmissor vai direto ao receptor,
% sem canal acustico. Usa o MODO e os demais valores de parametros.m.
parametros;
disp([MODO ': fluxos transmitidos "' msg{1} '" e "' msg{2} '"']);
[ytx, cod_tx, fluxos_tx] = transmissor(msg, RB, Fp, Fa, MODO);
[txt, err_crc, fluxos_rx, cod_rx] = receptor_2(ytx', RB, Fp, Fa, MODO, numel(msg));

for k = 1:numel(msg)
    compara_bits(cod_tx{k}, cod_rx{k}(1:min(end, numel(cod_tx{k}))));
    disp(['Fluxo ' num2str(k) ' recebido: "' txt{k} '" (err_crc = ' num2str(err_crc(k)) ')']);
end

