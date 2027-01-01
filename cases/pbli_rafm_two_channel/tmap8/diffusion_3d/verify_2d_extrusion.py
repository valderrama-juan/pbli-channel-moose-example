"""Verify the 3D diffusion solution against the extruded 2D solution."""

import csv
from pathlib import Path

HERE = Path(__file__).resolve().parent
LENGTH = 0.5  # m
REL_TOL = 1e-7


def read_final_row(path):
    with path.open() as f:
        return {
            key: float(value)
            for key, value in list(csv.DictReader(f))[-1].items()
        }


ref = read_final_row(
    HERE / "../diffusion_2d/reference_results/mesh_5mm.csv"
)
result = read_final_row(HERE / "ss_600K_out.csv")

unchanged = [
    "T_average",
    "D_pbli_average",
    "D_rafm_average",
    "K_pbli_average",
    "K_rafm_average",
    "C_pbli_interface_left",
    "C_pbli_interface_right",
    "C_rafm_interface_left",
    "C_rafm_interface_right",
]

scaled = [
    "inventory_pbli_left",
    "inventory_pbli_right",
    "inventory_rafm",
    "generation_left",
    "generation_right",
    "total_generation",
    "outward_flux",
]

checks = [(name, ref[name]) for name in unchanged]
checks += [(name, LENGTH * ref[name]) for name in scaled]

checks += [
    ("pbli_volume_left", LENGTH * ref["pbli_area_left"]),
    ("pbli_volume_right", LENGTH * ref["pbli_area_right"]),
]

passed = True

print(f"{'Quantity':30s} {'Expected':>14s} {'Actual':>14s} "
      f"{'Rel. error':>12s} Result")

for name, expected in checks:
    actual = result[name]
    error = abs(actual - expected) / abs(expected)
    ok = error <= REL_TOL
    passed = passed and ok

    print(f"{name:30s} {expected:14.6e} {actual:14.6e} "
          f"{error:12.4e} {'PASS' if ok else 'FAIL'}")

print()
print("Extrusion verification:", "PASS" if passed else "FAIL")

raise SystemExit(0 if passed else 1)
