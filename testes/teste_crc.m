%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Teste isolado da deteccao de erros: CRC-16 (z^16 + z^15 + z^2 + 1)
%
%  Teste em SOFTWARE (sem canal acustico): os erros sao introduzidos de
%  forma controlada, invertendo bits escolhidos, para que o resultado seja
%  reproduzivel.
%
%  Quadro de teste: [tamanho | "ORA BOLAS" | CRC] = 96 bits, no formato do
%  transmissor (comparado com transmissor.m no item 0).
%
%  0) Quadro gerado aqui == quadro do transmissor; sem erro -> CRC OK
%  1) Exemplo: 1 bit invertido -> erro detectado
%  2) Todos os padroes de 1 erro e de 2 erros (exaustivo)
%  3) Rajadas de ate 16 bits (aleatorias)
%  4) Numero impar de erros (aleatorio)
%  5) Limite: padrao de erro igual ao polinomio gerador -> NAO detectado
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear; clc;
addpath(fullfile(fileparts(mfilename('fullpath')), '..'));

passou = true;
txt_crc = {'OK', 'ERRO DETECTADO'};   % indexado por err + 1
txt_res = {'FALHOU', 'PASSOU'};       % indexado por passou + 1

msg = 'ORA BOLAS';
quadro = crc_gen(texto_bits([char(length(msg)) msg]));
N = length(quadro);
rng(1);

%% 0) Consistencia com o transmissor e quadro sem erro
fprintf('===== 0) Quadro sem erros =====\n');
[~, ~, fluxos_tx] = transmissor({msg}, 100, 2000, 8000);
quadro_tx = fluxos_tx{1};   % fluxo com CRC, antes do Hamming
[~, err] = crc_check(quadro);
fprintf('Quadro (%d bits): %s\n', N, sprintf('%d', quadro));
fprintf('Igual ao quadro do transmissor: %d | CRC: %s\n', ...
        isequal(quadro, quadro_tx), txt_crc{err+1});
passou = passou && isequal(quadro, quadro_tx) && ~err;

%% 1) Exemplo com 1 bit invertido
fprintf('\n===== 1) Exemplo: bit 12 invertido (dentro do "O") =====\n');
rx = quadro; rx(12) = 1 - rx(12);
[dados, err] = crc_check(rx);
fprintf('Mensagem recebida: "%s" | CRC: %s\n', bits_texto(dados(9:end)), txt_crc{err+1});
passou = passou && err;

%% 2) Exaustivo: 1 e 2 erros
det1 = 0;
for p = 1:N
  rx = quadro; rx(p) = 1 - rx(p);
  [~, err] = crc_check(rx);
  det1 = det1 + err;
end
pares = nchoosek(1:N, 2);
det2 = 0;
for k = 1:size(pares,1)
  rx = quadro; rx(pares(k,:)) = 1 - rx(pares(k,:));
  [~, err] = crc_check(rx);
  det2 = det2 + err;
end

%% 3) Rajadas de comprimento 2..16 (primeiro e ultimo bit da rajada errados)
n_raj = 2000; det3 = 0;
for k = 1:n_raj
  L = randi([2 16]);
  ini = randi(N - L + 1);
  e = [1, randi([0 1], 1, L-2), 1];         % padrao da rajada
  rx = quadro;
  rx(ini:ini+L-1) = xor(rx(ini:ini+L-1), e);
  [~, err] = crc_check(rx);
  det3 = det3 + err;
end

%% 4) Numero impar de erros em posicoes aleatorias
n_imp = 2000; det4 = 0;
for k = 1:n_imp
  w = 2*randi([1 12]) - 1;                  % 1, 3, 5, ..., 23 erros
  p = randperm(N, w);
  rx = quadro; rx(p) = 1 - rx(p);
  [~, err] = crc_check(rx);
  det4 = det4 + err;
end

fprintf('\n===== 2) 3) 4) Deteccao com erros introduzidos =====\n');
fprintf('Padrao de erro            | Casos | Detectados\n');
fprintf('1 bit (todas as posicoes) | %5d | %5d\n', N, det1);
fprintf('2 bits (todos os pares)   | %5d | %5d\n', size(pares,1), det2);
fprintf('Rajadas de 2 a 16 bits    | %5d | %5d\n', n_raj, det3);
fprintf('Numero impar de bits      | %5d | %5d\n', n_imp, det4);
passou = passou && det1 == N && det2 == size(pares,1) && det3 == n_raj && det4 == n_imp;

%% 5) Limite: erro que e' multiplo do polinomio gerador
fprintf('\n===== 5) Limite: erro igual ao polinomio gerador =====\n');
G = [1 1 0 0 0 0 0 0 0 0 0 0 0 0 1 0 1];     % z^16 + z^15 + z^2 + 1 (17 bits)
ini = 9;                                    % comeca apos o byte de tamanho
rx = quadro;
rx(ini:ini+16) = xor(rx(ini:ini+16), G);    % 4 bits invertidos
[dados, err] = crc_check(rx);
fprintf('Bits invertidos: %s\n', sprintf('%d ', find(rx ~= quadro)));
fprintf('ASCII enviado: %s | ASCII recebido: %s | CRC: %s\n', ...
        sprintf('%d ', double(msg)), sprintf('%d ', double(bits_texto(dados(9:end)))), txt_crc{err+1});
fprintf('O CRC nao detecta erros cujo padrao e'' multiplo de g(z).\n');
fprintf('Garante: todo erro de 1 ou 2 bits, numero impar de bits e rajadas de ate 16 bits.\n');
passou = passou && ~err && ~isequal(rx, quadro);

fprintf('\n===== RESULTADO: %s =====\n', txt_res{passou+1});
