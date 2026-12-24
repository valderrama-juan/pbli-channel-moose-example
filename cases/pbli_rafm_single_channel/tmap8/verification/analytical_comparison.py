"""Analytical verification of steady-state PbLi-RAFM slab transport."""

import argparse
import csv
import math


def main():
    parser = argparse.ArgumentParser(description=__doc__)

    parser.add_argument("csv_file")
    parser.add_argument("--nx", type=int, default=16)
    parser.add_argument("--temperature", type=float, default=600.0)
    parser.add_argument("--source", type=float, default=1e-7)
    parser.add_argument("--penalty", type=float, default=1e-3)
    parser.add_argument("--rtol", type=float, default=1e-8)

    args = parser.parse_args()

    # Geometry [m]
    a = 0.04  # PbLi half-thickness
    b = 0.04  # RAFM thickness

    if args.nx <= 0 or args.nx % 2:
        parser.error("nx must be a positive even integer")

    h = (a + b) / args.nx

    # Physical constants
    R = 8.31446261815324
    N_A = 6.02214076e23
    eV_to_Jmol = 96485.33212

    T = args.temperature
    q = args.source
    beta = args.penalty

    if min(T, q, beta) <= 0:
        parser.error("temperature, source and penalty must be positive")

    # Independently evaluate material properties.
    # Diffusivities: m^2/s
    # Solubilities: mol T/(m^3 Pa^0.5)
    D_l = 2.50e-7 * math.exp(-27000 / (R * T))
    K_l = 1.26e-3 * math.exp(-1350 / (R * T))

    D_s = 1.07e-7 * math.exp(
        -0.144 * eV_to_Jmol / (R * T)
    )

    K_s = (4.54e23 / N_A) * math.exp(
        -0.278 * eV_to_Jmol / (R * T)
    )

    # Analytical solution including finite interface penalty.
    J = q * a

    C_s_interface = J * b / D_s
    C_l_interface = K_l * (C_s_interface / K_s + J / beta)

    C_l_center = C_l_interface + q * a**2 / (2 * D_l)

    # Continuous analytical inventories [mol/m^2].
    I_l_exact = a * C_l_interface + q * a**3 / (3 * D_l)
    I_s_exact = b * C_s_interface / 2

    # Expected inventory for first-order finite elements
    # on a uniform mesh.
    I_l_fe = I_l_exact - q * a * h**2 / (12 * D_l)

    reference = {
        "T_average": T,
        "D_pbli_average": D_l,
        "D_rafm_average": D_s,
        "K_pbli_average": K_l,
        "K_rafm_average": K_s,
        "C_pbli_center": C_l_center,
        "C_pbli_interface": C_l_interface,
        "C_rafm_interface": C_s_interface,
        "outward_flux": J,
        "total_generation": J,
        "pbli_length": a,
        "inventory_pbli": I_l_fe,
        "inventory_rafm": I_s_exact,
    }

    # Read final TMAP8 solution.
    with open(args.csv_file, newline="") as f:
        rows = list(csv.DictReader(f))

    if not rows:
        raise ValueError("No data found in CSV file")

    result = rows[-1]

    print(f"Temperature: {T:g} K")
    print(f"Number of elements: {args.nx}")
    print(f"Element size: {h:g} m")
    print(f"Relative tolerance: {args.rtol:g}")
    print()

    print(
        f"{'Quantity':<22}"
        f"{'Analytical':>17}"
        f"{'TMAP8':>17}"
        f"{'Rel. error':>14}"
        f"{'Status':>9}"
    )

    passed = True

    for name, expected in reference.items():
        computed = float(result[name])

        error = abs((computed - expected) / expected)

        ok = math.isclose(
            computed,
            expected,
            rel_tol=args.rtol,
            abs_tol=0.0,
        )

        passed = passed and ok

        print(
            f"{name:<22}"
            f"{expected:17.9e}"
            f"{computed:17.9e}"
            f"{error:14.3e}"
            f"{'PASS' if ok else 'FAIL':>9}"
        )

    # Report spatial discretization error separately.
    print()
    print(f"Exact PbLi inventory: {I_l_exact:.12e}")
    print(f"Expected FE inventory: {I_l_fe:.12e}")
    print(
        "Expected inventory discretization error: "
        f"{100 * (I_l_exact - I_l_fe) / I_l_exact:.6f}%"
    )

    print()
    print("VERIFICATION PASSED" if passed else "VERIFICATION FAILED")

    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
