function [x, a] = demodulador(yrx, TB, Fp, Fa)
%%%%%%%%%%%%%%%%%%%%%%  Demodulador BPSK (camada do modem)   %%%%%%%%%%%%%%
%   yrx -- sinal de audio capturado
%   TB  -- Taxa de bits
%   Fp  -- Frequencia da portadora a demodular
%   Fa  -- Frequencia de amostragem da placa de som
%
%   x   -- bits decididos a partir do fim do SFD (o quadro, seguido do
%          preambulo final e do que mais foi gravado)
%   a   -- pico da correlacao com o SFD (32 = SFD recebido sem erros)
%
% Processamento do receptor_2 do codigo-base (laco de Costas, sincronismo
% cedo-tarde, decisao e sincronismo de quadro pelo SFD), com um filtro
% passa-baixas depois da demodulacao. O filtro remove o termo em 2*Fp e,
% no FDM, os outros fluxos, que depois da multiplicacao pela portadora
% ficam em |Fp_k - Fp|.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Pacotes de software
OCTAVE = exist('OCTAVE_VERSION', 'builtin') ~= 0; % 1 no Octave, 0 no MATLAB
if OCTAVE == 1
pkg load signal;
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%      Sincronizacao com Costas Loop   	    %
% https://en.wikipedia.org/wiki/Costas_loop %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
fprintf('   sincronizando a fase da portadora (laco de Costas)...\n');
y = yrx(:);							% sinal a ser sincronizado
t = (0:length(y) - 1)/Fa;           % instantes de amostragem
fle=64;                             % ordem do filtro
h=fir1(fle,0.001);                  % LPF design
mu=0.03;                            % Tamanho do passo do algoritmo
theta=zeros(1,length(t));           % Inicializar vetor de estimativa
% fase inicial estimada do proprio sinal: em banda base, I + jQ = m*e^(j*fase);
% elevando ao quadrado o bit m some (m^2 = 1) e sobra e^(j*2*fase). Sem essa
% estimativa, o laco parte de 0 e, se a fase real estiver a 90 graus disso
% (ponto de equilibrio instavel, erro nulo), nao converge. A ambiguidade
% de 180 graus que resta e' resolvida pelo SFD.
h0 = fir1(128, 2*TB/(Fa/2));
I = filtfilt(h0, 1, 2*y.*cos(2*pi*Fp*t)');
Q = filtfilt(h0, 1, -2*y.*sin(2*pi*Fp*t)');
theta(1) = angle(sum((I + 1i*Q).^2))/2;
zs=zeros(1,fle+1);zc=zeros(1,fle+1);% buffers para LPFs
for k=1:length(t)-1
  zs=[zs(2:fle+1), 2*y(k)*sin(2*pi*Fp*t(k)+theta(k))];
  zc=[zc(2:fle+1), 2*y(k)*cos(2*pi*Fp*t(k)+theta(k))];
% nova saida dos filtros
  lpfs=fliplr(h)*zs';

  lpfc=fliplr(h)*zc';
  theta(k+1)=theta(k)-mu*lpfs*lpfc; % Atualizacao do algoritmo
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%               Demodulacao                      %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

fprintf('   demodulando e filtrando (passa-baixas)...\n');
y = 2*y.*cos(2*pi*Fp*t + theta)';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Filtro passa-baixas (banda base)             %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% O sinal em banda base ocupa (1+r)*TB/2 = 75 Hz (TB = 100). Corte em
% 2*TB; filtfilt nao atrasa o sinal, entao o instante de amostragem do
% codigo-base continua valido.
h_lpf = fir1(128, 2*TB/(Fa/2));
y = filtfilt(h_lpf, 1, y);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%      Sincronizacao de simbolo                               %
% ref: https://paginas.fe.up.pt/~sam/textos/Sincronizacao.pdf %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
fprintf('   sincronismo de simbolo (cedo-tarde)...\n');
yf = y;
st = ceil((Fa/TB));                 % amostras por simbolo
d = 1;                              % cedo e tarde
% Aquisicao: o atraso do canal desloca os simbolos de ate st amostras, e o
% laco cedo-tarde so anda 1 amostra por simbolo. Por isso o instante
% inicial e' a fase com maior energia (centro dos pulsos); o laco cedo-tarde
% acompanha a partir dela.
E = zeros(1, st);
for p = 1:st
    E(p) = sum(yf(p:st:end).^2);
end
[~, t] = max(E);                    % Instante de amostragem inicial
if t <= d
    t = t + st;
end
err = 0.01;                         % erro permitido
si = ones(1,ceil(length(yf)/(st-1)));% indice de amostragem
for ix = 1:length(si)
    dif=abs(yf(t-d))-abs(yf(t+d));
    if dif > err
        t = t - 1;
    elseif dif < -err
        t = t + 1;
    end
    si(ix) = t;
    t = t + st;
    if t > length(yf) - st + 1, break, end
end
si = si(~(si > length(yf)));
y = yf(si);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%      Decodificacao                              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
fprintf('   decidindo os bits e procurando o SFD (inicio do quadro)...\n');
x = y > 0;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%     Sincronizacao do quadro                      %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
SFD = [1 1 0 0 1 1 1 0 0 0 1 1 1 1 0 0 0 0 1 1 1 0 0 0 1 1 0 0 1 0 1 0];
xc = xcorr(SFD*2 -1,double(x)*2 - 1);
[a,b] = max(abs(xc));
if a < length(SFD)*0.9
  disp(['Portadora ' num2str(Fp) ' Hz: muitos erros para decodificar os dados']);
end
if xc(b) < 0
    x = ~x;
    fprintf('   fase invertida em 180 graus: bits invertidos de volta\n');
end
fprintf('   SFD encontrado (correlacao %d de %d)\n', round(a), length(SFD));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Remover cabecalho SFD                        %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
b = length(x) - b + length(SFD);
x = double(x(b+1:end))';

end
