%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Demonstracao das MATRIZES usadas em hamming_dec.m
%
%  Mensagem curta de 12 bits = 3 palavras de dados. Cada linha das
%  matrizes e' uma palavra. Erros introduzidos:
%    palavra 1 -> posicao 5 | palavra 2 -> nenhum | palavra 3 -> posicao 2
%  (altere 'dados' e 'err' abaixo para testar outros casos)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear; clc;
addpath(fullfile(fileparts(mfilename('fullpath')), '..'));

dados = [1 0 1 1   0 1 1 0   1 1 0 0];
err   = [5, 0, 2];            % posicao do erro em cada palavra (0 = sem erro)

H = [1 0 1 0 1 0 1;
     0 1 1 0 0 1 1;
     0 0 0 1 1 1 1];

c = hamming_enc(dados);       % 21 bits enviados
rx = c;
for k = 1:length(err)
  if err(k) > 0
    i = (k-1)*7 + err(k);
    rx(i) = 1 - rx(i);
  end
end

fprintf('Recebido (vetor de %d bits):\n  %s\n\n', length(rx), sprintf('%d', rx));

% --- Passo 1: vetor -> matriz, uma palavra por linha
R = reshape(rx, 7, [])';
fprintf('PASSO 1: R = reshape(rx, 7, [])''   (uma palavra recebida por linha)\n');
fprintf('             pos: 1 2 3 4 5 6 7\n');
for k = 1:size(R,1)
  fprintf('  palavra %d :    %s\n', k, sprintf('%d ', R(k,:)));
end

% --- Passo 2: H transposta
fprintf('\nPASSO 2: H''  (7x3: linha k = posicao k em binario; coluna = verificacao)\n');
fprintf('             v1 v2 v3\n');
for k = 1:7
  fprintf('  pos %d :    %s\n', k, sprintf(' %d ', H(:,k)));
end

% --- Passo 3: contagens e sindrome
cont = R*H';
S = mod(cont, 2);
fprintf('\nPASSO 3: R*H''  (quantos 1s cada verificacao ve)  ->  mod 2 = S (sindrome)\n');
fprintf('              v1 v2 v3          s1 s2 s3\n');
for k = 1:size(R,1)
  fprintf('  palavra %d :  %s  -> mod 2 ->  %s\n', k, ...
          sprintf(' %d ', cont(k,:)), sprintf(' %d ', S(k,:)));
end

% --- Passo 4: sindrome -> posicao
pos = S*[1; 2; 4];
fprintf('\nPASSO 4: pos = S*[1; 2; 4]   (sindrome lida como numero binario)\n');
for k = 1:size(R,1)
  fprintf('  palavra %d :  %d*1 + %d*2 + %d*4 = %d', k, S(k,1), S(k,2), S(k,3), pos(k));
  if pos(k) == 0, fprintf('   (sem erro)\n'); else, fprintf('   (erro na posicao %d)\n', pos(k)); end
end

% --- Passo 5: correcao
Rc = R;
for k = 1:size(R,1)
  if pos(k) > 0
    Rc(k,pos(k)) = 1 - Rc(k,pos(k));
  end
end
fprintf('\nPASSO 5: inverte R(k, pos(k)) em cada palavra com erro   (* = bit invertido)\n');
fprintf('             pos: 1 2 3 4 5 6 7\n');
for k = 1:size(R,1)
  m = repmat(' ', 1, 14);
  if pos(k) > 0, m(2*pos(k)) = '*'; end
  fprintf('  palavra %d :    %s   antes\n', k, sprintf('%d ', R(k,:)));
  fprintf('                 %s   depois\n', sprintf('%d ', Rc(k,:)));
  fprintf('                %s\n', m);
end

% --- Passo 6: extrai dados
Dd = Rc(:, [3 5 6 7]);
fprintf('PASSO 6: R(:, [3 5 6 7])   (so as colunas de dados)\n');
fprintf('             d1 d2 d3 d4\n');
for k = 1:size(Dd,1)
  fprintf('  palavra %d : %s\n', k, sprintf(' %d ', Dd(k,:)));
end
bits = reshape(Dd', 1, []);
fprintf('\nPASSO 7: reshape(..., 1, [])  -> volta a ser vetor\n');
fprintf('  decodificado: %s\n', sprintf('%d', bits));
fprintf('  enviado     : %s\n', sprintf('%d', dados));
fprintf('  iguais: %d\n', isequal(bits, dados));
fprintf('  (hamming_dec retorna o mesmo: %d)\n', isequal(hamming_dec(rx), dados));
