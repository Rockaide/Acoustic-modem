function r = tabela_bits(esp, rec, cor)
%%%%%%%%%%%%%%%%%%%  Tabela de bits por palavra de Hamming  %%%%%%%%%%%%%%%
%   esp -- bits esperados no canal (mensagem de parametros.m codificada)
%   rec -- bits que chegaram do canal, antes da correcao
%   cor -- bits depois da correcao do Hamming (palavras corrigidas,
%          codificadas de novo com hamming_enc para alinhar com rec)
%
%   r   -- struct com as contagens (todas em bits):
%          .n        bits esperados
%          .canal    erros do canal: recebido diferente do esperado
%          .hamming  bits que o Hamming inverteu
%          .certos   inversoes que consertaram um erro do canal
%          .errados  inversoes em bits que estavam certos (Hamming enganado
%                    por 2 ou mais erros na mesma palavra)
%          .restam   erros depois da correcao: corrigido diferente do esperado
%          .E .R .C  bits esperados, recebidos e corrigidos (NaN = nao chegou)
%          .m_canal .m_certos .m_errados .m_restam -- as mesmas contagens,
%                    bit a bit (vetores logicos)
%
% Uma linha por palavra de Hamming (7 bits):
%   coluna Canal  : 'x' = bit recebido diferente do esperado
%   coluna Hamming: 'h' = Hamming inverteu e acertou o bit
%                   '!' = Hamming inverteu um bit que estava certo
%   '-' = bit que nao chegou
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

E = double(esp(:)');
N = numel(E);
R = alinha(rec, N);
C = alinha(cor, N);

canal  = R ~= E;                          % NaN (nao chegou) conta como erro
inv    = ~isnan(R) & ~isnan(C) & (R ~= C);
certos = inv & canal;
errados = inv & ~canal;
restam = C ~= E;

r.n = N;
r.canal = sum(canal);
r.hamming = sum(inv);
r.certos = sum(certos);
r.errados = sum(errados);
r.restam = sum(restam);
% vetores bit a bit (usados por grafico_bits.m)
r.E = E; r.R = R; r.C = C;
r.m_canal = canal; r.m_certos = certos; r.m_errados = errados; r.m_restam = restam;

fprintf('Pal. | Esperado | Recebido | Corrigido | Canal   | Hamming\n');
for p = 1:ceil(N/7)
  idx = (p-1)*7+1 : min(p*7, N);
  mc = repmat('.', 1, numel(idx));
  mc(canal(idx)) = 'x';
  mh = repmat('.', 1, numel(idx));
  mh(certos(idx)) = 'h';
  mh(errados(idx)) = '!';
  fprintf('%4d | %-8s | %-8s | %-9s | %-7s | %s\n', p, ...
          bits_str(E(idx)), bits_str(R(idx)), bits_str(C(idx)), mc, mh);
end
fprintf('Canal: x = recebido diferente do esperado | Hamming: h = inverteu e acertou, ! = inverteu um bit certo\n');

end

function v = alinha(b, N)
% vetor de tamanho N; NaN onde o bit nao existe
v = nan(1, N);
b = double(b(:)');
n = min(N, numel(b));
v(1:n) = b(1:n);
end

function s = bits_str(v)
s = repmat('-', 1, numel(v));
ok = ~isnan(v);
s(ok) = char('0' + v(ok));
end
