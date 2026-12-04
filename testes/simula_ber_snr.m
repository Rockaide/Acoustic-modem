function r = simula_ber_snr(modo, Fp, SNR_dB, N_quadros, msg, RB, Fa)
%%%%%%%%%%%%%%%%%%%%%%  Simulacao de BER x SNR de um modo   %%%%%%%%%%%%%%%%
%   modo      -- 'TDM' ou 'FDM'
%   Fp        -- portadora(s) do modo (TDM: 2000; FDM: [1500 2500])
%   SNR_dB    -- vetor de SNR (dB), potencia media do sinal sobre a do
%                ruido na banda inteira de 0 a Fa/2
%   N_quadros -- quadros simulados por ponto (cada quadro tem 2 fluxos)
%   msg, RB, Fa -- como em parametros.m
%
%   r -- struct com um valor por SNR:
%        .snr        SNR (dB)
%        .ber_canal  BER no canal (antes do Hamming)
%        .ber_ham    BER depois do Hamming ([tamanho | dados | CRC])
%        .aceitos    fluxos aceitos pelo CRC
%        .ruins      fluxos aceitos pelo CRC mas com erro (deveria ser 0)
%        .n_fluxos   fluxos simulados (2*N_quadros)
%        .n_bits     bits de canal simulados
%
% Mesmo procedimento de teste_canal.m: transmissor -> atraso aleatorio de
% 0,1 a 0,2 s -> ruido branco gaussiano -> receptor_2. A semente do gerador
% e' fixada por modo e por SNR, entao cada ponto e' reproduzivel e pode ser
% simulado separadamente (ex.: em paralelo) com o mesmo resultado.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% bits diferentes entre tx e rx; bits que nao chegaram contam como errados
n_cmp = @(tx, rx) min(numel(tx), numel(rx));
nerros = @(tx, rx) sum(tx(1:n_cmp(tx,rx)) ~= rx(1:n_cmp(tx,rx))) + numel(tx) - n_cmp(tx,rx);

[y, cod_tx, fl_tx] = transmissor(msg, RB, Fp, Fa, modo);
P = mean(y.^2);
n_fl = numel(msg);

ns = numel(SNR_dB);
r.snr = SNR_dB(:)';
r.ber_canal = zeros(1, ns); r.ber_ham = zeros(1, ns);
r.aceitos = zeros(1, ns); r.ruins = zeros(1, ns);
r.n_fluxos = n_fl*N_quadros*ones(1, ns); r.n_bits = zeros(1, ns);

for i = 1:ns
  s = SNR_dB(i);
  rng(1000*strcmp(modo, 'FDM') + 100 + round(s));   % semente por modo e SNR
  e_canal = 0; n_canal = 0; e_ham = 0; n_ham = 0;
  for q = 1:N_quadros
    atraso = randi([800 1600]);                       % 0,1 a 0,2 s de silencio
    x = [zeros(1, atraso) y zeros(1, 1600)];
    x = x + sqrt(P/10^(s/10))*randn(size(x));
    [~, txt, err, fl_rx, cod_rx] = evalc('receptor_2(x, RB, Fp, Fa, modo, n_fl)');
    for k = 1:n_fl
      e_canal = e_canal + nerros(cod_tx{k}, cod_rx{k}); n_canal = n_canal + numel(cod_tx{k});
      ek = nerros(fl_tx{k}, fl_rx{k});
      e_ham = e_ham + ek; n_ham = n_ham + numel(fl_tx{k});
      r.aceitos(i) = r.aceitos(i) + ~err(k);
      r.ruins(i) = r.ruins(i) + (~err(k) && ek > 0);
    end
  end
  r.ber_canal(i) = e_canal/n_canal;
  r.ber_ham(i) = e_ham/n_ham;
  r.n_bits(i) = n_canal;
  fprintf('%s | SNR %4d dB | BER canal %.4f | BER Hamming %.4f | aceitos %2d/%2d | aceitos com erro %d\n', ...
          modo, s, r.ber_canal(i), r.ber_ham(i), r.aceitos(i), r.n_fluxos(i), r.ruins(i));
end

end
