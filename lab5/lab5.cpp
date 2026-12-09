#include <stdio.h>
#include <stdlib.h>
#include <time.h>

void divide_poly(int* buf, int data_len, const int* poly, int poly_len) {
    for (int i = 0; i < data_len; i++) {
        if (buf[i] == 1) {
            for (int j = 0; j < poly_len; j++) {
                buf[i + j] = buf[i + j] ^ poly[j];
            }
        }
    }
}

void calc_crc(const int* data, int data_len, const int* poly, int poly_len, int* crc_out) {
    int crc_len = poly_len - 1;
    int total_len = data_len + crc_len;
    int* temp = (int*)calloc(total_len, sizeof(int));

    for (int i = 0; i < data_len; i++) {
        temp[i] = data[i];
    }

    divide_poly(temp, data_len, poly, poly_len);

    for (int i = 0; i < crc_len; i++) {
        crc_out[i] = temp[data_len + i];
    }

    free(temp);
}

int check_packet(const int* packet, int data_len, const int* poly, int poly_len, int* rem_out) {
    int crc_len = poly_len - 1;
    int total_len = data_len + crc_len;
    int* temp = (int*)malloc(total_len * sizeof(int));

    for (int i = 0; i < total_len; i++) {
        temp[i] = packet[i];
    }

    divide_poly(temp, data_len, poly, poly_len);

    int has_error = 0;
    for (int i = 0; i < crc_len; i++) {
        rem_out[i] = temp[data_len + i];
        if (rem_out[i] != 0) {
            has_error = 1;
        }
    }

    free(temp);
    return has_error;
}

void print_bits(const int* arr, int len) {
    for (int i = 0; i < len; i++) {
        printf("%d", arr[i]);
    }
}

int main() {
    srand((unsigned int)time(NULL));

    int variant = 21;
    int G[] = {1, 0, 0, 1, 1, 1, 1, 1};
    int poly_len = sizeof(G) / sizeof(G[0]);
    int crc_len = poly_len - 1;

    printf("Вариант %d, полином G: ", variant);
    print_bits(G, poly_len);
    printf("\n\n");

    int N1 = 20 + variant;
    int* data1 = (int*)malloc(N1 * sizeof(int));
    int* crc1 = (int*)malloc(crc_len * sizeof(int));
    int* packet1 = (int*)malloc((N1 + crc_len) * sizeof(int));
    int* rem1 = (int*)malloc(crc_len * sizeof(int));

    for (int i = 0; i < N1; i++) data1[i] = rand() % 2;

    calc_crc(data1, N1, G, poly_len, crc1);

    for (int i = 0; i < N1; i++) packet1[i] = data1[i];
    for (int i = 0; i < crc_len; i++) packet1[N1 + i] = crc1[i];

    printf("Пакет %d бит:\n", N1);
    printf("Данные: ");
    print_bits(data1, N1);
    printf("\nCRC: ");
    print_bits(crc1, crc_len);
    printf("\nПакет с CRC: ");
    print_bits(packet1, N1 + crc_len);
    printf("\n");

    int err1 = check_packet(packet1, N1, G, poly_len, rem1);
    printf("Остаток: ");
    print_bits(rem1, crc_len);
    printf(" -> %s\n\n", err1 ? "ошибка" : "ошибок нет");

    int N2 = 250;
    int* data2 = (int*)malloc(N2 * sizeof(int));
    int* crc2 = (int*)malloc(crc_len * sizeof(int));
    int* packet2 = (int*)malloc((N2 + crc_len) * sizeof(int));
    int* rem2 = (int*)malloc(crc_len * sizeof(int));

    for (int i = 0; i < N2; i++) data2[i] = rand() % 2;

    calc_crc(data2, N2, G, poly_len, crc2);

    for (int i = 0; i < N2; i++) packet2[i] = data2[i];
    for (int i = 0; i < crc_len; i++) packet2[N2 + i] = crc2[i];

    printf("Пакет %d бит:\n", N2);
    printf("Данные: ");
    print_bits(data2, N2);
    printf("\nCRC: ");
    print_bits(crc2, crc_len);
    printf("\n");

    int err2 = check_packet(packet2, N2, G, poly_len, rem2);
    printf("Остаток: ");
    print_bits(rem2, crc_len);
    printf(" -> %s\n\n", err2 ? "ошибка" : "ошибок нет");

    int total_bits = N2 + crc_len;
    int* corrupted = (int*)malloc(total_bits * sizeof(int));
    int* rem_test = (int*)malloc(crc_len * sizeof(int));

    int detected = 0;
    int undetected = 0;

    for (int pos = 0; pos < total_bits; pos++) {
        for (int i = 0; i < total_bits; i++) {
            corrupted[i] = packet2[i];
        }
        corrupted[pos] ^= 1;

        if (check_packet(corrupted, N2, G, poly_len, rem_test)) {
            detected++;
        } else {
            undetected++;
        }
    }

    printf("Проверка одиночных ошибок (%d итераций):\n", total_bits);
    printf("Обнаружено: %d\n", detected);
    printf("Не обнаружено: %d\n", undetected);

    free(data1); free(crc1); free(packet1); free(rem1);
    free(data2); free(crc2); free(packet2); free(rem2);
    free(corrupted); free(rem_test);

}
