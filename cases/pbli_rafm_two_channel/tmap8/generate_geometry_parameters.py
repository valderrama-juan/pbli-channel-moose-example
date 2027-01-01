"""Generate TMAP8 geometry parameters from the shared pipe geometry."""

import argparse
import sys
from math import isclose, isfinite
from pathlib import Path

CASE_DIR = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(CASE_DIR))

from model_geometry_object import ModelGeometryObject


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cell-size", type=float, default=0.005,
                        help="Transverse element size in meters")
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--dimension", type=int, choices=(2, 3),
                    default=2)
    parser.add_argument("--axial-elements", type=int, default=10,
                        help="Number of axial elements in 3D")
    args = parser.parse_args()

    if args.axial_elements <= 0:
        parser.error("Number of axial elements must be positive")

    h = args.cell_size

    if not isfinite(h) or h <= 0:
        parser.error("Cell size must be positive and finite")

    geometry = ModelGeometryObject(
        geometry_file=CASE_DIR / "mesh_generation" / "pipe_geometry_info.json"
    )

    pipe = geometry.pipe
    left = geometry.left_channel
    right = geometry.right_channel

    # Convert geometry coordinates from cm to m.
    parameters = {
        "pipe_width": pipe.dimensions[0] / 100,
        "pipe_length": pipe.dimensions[1] / 100,
        "pipe_height": pipe.dimensions[2] / 100,
        "left_x_min": left.lower[0] / 100,
        "left_x_max": left.upper[0] / 100,
        "right_x_min": right.lower[0] / 100,
        "right_x_max": right.upper[0] / 100,
        "channel_z_min": left.lower[2] / 100,
        "channel_z_max": left.upper[2] / 100,
    }

    # Axial length is only needed for the 3D model.
    if args.dimension == 2:
        parameters.pop("pipe_length")

    # Ensure material interfaces coincide with element boundaries.
    for name, value in parameters.items():
        if name == "pipe_length":
            continue

        count = value / h

        if not isclose(count, round(count), rel_tol=0, abs_tol=1e-9):
            parser.error(f"{name} = {value} m does not align with "
                         f"the element size of {h} m")

    parameters["nx"] = round(parameters["pipe_width"] / h)
    parameters["nz"] = round(parameters["pipe_height"] / h)

    if args.dimension == 3:
        parameters["ny"] = args.axial_elements

    lines = [
        "# Generated from mesh_generation/pipe_geometry_info.json",
        "# All spatial dimensions are in meters",
        "# Regenerate using generate_geometry_parameters.py",
        "",
    ]

    lines.extend(f"{name} = {value:.12g}"
                 for name, value in parameters.items())

    args.output.write_text("\n".join(lines) + "\n", encoding="utf-8")

    print(f"Wrote {args.output}")


if __name__ == "__main__":
    main()
