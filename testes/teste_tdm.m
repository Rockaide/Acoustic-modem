%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Teste da multiplexacao: TDM sincrono com slots de 7 bits
%
%  Teste em SOFTWARE (sem canal acustico), direto nos vetores de bits.
%
%  1) Exemplo: dois fluxos curtos, mostrando a ordem dos slots
%  2) "OLA" e "UFSM" (tamanhos diferentes): MUX -> DEMUX -> cada fluxo
%     comparado com o seu original, sem troca entre fluxos
%  3) Bits sobrando depois do quadro (preambulo final, ruido): ignorados
%  4) Erros nos fluxos multiplexados: 1 bit errado em CADA slot
%     -> Hamming corrige, CRC OK nos dois fluxos
%  5) 2 bits errados em UM slot do fluxo 2
%     -> so o fluxo 2 e' rejeitado pelo CRC; o fluxo 1 chega intacto
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear; clc;
addpath(fullfile(fileparts(mfilename('fullpath')), '..'));

passou = true;
txt_crc = {'OK', 'REJEITADO'};       % indexado por err_crc + 1
txt_res = {'FALHOU', 'PASSOU'};      % indexado por passou + 1

%% 1) Exemplo com dois fluxos curtos
fprintf('===== 1) Exemplo: slots de 7 bits =====\n');
a = ones(1, 14);                     % fluxo 1: 2 slots de "1"
b = zeros(1, 21);                    % fluxo 2: 3 slots de "0"
[q, n_rod] = tdm_mux({a, b});
fprintf('Fluxo 1: %d bits | Fluxo 2: %d bits | %d rodadas\n', numel(a), numel(b), n_rod);
for r = 1:n_rod
  s = q((r-1)*14 + (1:14));
  fprintf('  rodada %d: [%s | %s]\n', r, sprintf('%d', s(1:7)), sprintf('%d', s(8:14)));
end
fprintf('  (a 3a rodada do fluxo 1 e'' preenchimento com zeros)\n');
d = tdm_demux(q, 2);
ok = isequal(d{1}(1:14), a) && isequal(d{2}, b);
passou = passou && ok;

%% 2) "OLA" e "UFSM"
fprintf('\n===== 2) "OLA" e "UFSM": MUX -> DEMUX =====\n');
msg = {'OLA', 'UFSM'};
for k = 1:2
  [cod{k}, quad{k}] = codifica_fluxo(msg{k});
end
q = tdm_mux(cod);
d = tdm_demux(q, 2);
fprintf('Bits codificados: fluxo 1 = %d, fluxo 2 = %d | quadro TDM = %d bits\n', ...
        numel(cod{1}), numel(cod{2}), numel(q));
for k = 1:2
  [txt, err] = decodifica_fluxo(d{k});
  fprintf('Fluxo %d: "%s" | CRC: %s | igual ao original: %d\n', ...
          k, txt, txt_crc{err+1}, strcmp(txt, msg{k}));
  passou = passou && strcmp(txt, msg{k}) && ~err;
end

%% 3) Bits sobrando no final
fprintf('\n===== 3) Quadro seguido de bits extras =====\n');
PRE = [ones(1,10) repmat([1 0], 1, 15)];
d = tdm_demux([q PRE randi([0 1], 1, 50)], 2);
ok = true;
for k = 1:2
  ok = ok && strcmp(decodifica_fluxo(d{k}), msg{k});
end
fprintf('Fluxos recuperados com 90 bits extras no final: %d\n', ok);
passou = passou && ok;

%% 4) 1 erro em cada slot do quadro multiplexado
fprintf('\n===== 4) 1 bit errado em cada slot de 7 bits =====\n');
rng(1);
n_slots = numel(q)/7;
pos_err = (0:n_slots-1)*7 + randi(7, 1, n_slots);
rx = q; rx(pos_err) = 1 - rx(pos_err);
d = tdm_demux(rx, 2);
fprintf('Erros introduzidos: %d (um por slot)\n', numel(pos_err));
for k = 1:2
  [txt, err, n_corr, qk] = decodifica_fluxo(d{k});
  fprintf('Fluxo %d: %2d palavras corrigidas | erros restantes: %d | CRC: %s | "%s"\n', ...
          k, n_corr, sum(qk ~= quad{k}), txt_crc{err+1}, txt);
  passou = passou && strcmp(txt, msg{k}) && ~err;
end

%% 5) 2 erros em um slot do fluxo 2
fprintf('\n===== 5) 2 bits errados no 4o slot do fluxo 2 =====\n');
% fluxo 2 ocupa o 2o slot de cada rodada: rodada 4 -> bits 3*14+8 .. 3*14+14
pos_err = 3*14 + 7 + [2 5];
rx = q; rx(pos_err) = 1 - rx(pos_err);
d = tdm_demux(rx, 2);
fprintf('Erros introduzidos nas posicoes: %s\n', sprintf('%d ', pos_err));
[txt1, err1] = decodifica_fluxo(d{1});
[txt2, err2] = decodifica_fluxo(d{2});
fprintf('Fluxo 1: CRC: %s | "%s"\n', txt_crc{err1+1}, txt1);
fprintf('Fluxo 2: CRC: %s | "%s"\n', txt_crc{err2+1}, txt2);
fprintf('O Hamming nao corrige 2 erros na mesma palavra; o CRC rejeita so o fluxo afetado.\n');
passou = passou && strcmp(txt1, msg{1}) && ~err1 && err2;

fprintf('\n===== RESULTADO: %s =====\n', txt_res{passou+1});
