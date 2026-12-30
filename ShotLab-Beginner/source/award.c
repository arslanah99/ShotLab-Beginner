__attribute__((noinline))
int award(int points, int seconds) {
    if (points == 3 && seconds / 11 == 0) {
        return points + 5;
    }
    return points;
}
