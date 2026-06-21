# Near-optimal Sensor Placement for Detecting Stochastic Target Trajectories

This repository contains the core implementation for the research paper: **Near-optimal Sensor Placement for Detecting Stochastic Target Trajectories in Barrier Coverage Systems**.

It demonstrates the methodology for modeling ship trajectories using a Log-Gaussian Cox Process (LGCP) via INLA, mapping them into a geometric representation space $(\alpha, p)$, and using both greedy and evolutionary algorithms (Differential Evolution, NSGA-II) to find optimal barrier coverage sensor placements.

## Contents
* `Research_Paper.ipynb`: The primary Jupyter Notebook containing the full pipeline—data ingestion, trajectory modeling, intensity estimation, and optimization algorithms.
* `setup.ps1`: A PowerShell script that configures the isolated virtual environment using `uv` and installs all necessary Python dependencies.

## Quick Start
1. **Prerequisites**: Ensure you have [R](https://cran.r-project.org/) installed on your machine and `R_HOME` is set in your environment variables (required by `rpy2` to interface with `INLA`).
2. **Environment Setup**: Open PowerShell and run the setup script to configure your environment:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\setup.ps1
   ```
3. **Run Notebook**: Open `Research_Paper.ipynb` in VS Code or Jupyter. Select the `.venv` kernel created by the setup script and run the cells.
