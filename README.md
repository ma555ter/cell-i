[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25102021.svg)](https://doi.org/10.5281/zenodo.25102021)
# cell_!i — Branchless Möbius Cell FSM (M504)

NASM x86-64 implementation of a branchless finite-state machine modeling the
M504 macrocycle (504 = 3 x 168 = 21 x 24).

## Features

- Branchless core: indexed next-phase selection, mask-based mod_24, conditional flip via sete + xor.
- Magic-number division: div replaced by mul + shr (fixed latency).
- BMI2 hybrid path: mulx for memory loads, mul for eax-resident values.
- IFUNC dispatch: GNU ELF indirect function selects mulx or fallback once at load time.
- Hidden visibility: internal implementations are not exported.

## Structure

| Offset | Field | Domain |
|--------|-------|--------|
| +0  | phase         | [0..167] |
| +4  | mod_24        | [0..23]  |
| +8  | direction     | {0,1}    |
| +12 | entropy_arrow | {0,1}    |
| +16 | next_unpack   | N        |
| +20 | next_archive  | N        |
| +24 | turns_to_close| 504 -> 0 |
| +28 | closed        | {0,1}    |
| +32 | sector        | {0,1,2}  |
| +36 | phase_total   | [0..504] |

## Build

    make          # build .o, .so, test
    make run      # run 504-step verification
    make verify   # check magic constants

## Requirements

- NASM 2.15+
- GCC
- Python 3
- Linux x86-64 (IFUNC requires GNU ELF)
- BMI2 (Haswell+) for mulx path; fallback works on any x86-64

## License

MIT — see LICENSE.

## Related publications

- [disk-fsm: Mechanical FSM with Disks 504/168/24/21/7/3](https://doi.org/10.5281/zenodo.25107216)
- [Three Levels of Involution: Egyptian Myth, Branchless FSM, and Earth–Sun Thermodynamics](https://doi.org/10.5281/zenodo.25107632)
