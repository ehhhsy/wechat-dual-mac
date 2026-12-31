// 在同一卷内一次交换两个目录。目标意外出现时禁止覆盖。
#include <stdio.h>
#include <string.h>
int main(int argc, char **argv) {
    if (argc != 4) return 2;
    unsigned mode = strcmp(argv[3], "swap") == 0 ? RENAME_SWAP : RENAME_EXCL;
    if (renamex_np(argv[1], argv[2], mode)) {
        perror("切换分身失败");
        return 1;
    }
    return 0;
}
