function [txt,err_crc,fluxos,cod,n_corr] = receptor_2(yrx, TB, Fp, Fa, modo, n_fluxos)
%%%%%%%%%%%%%%%%%%%%%%  Entrada do receptor   %%%%%%%%%%%%%%%%
%   yrx      -- sinal de audio capturado
%   TB       -- Taxa de bits
%   Fp       -- Frequencia da portadora. TDM: uma portadora.
%               FDM: uma portadora por fluxo, na mesma ordem do transmissor
%   Fa       -- Frequencia de amostragem da placa de som
%   modo     -- (opcional) 'TDM' (padrao) ou 'FDM'
%   n_fluxos -- (opcional, so TDM) numero de fluxos; padrao 2. No FDM e'
%               o numero de portadoras.
%%%%%%%%%%%%%%%%%%%%%%  Saida do receptor   %%%%%%%%%%%%%%%%%%%%
%   txt     -- cell array com o texto recuperado de cada fluxo
%   err_crc -- vetor: 1 se o fluxo foi rejeitado pelo CRC, 0 se conferiu
%   fluxos  -- cell array com os bits de cada fluxo apos a correcao do
%              Hamming (tamanho | dados | CRC)
%   cod     -- cell array com os bits de cada fluxo antes da correcao (o
%              que chegou do canal; pode ter bits sobrando no final)
%   n_corr  -- vetor: palavras corrigidas pelo Hamming em cada fluxo
%
% Ordem das operacoes (inversa a do transmissor):
%   TDM: demodulador (uma portadora) -> DEMUX (slots no tempo)
%   FDM: demodulador em cada portadora Fp(k), sobre o mesmo sinal
%   por fluxo: Hamming (corrige) -> CRC (aceita/rejeita)
%   demodulador: Costas -> demodulacao -> passa-baixas -> sincronismo de
%                simbolo -> decisao -> SFD (ver demodulador.m)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Exemplo de uso
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TB = 100;
% Fa = 8000;
% y = record(10,Fa); % grava 10s de audio
% txt = receptor_2(y, TB, 2000, Fa, 'TDM', 2)
% txt = receptor_2(y, TB, [1500 2500], Fa, 'FDM')
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if nargin < 5
    modo = 'TDM';
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Demodulacao e demultiplexacao                %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
switch upper(modo)
case 'TDM'   % uma portadora; os fluxos se alternam em slots de 7 bits
    if nargin < 6
        n_fluxos = 2;
    end
    x = demodulador(yrx, TB, Fp(1), Fa);
    cod = tdm_demux(x, n_fluxos);
case 'FDM'   % uma portadora por fluxo; cada uma e' demodulada separadamente
    n_fluxos = numel(Fp);
    cod = cell(1, n_fluxos);
    for k = 1:n_fluxos
        cod{k} = demodulador(yrx, TB, Fp(k), Fa);
    end
otherwise
    error('receptor_2: modo deve ser ''TDM'' ou ''FDM''');
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Por fluxo: Hamming (correcao) -> CRC         %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
txt = cell(1, n_fluxos);
fluxos = cell(1, n_fluxos);
err_crc = ones(1, n_fluxos);
n_corr = zeros(1, n_fluxos);
for k = 1:n_fluxos
    [txt{k}, err_crc(k), n_corr(k), fluxos{k}] = decodifica_fluxo(cod{k});
    if err_crc(k)
        disp(['Fluxo ' num2str(k) ': REJEITADO pelo CRC (Hamming corrigiu ' ...
              num2str(n_corr(k)) ' palavras, mas restaram erros).']);
    else
        disp(['Fluxo ' num2str(k) ': CRC OK (Hamming corrigiu ' ...
              num2str(n_corr(k)) ' palavras).']);
    end
end

end
