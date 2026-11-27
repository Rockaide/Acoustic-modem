%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Teste isolado da correcao de erros: Hamming (7,4)
%
%  Teste em SOFTWARE (sem canal acustico): os erros sao introduzidos de
%  forma controlada, invertendo bits escolhidos, para que o resultado seja
%  reproduzivel.
%
%  1) Exemplo passo a passo com uma palavra
%  2) Teste exaustivo: todas as 16 palavras x todos os padroes de 1 erro
%  3) Teste exaustivo: todas as 16 palavras x todos os padroes de 2 erros
%     (limite do codigo)
%  4) Mensagem "OLA": 1 erro em CADA palavra -> mensagem recuperada
%  5) Mensagem "OLA": 2 erros em UMA palavra -> Hamming falha, CRC detecta
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear; clc;
addpath(fullfile(fileparts(mfilename('fullpath')), '..'));

passou = true;
txt_crc = {'OK', 'ERRO DETECTADO'};   % indexado por err_crc + 1
txt_res = {'FALHOU', 'PASSOU'};      % indexado por passou + 1

%% 1) Exemplo passo a passo
fprintf('===== 1) Exemplo com uma palavra =====\n');
d = [1 0 1 1];                       % d1 d2 d3 d4
c = hamming_enc(d);
r = c; r(5) = 1 - r(5);              % erro introduzido na posicao 5
H = [1 0 1 0 1 0 1; 0 1 1 0 0 1 1; 0 0 0 1 1 1 1];
s = mod(H*r', 2)';
[d_hat, n_corr, pos] = hamming_dec(r);
fprintf('Dados           : %s\n', sprintf('%d', d));
fprintf('Palavra (p1 p2 d1 p3 d2 d3 d4): %s\n', sprintf('%d', c));
fprintf('Recebida (erro na posicao 5)  : %s\n', sprintf('%d', r));
fprintf('Sindrome [s1 s2 s3] = %s -> posicao %d\n', sprintf('%d', s), s*[1;2;4]);
fprintf('Dados decodificados : %s (corrigido bit %d)\n', sprintf('%d', d_hat), pos);
ok = isequal(d_hat, d) && n_corr == 1 && pos == 5;
passou = passou && ok;

%% 2) e 3) Testes exaustivos com 1 e 2 erros por palavra
D = mod(floor((0:15)' * 2.^(-(0:3))), 2);   % as 16 palavras de dados
pares = nchoosek(1:7, 2);                   % os 21 padroes de 2 erros

ok1 = 0; tot1 = 0;
ok2 = 0; tot2 = 0;
for k = 1:16
  c = hamming_enc(D(k,:));
  for p = 1:7                               % 1 erro
    r = c; r(p) = 1 - r(p);
    tot1 = tot1 + 1;
    ok1 = ok1 + isequal(hamming_dec(r), D(k,:));
  end
  for p = 1:size(pares,1)                   % 2 erros
    r = c; r(pares(p,:)) = 1 - r(pares(p,:));
    tot2 = tot2 + 1;
    ok2 = ok2 + isequal(hamming_dec(r), D(k,:));
  end
end
% palavras sem erro tambem devem passar intactas
ok0 = 0;
for k = 1:16
  ok0 = ok0 + isequal(hamming_dec(hamming_enc(D(k,:))), D(k,:));
end

fprintf('\n===== 2) e 3) Testes exaustivos =====\n');
fprintf('Erros/palavra | Casos | Dados recuperados\n');
fprintf('      0       | %5d | %5d\n', 16, ok0);
fprintf('      1       | %5d | %5d\n', tot1, ok1);
fprintf('      2       | %5d | %5d\n', tot2, ok2);
fprintf('Limite: corrige 1 erro por palavra de 7 bits (distancia minima 3).\n');
fprintf('Com 2 erros a sindrome aponta para outro bit e a palavra sai errada.\n');
passou = passou && ok0 == 16 && ok1 == tot1 && ok2 == 0;

%% 4) Mensagem "OLA" (quadro com tamanho + dados + CRC, como no transmissor)
fprintf('\n===== 4) "OLA": 1 erro em cada palavra de 7 bits =====\n');
msg = 'OLA';
quadro = crc_gen(texto_bits([char(length(msg)) msg]));   % 48 bits
cod = hamming_enc(quadro);                               % 84 bits = 12 palavras
n_pal = length(cod)/7;

rng(1);
pos_err = (0:n_pal-1)*7 + randi(7, 1, n_pal);  % uma posicao aleatoria por palavra
rx = cod; rx(pos_err) = 1 - rx(pos_err);

[dec, n_corr, pos_corr] = hamming_dec(rx, length(quadro));
[dados, err_crc] = crc_check(dec);
fprintf('Bits codificados: %d (%d palavras), erros introduzidos: %d\n', ...
        length(cod), n_pal, length(pos_err));
fprintf('Posicoes com erro : %s\n', sprintf('%d ', pos_err));
fprintf('Posicoes corrigidas: %s\n', sprintf('%d ', pos_corr));
fprintf('Erros restantes apos Hamming: %d | CRC: %s | Mensagem: "%s"\n', ...
        sum(dec ~= quadro), txt_crc{err_crc+1}, bits_texto(dados(9:end)));
ok = isequal(dec, quadro) && ~err_crc && isequal(sort(pos_corr), pos_err);
passou = passou && ok;

%% 5) Mensagem "OLA" com 2 erros na mesma palavra
fprintf('\n===== 5) "OLA": 2 erros na palavra 3 (limite do codigo) =====\n');
pos_err = 2*7 + [2 6];                         % posicoes 2 e 6 da 3a palavra
rx = cod; rx(pos_err) = 1 - rx(pos_err);
[dec, n_corr, pos_corr] = hamming_dec(rx, length(quadro));
[dados, err_crc] = crc_check(dec);
fprintf('Erros introduzidos nas posicoes: %s\n', sprintf('%d ', pos_err));
fprintf('Hamming "corrigiu" a posicao   : %s\n', sprintf('%d ', pos_corr));
fprintf('Erros restantes apos Hamming: %d | CRC: %s | Mensagem: "%s"\n', ...
        sum(dec ~= quadro), txt_crc{err_crc+1}, bits_texto(dados(9:end)));
ok = sum(dec ~= quadro) > 0 && err_crc;
passou = passou && ok;

fprintf('\n===== RESULTADO: %s =====\n', txt_res{passou+1});
