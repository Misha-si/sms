#include <stdio.h>
#include <stdlib.h>

void gen_sequence(int x[5], int y[5], int length, int* mas) {
    printf(" ___________________________________\n");
    printf("| Шаг |    X     |    Y     | Выход |\n");

    
    for (int i = 1; i <= length; i++) {
        int out_x = x[4];
        int out_y = y[4];
        int result = out_x ^ out_y;
        mas[i - 1] = result;
        
        printf("| %2d  |  ", i);
        for (int j = 0; j < 5; j++) printf("%d", x[j]);
        printf("   |  ");
        for (int j = 0; j < 5; j++) printf("%d", y[j]);
        printf("   |   %d   |\n", result);
        
        int new_bit_x = x[3] ^ x[4];
        int new_bit_y = y[1] ^ y[4];
        
        for (int j = 4; j > 0; j--) {
            x[j] = x[j - 1];
            y[j] = y[j - 1];
        }
        
        x[0] = new_bit_x;
        y[0] = new_bit_y;
    }
    printf("|_____|__________|__________|_______|\n");
}

void correlation(int* a, int* b, int length) {
    int* shift = (int*)malloc(length * sizeof(int));

    printf(" _______________________________________________________________________________\n");
    printf("|Сд|");
    for (int i = 1; i <= length; i++) printf("%d|", i % 10);
    printf("  Корреляция  |\n");
    
    printf("|__|");
    for (int i = 0; i < length; i++) printf("_|");
    printf("______________|\n");
    
    for (int s = 0; s <= length; s++) {
        for (int j = 0; j < length; j++) {
            shift[j] = b[(j + s) % length];
        }
        
        int sum = 0;
        for (int j = 0; j < length; j++) {
            if (a[j] == shift[j]) sum += 1;
            else sum -= 1;
        }

        double R = (double)sum / length;
        
        printf("|%2d|", s);
        for (int j = 0; j < length; j++) printf("%d|", shift[j]);
        printf("%5.2f (%3d/%2d)|\n", R, sum, length);
    }
    
    printf("|__|");
    for (int i = 0; i < length; i++) printf("_|");
    printf("______________|\n");
    free(shift);
}

int main() {

    int x[5]  = {1, 0, 1, 0, 1};
    int y[5]  = {1, 1, 1, 0, 0};

    int x2[5] = {1, 0, 1, 1, 0};
    int y2[5] = {1, 0, 1, 1, 1};
    
    int length = 31;
    int* mas  = (int*)malloc(length * sizeof(int));
    int* mas2 = (int*)malloc(length * sizeof(int));

    printf("Первая последовательность\n");
    gen_sequence(x, y, length, mas);
    printf("\nПоследовательность 1: ");
    for (int i = 0; i < length; i++) printf("%d", mas[i]);
    printf("\n\n");

    printf("Вторая последовательность\n");
    gen_sequence(x2, y2, length, mas2);
    printf("\nПоследовательность 2: ");
    for (int i = 0; i < length; i++) printf("%d", mas2[i]);
    printf("\n\n");

    printf("Автокорреляция первой:\n");
    correlation(mas, mas, length);

    printf("\nВзаимная корреляция первой и второй:\n");
    correlation(mas, mas2, length);

    free(mas);
    free(mas2);
    return 0;
}
