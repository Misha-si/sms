import numpy as np
import matplotlib.pyplot as plt

P_tx_bs = 46.0
P_tx_ue = 24.0
G_ant_bs = 21.0
G_mimo = 3.0
L_feeder = 2.0+0.4+0.5
IM = 1.0
M_pen = 15.0
f_mhz = 1800.0
f_ghz = 1.8
BW_ul = 10e6
BW_dl = 20e6
NF_bs = 2.4
NF_ue = 6.0
SINR_ul = 4.0
SINR_dl = 2.0
N_sectors = 3
area_macro = 100.0
area_micro = 4.0

h_bs = 50.0
h_ms = 1.2
env = 'DU'

thermal_noise_ul = -174.0+10.0*np.log10(BW_ul)
thermal_noise_dl = -174.0+10.0*np.log10(BW_dl)

rx_sens_bs = NF_bs+thermal_noise_ul+SINR_ul
rx_sens_ue = NF_ue+thermal_noise_dl + SINR_dl

mapl_ul = P_tx_ue - L_feeder + G_ant_bs + G_mimo-IM-M_pen - rx_sens_bs
mapl_dl = P_tx_bs - L_feeder + G_ant_bs + G_mimo-IM-M_pen - rx_sens_ue

print("БЮДЖЕТЫ")
print(f"Тепловой шум UL: {thermal_noise_ul:.2f} дБм | DL: {thermal_noise_dl:.2f} дБм")
print(f"Чувствительность приемника БС: {rx_sens_bs:.2f} дБм")
print(f"Чувствительность приемника UE: {rx_sens_ue:.2f} дБм")
print(f"MAPL UL: {mapl_ul:.2f} дБ")
print(f"MAPL DL: {mapl_dl:.2f} дБ\n")

d_m = np.arange(1, 5001, 1, dtype=float)
d_km = d_m/1000.0

c = 3e8
pl_fspm = 20.0 * np.log10((4.0 * np.pi * d_m * (f_mhz * 1e6))/c)

pl_uminlos = 26.0 * np.log10(f_ghz) + 22.7 + 36.7*np.log10(d_m)

if 150 <= f_mhz < 1500:
    A, B = 69.55,26.16
elif 1500 <= f_mhz <= 2000:
    A, B = 46.3,33.9
else:
    A, B = 0.0,0.0

if env in ('DU','U'):
    a_hms = 3.2*(np.log10(11.75 * h_ms))**2-4.97
    L_clutter = 3.0 if env == 'DU' else -0.2
elif env == 'SU':
    a_hms = (1.1 * np.log10(f_mhz))*h_ms-(1.56 *np.log10(f_mhz) - 0.8)
    L_clutter = -(2.0 *(np.log10(f_mhz/28.0))**2+5.4)
else:
    a_hms = (1.1 * np.log10(f_mhz))*h_ms-(1.56 * np.log10(f_mhz)-0.8)
    L_clutter = 0.0

s_val = np.where(d_km >= 1.0,44.9 - 6.55 * np.log10(f_mhz),(47.88 + 13.9 * np.log10(f_mhz) - 13.9 * np.log10(h_bs))/np.log10(50.0))

pl_cost231 = A+B * np.log10(f_mhz)-13.82 *np.log10(h_bs)-a_hms + s_val*np.log10(np.maximum(d_km, 0.001)) + L_clutter

idx_macro_ul = np.argmin(np.abs(pl_cost231-mapl_ul))
idx_macro_dl = np.argmin(np.abs(pl_cost231-mapl_dl))
d_macro_ul = d_m[idx_macro_ul]
d_macro_dl = d_m[idx_macro_dl]
r_macro_km = min(d_macro_ul, d_macro_dl)/1000

idx_micro_ul = np.argmin(np.abs(pl_uminlos - mapl_ul))
idx_micro_dl = np.argmin(np.abs(pl_uminlos - mapl_dl))
d_micro_ul = d_m[idx_micro_ul]
d_micro_dl = d_m[idx_micro_dl]
r_micro_km = min(d_micro_ul, d_micro_dl)/1000

area_site_macro = 1.95*(r_macro_km ** 2)
area_site_micro = 1.95*(r_micro_km ** 2)

num_bs_macro = int(np.ceil(area_macro/area_site_macro))
num_bs_micro = int(np.ceil(area_micro/area_site_micro))

print("МАКРОСЕТЬ COST 231 Hata")
print(f"Радиус в UL: {d_macro_ul:.1f} м")
print(f"Радиус в DL: {d_macro_dl:.1f} м")
print(f"Итоговый радиус соты: {r_macro_km:.2f}")
print(f"Площадь 3 сектора: {area_site_macro:.4f}")
print(f"Требуемое число БС для {area_macro} кв. км: {num_bs_macro}\n")

print("МИКРОСЕТЬ")
print(f"Радиус UL: {d_micro_ul:.1f}")
print(f"Радиус DL: {d_micro_dl:.1f}")
print(f"Итоговый радиус соты: {r_micro_km:.2f}")
print(f"Площадь 3 сектора: {area_site_micro:.4f}")
print(f"Требуемое число БС для {area_micro} кв. км: {num_bs_micro}")

plt.figure(figsize=(10, 6))
plt.plot(d_m, pl_uminlos, 'r', label='UMiNLOS ', linewidth=1.5)
plt.plot(d_m, pl_fspm, 'b', label='FSPM', linewidth=1.5)
plt.plot(d_m, pl_cost231, 'g', label='COST 231 Hata', linewidth=2.0)

plt.axhline(y=mapl_ul, color='blue', linestyle='--', linewidth=1.5, label=f'MAPL UL = {mapl_ul:.1f} дБ')
plt.axhline(y=mapl_dl, color='magenta', linestyle='--', linewidth=1.5, label=f'MAPL DL = {mapl_dl:.1f} дБ')

plt.xlabel('Расстояние, м')
plt.ylabel('Потери сигнала, дБ')
plt.ylim(20, 180)
plt.xlim(0, 5000)
plt.grid(True, linestyle=':', alpha=0.6)
plt.legend(loc='lower right')
plt.tight_layout()
plt.show()
