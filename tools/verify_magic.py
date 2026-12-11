#!/usr/bin/env python3
def verify(d, M, s, n_max):
    for n in range(n_max + 1):
        if (n * M) >> s != n // d:
            return False, n, (n * M) >> s, n // d
    return True, None, None, None

TESTS = [
    (168, 0x30C30C31, 37, 504),
    (24,  0x55555556, 35, 167),
    (21,  0x18618619, 33, 504),
]

def main():
    ok_all = True
    for d, M, s, n_max in TESTS:
        ok, n, qm, qt = verify(d, M, s, n_max)
        if ok:
            print(f"d={d:3d}: OK (n=0..{n_max})")
        else:
            print(f"d={d:3d}: FAIL at n={n}: magic={qm}, true={qt}")
            ok_all = False
    return 0 if ok_all else 1

if __name__ == "__main__":
    raise SystemExit(main())
