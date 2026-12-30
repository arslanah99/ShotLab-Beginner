# Each second has three rows, one per shot type. The scoreboard must add
# exactly the value of the shot, even if the old app awarded something else.
NR==FNR {before[FNR]=$1; next}
{
    i=FNR-1
    shot=i%3+1
    clock=int(i/3)
    orig=before[FNR]
    now=$1
    if (orig==shot) oldpass++
    if (now==shot) newpass++
    if (orig!=shot && now==shot) fixed++
    if (orig==shot && now!=shot) regressed++
    if (orig==now) unchanged++
    if (shot==3 && (clock==11 || clock==10 || clock==9)) {
        a[clock]=orig
        b[clock]=now
    }
    if (now!=shot && !failed) {
        failed=1
        first=sprintf("%d-point shot at %ds. Expected +%d, got +%d.",shot,clock,shot,now)
    }
}
END {
    print ""
    print "SHOTLAB   /   Scoring check"
    print ""
    print "  Three-pointer    Original    Rebuilt"
    for (s=11;s>=9;s--)
        printf "       %2ds            +%d         +%d\n", s,a[s],b[s]
    print ""
    printf "  Original    %d / 2163 correct\n", oldpass+0
    printf "  Rebuilt     %d / 2163 correct\n", newpass+0
    printf "  %d corrected, %d unchanged, %d regressions\n\n",fixed+0,unchanged+0,regressed+0
    if (failed || newpass!=2163) {
        print "FAIL   " first
        exit 1
    }
    if (oldpass!=2152 || fixed!=11 || unchanged!=2152 || regressed!=0) {
        print "CHECK   Unexpected original scores. Build the original again in ShotLab-Beginner."
        exit 1
    }
    print "PASS   Every shot now earns its face value at every clock setting."
}
