name = input('Введите имя и фамилию латиницей: ', 's');
data_bits = [];
for i = 1:length(name)
    for b = 7:-1:0
        data_bits(end+1) = mod(floor(double(name(i)) / 2^b), 2);
    end
end
L = length(data_bits);

fprintf('ASCII- '); fprintf('%d', data_bits); fprintf('\n');

poly = [1 0 0 1 1 1 1 1];
M = length(poly) - 1;
crc_bits = calc_crc([data_bits, zeros(1, M)], L, poly);
fprintf('CRC: '); fprintf('%d', crc_bits); fprintf('\n');

G = 31;
gold_bits = gen_gold(G);
frame = [gold_bits, data_bits, crc_bits];
total_bits = length(frame);

figure;
subplot(2, 1, 1);
stairs(data_bits); title('2. ASCII-данные'); xlim([1 L]); ylim([-0.2 1.2]); grid on;

subplot(2, 1, 2);
stairs(frame); title('4. Кадр [Голд + Данные + CRC]'); xlim([1 total_bits]); ylim([-0.2 1.2]); grid on;

N = 10;
tx = bits_to_samples(frame, N);
tx_len = length(tx);

Signal = zeros(1, 2 * tx_len);
offset = input(sprintf('Введите задержку от 0 до %d: ', tx_len));
Signal(offset + 1 : offset + tx_len) = tx;

sigma = input('Введите sigma шума: ');
rx = Signal + sigma * randn(1, length(Signal));

figure;
subplot(3, 1, 1);
plot(tx); title('5. Временные отсчёты сигнала'); xlim([1 tx_len]); ylim([-0.2 1.2]); grid on;

subplot(3, 1, 2);
plot(Signal, 'LineWidth', 1); title('6. Signal с задержкой');
xlim([1 length(Signal)]); ylim([-0.2 1.2]); grid on;

subplot(3, 1, 3);
plot(rx); title('7. Принятый зашумлённый сигнал');
xlim([1 length(Signal)]); grid on;

ref = bits_to_samples(2 * gold_bits - 1, N); 
sync_len = length(ref);
corr = zeros(1, tx_len + 1);
for pos = 0:tx_len
    corr(pos + 1) = sum(rx(pos + 1 : pos + sync_len) .* ref);
end
[~, idx] = max(corr);
start_sample = idx - 1;
fprintf('Начало синхросигнала на отсчёте: %d\n', start_sample);

rx_aligned = rx(start_sample + 1 : end);

P = 0.5 * N;
rx_bits = zeros(1, total_bits);
for i = 1:total_bits
    rx_bits(i) = sum(rx_aligned((i - 1) * N + 1 : i * N)) >= P;
end

rx_data_crc = rx_bits(G + 1 : end);

rem = calc_crc(rx_data_crc, L, poly);
if any(rem ~= 0)
    fprintf('CRC: ОШИБКА ОБНАРУЖЕНА\n');
else
    fprintf('CRC: ОШИБОК НЕТ\n');
    decoded = '';
    for i = 1:length(name)
        val = 0;
        for b = 1:8
            val = val * 2 + rx_data_crc((i - 1) * 8 + b);
        end
        decoded(end + 1) = char(val);
    end
    fprintf('Восстановленный текст: %s\n', decoded);
end

fs = 1000;
nfft = 8192;
f = (0 : nfft/2)*(fs / nfft);

spec_tx = abs(fft(Signal - mean(Signal), nfft));
spec_rx = abs(fft(rx - mean(rx), nfft));
norm_1 = max([spec_tx, spec_rx]);

tx_short = bits_to_samples(frame, N / 2);
tx_long  = bits_to_samples(frame, N * 2);

sp_short = abs(fft(tx_short - mean(tx_short), nfft));
sp_mid   = abs(fft(tx - mean(tx), nfft));
sp_long  = abs(fft(tx_long - mean(tx_long), nfft));

figure;
subplot(2, 1, 1);
plot(f, spec_rx(1:nfft/2+1) / norm_1, f, spec_tx(1:nfft/2+1) / norm_1);
title('13а. Спектры принимаемого и передаваемого сигналов');
legend('Принимаемый', 'Передаваемый'); xlabel('Гц'); ylim([0 1]); grid on;

subplot(2, 1, 2);
plot(f, sp_short(1:nfft/2+1) / max(sp_short), ...
     f, sp_mid(1:nfft/2+1) / max(sp_mid), ...
     f, sp_long(1:nfft/2+1) / max(sp_long));
title('13б. Спектры при разной длительности символа');
legend('N/2 (короткие)', 'N (средние)', '2N (длинные)'); xlabel('Гц'); ylim([0 1]); grid on;

N_vals = 2:2:40;
sigmas = [0.5, 2];
runs = 100;
ber = zeros(2, length(N_vals));

for s = 1:2
    for k = 1:length(N_vals)
        Nk = N_vals(k);
        tx_k = bits_to_samples(frame, Nk);
        ref_k = bits_to_samples(2*gold_bits-1, Nk);
        len_tx = length(tx_k);
        len_ref = length(ref_k);
        P_k = 0.5*Nk;
        errors = 0;

        for r = 1:runs
            sig = zeros(1,2*len_tx);
            off = randi([0, len_tx]);
            sig(off+1 : off+len_tx) = tx_k;
            rx_k = sig + sigmas(s) * randn(1,2*len_tx);
            corr_k = zeros(1, len_tx+1);
            for pos = 0:len_tx
                corr_k(pos+1) = sum(rx_k(pos+1 : pos + len_ref) .* ref_k);
            end
            [~, idx] = max(corr_k);
            rx_al = rx_k(idx : end);
            rx_b = zeros(1, total_bits);
            for b = 1:total_bits
                rx_b(b) = sum(rx_al((b-1) * Nk+1 : b*Nk)) >= P_k;
            end
            rx_data = rx_b(G+1 : G+L);
            errors = errors + sum(rx_data ~= data_bits);
        end
        ber(s, k) = errors/(runs*L);
    end
end

figure;
plot(N_vals, ber(1, :), '-o', N_vals, ber(2, :), '-s', 'LineWidth', 1.5);
xlabel('N');
ylabel('BER');
legend('sig = 0.5', 'sig = 2');
xticks(N_vals);
grid on;

function rem = calc_crc(buf, data_len, poly)
    for i = 1:data_len
        if buf(i) == 1
            for j = 1:length(poly)
                buf(i+j-1) = xor(buf(i+j-1), poly(j));
            end
        end
    end
    rem = buf(data_len + 1 : end);
end

function gold = gen_gold(len)
    x = [1 0 1 0 1];
    y = [1 1 1 0 0];
    gold = zeros(1, len);
    for i = 1:len
        gold(i) = xor(x(5), y(5));
        nx = xor(x(4), x(5));
        ny = xor(y(2), y(5));
        x = [nx, x(1:4)];
        y = [ny, y(1:4)];
    end
end

function s = bits_to_samples(bits, N)
    s = zeros(1, length(bits) * N);
    for i = 1:length(bits)
        s((i-1)*N+1:i*N) = bits(i);
    end
end
