
clear; clc; close all;

[y, Fs] = audioread('voice.wav');

fprintf('Fs = %.4f,\n', Fs);
N_samples = length(y);
sek = 11;
my_fs = N_samples/sek;
fprintf('мой Fs = %.4f,\n', my_fs);



y1=downsample(y, 10);
Fs_down = Fs/10;
zvuk = audioplayer(y1,Fs/10);
play(zvuk);
figure(1);
plot(y1);


N_orig = length(y);
F_orig = abs(fft(y));
fre_orig = linspace(0, Fs, N_orig);

N_down = length(y1);
F_down = abs(fft(y1));
fre_down = linspace(0, Fs_down, N_down);

%{
N_manual = 1000;
start_idx = floor(length(y) / 2);
y_sub = y(start_idx : start_idx + N_manual-1);

F_orig_manual = zeros(N_manual, 1);
for X = 0 : N_manual-1
    s = 0 + 0j;
    for n = 0 : N_manual - 1
        s =s+ y_sub(n+1) * exp(-1j * 2 *pi*X*n/N_manual);
    end
    F_orig_manual(X+1) = s;
end
F_orig = abs(F_orig_manual) / (N_manual/2);
fre_orig = linspace(0, Fs, N_manual);
%}


half_orig = floor(N_orig / 2);
half_down = floor(N_down / 2);

mag_orig = F_orig(1:half_orig) / max(F_orig(1:half_orig));
mag_down = F_down(1:half_down) / max(F_down(1:half_down));

fre_orig_half = fre_orig(1:half_orig);
fre_down_half = fre_down(1:half_down);
figure(2);
plot(fre_orig_half, mag_orig); hold on;
plot(fre_down_half, mag_down);

xlabel('Frequency, Hz');
ylabel('Magnitude');
xlim([0, 2200]);
ylim([0, 1.2]);
grid on;

%{
A =2; 
f=9; 
phi = pi/4;
fs = 18;
t = linspace(0, 1, fs);
sig = A * sin(2*pi*f*t+phi);
bits = [3, 4, 5, 6];
figure;
%}
sig = y; 
N = length(sig);
A = max(abs(sig)); 

bits = [3,4,5,6];
figure(3);

for i = 1:4
    b = bits(i);
    levels = 2^b - 1;

    norm_sig = (sig + A)/(2*A);
    q_sig = round(norm_sig * levels)/levels*(2*A)-A;
    err = mean(abs(sig - q_sig));
    fprintf('Ошибка : %.5f\n', err);

    F = abs(fft(q_sig)) / (N / 2);
    fre = linspace(0, Fs, N);

    subplot(2, 2, i);
    plot(fre(1:floor(N/2)), F(1:floor(N/2)), 'r');
    title([num2str(b), ' бит ']);
    xlabel('Частота');
    ylabel('Амплитуда');
    xlim([100, 200]);
    ylim([0, 0.012]);
    grid on;
end
