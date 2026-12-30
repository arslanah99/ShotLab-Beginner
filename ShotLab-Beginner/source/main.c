#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
int award(int points, int seconds);
#ifdef NATIVE_MAC
int open_court(void);
#endif
static int number(const char *s, int lo, int hi) {
    char *end = NULL;
    errno = 0;
    long n = strtol(s, &end, 10);
    if (errno || end == s || *end != '\0' || n < lo || n > hi) {
        fprintf(stderr, "Use a shot from 1 to 3 and whole seconds from 0 to 720.\n");
        exit(2);
    }
    return (int)n;
}
int main(int argc, char **argv) {
    if (argc==2 && strcmp(argv[1], "--scores")==0) {
        for(int t=0;t<=720;t++)
            for(int p=1;p<=3;p++)
                printf("%d\n",award(p,t));
        return ferror(stdout) ? 1 : 0;
    }
    if (argc==3) {
        int p=number(argv[1],1,3), t=number(argv[2],0,720);
        printf("%d-point shot  |  %d seconds left  |  +%d points\n",p,t,award(p,t));
        return 0;
    }
#ifdef NATIVE_MAC
    if(argc==1 || (argc==2 && strncmp(argv[1],"-psn_",5)==0)) return open_court();
#endif
    fprintf(stderr,"Usage: ./shot POINTS SECONDS  or  ./shot --scores\n");
    return 2;
}
