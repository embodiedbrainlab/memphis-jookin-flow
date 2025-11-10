# General Imports to work with files
import scipy.io as sio
import numpy as np
import os
import pandas as pd
import matplotlib.pyplot as plt
import pickle

# Specparam Functions
from specparam import SpectralGroupModel
from specparam.measures.error import compute_pointwise_error_group

# Custom Functions for Data Import and Cleaning
from cleanmodel_functions import *

# Import EEGLAB Datasets
if __name__ == "__main__":
    directory = "../../../results/specparam/specparamPrep"
    output_file = "../../../results/specparam/compiled_spectra.csv"

    # Compile data from .mat files
    compiled_data = compile_spectra(directory)

    # Save to a CSV file
    save_compiled_data(compiled_data, output_file)
    print(f"Data compiled and saved to {output_file}")

# Fit SpecParam Group Model
spectra_list = [entry['spectra'] for entry in compiled_data]
spectra_compiled = np.stack(spectra_list) # stack all power spectra
print(f"Spectra array shape: {spectra_compiled.shape}")
fg = SpectralGroupModel(peak_width_limits=[2,8], min_peak_height=0.2,
                peak_threshold=2, max_n_peaks=6, verbose=False)
# Define the frequency range to fit and the frequency range that was used to calculated power
freqs = np.arange(251)
freq_range = [1, 44]
# Fit the power spectrum model across all components
fg.fit(freqs, spectra_compiled, freq_range)
# Check the overall results of the group fits and save as PDF
fg.save_report('../../../results/specparam/cleanModel/mj_init_group_report')

# Evaluating Initial Model

# Finding Threshold of Errors
errors = fg.get_params('error')
error_threshold = np.percentile(errors,75) + 1.5*(np.percentile(errors,75) - np.percentile(errors,25))
# Extract all fits that are above some error threshold, for further examination.
underfit_error_check = []
underfit_error_ICs = []  # Store the formatted information

for ind, res in enumerate(fg):
    if res.error > error_threshold:
        underfit_error_check.append(fg.get_model(ind, regenerate=True))
        # Extract the necessary fields from compiled_data using ind
        data_entry = compiled_data[ind]
        underfit_error_ICs.append(f"{data_entry['id']}_{data_entry['experience']}_IC{int(data_entry['component_number'].item())}")

print(f"Total Number of Models with Error > {error_threshold}: {len(underfit_error_check)}")

# Loop through the problem fits check the plots
for i, fm in enumerate(underfit_error_check):
    fig = fm.plot()
    # Save the figure with a name that includes the original index
    plt.savefig(f"../../../results/specparam/cleanModel/FlaggedPSDs/ErrorThreshold/{underfit_error_ICs[i]}.png", dpi=300, bbox_inches='tight')

# Finding Threshold of R^2
r2s = fg.get_params('r_squared')
r2_threshold = np.percentile(r2s,25) - 1.5*(np.percentile(r2s,75) - np.percentile(r2s,25))

# Extract all fits that are above some error threshold, for further examination.
underfit_r2_check = []
underfit_r2_ICs = []  # Store the formatted information

for ind, res in enumerate(fg):
    if res.r_squared < r2_threshold:
        underfit_r2_check.append(fg.get_model(ind, regenerate=True))
        data_entry = compiled_data[ind]
        underfit_r2_ICs.append(f"{data_entry['id']}_{data_entry['experience']}_IC{int(data_entry['component_number'].item())}")

print(f"Total Number of Models with R^2 < {r2_threshold}: {len(underfit_r2_check)}")

# Loop through the problem fits check the plots
for i, fm in enumerate(underfit_r2_check):
    #original_ind = int(IC_numbers[underfit_original_indices[i]].item())
    fig = fm.plot()
    # Save the figure with a name that includes the original index
    plt.savefig(f"../../../results/specparam/cleanModel/FlaggedPSDs/R2threshold/{underfit_r2_ICs[i]}.png", dpi=300, bbox_inches='tight')

# Removing Flagged Models
# Identifying Unqiquely Flagged Models
flagged_spectra = list(set(underfit_error_ICs + underfit_r2_ICs))
print(f"Total Number of Flagged Spectra: {len(flagged_spectra)}")

# Removing Models to Generate New SpecParam Model
# Create a new list to store the cleaned data
cleaned_data = []

# Iterate through the compiled_data list and only add dictionaries that are not flagged
for entry in compiled_data:
    # Extract the ID, experience, and component number to construct the flagged string
    entry_id = entry['id']
    experience = entry['experience']
    component_number = int(entry['component_number'].item())  # Extract scalar value from ndarray

    # Construct the identifier string for this entry
    identifier = f"{entry_id}_{experience}_IC{component_number}"

    # Check if the identifier is not in flagged_spectra
    if identifier not in flagged_spectra:
        cleaned_data.append(entry)

# Confirming that the right amount of spectra were removed
removed_entries_count = len(compiled_data) - len(cleaned_data)

if removed_entries_count == len(flagged_spectra):
    print("Validation successful: The number of flagged spectra matches the removed entries.")
else:
    print(f"Validation failed: {removed_entries_count} entries were removed, but there are {len(flagged_spectra)} flagged spectra.")

# Running SpecParam with Cleaner Model
spectra_list = [entry['spectra'] for entry in cleaned_data]
spectra_compiled = np.stack(spectra_list)
print(f"Spectra array shape: {spectra_compiled.shape}")
# Fit Model
fg = SpectralGroupModel(peak_width_limits=[2,8], min_peak_height=0.2,
                peak_threshold=2, max_n_peaks=6, verbose=False)
# Fit the power spectrum model across all components
fg.fit(freqs, spectra_compiled, freq_range)
# Check the overall results of the group fits and save as PDF
fg.save_report('../../../results/specparam/afterCleaning/mj_CLEAN_group_report')

# Save Frequency-by-Frequency Error Plot
compute_pointwise_error_group(fg, plot_errors=True)
plt.savefig('../../../results/specparam/afterCleaning/mj_CLEAN_frequencyError.png', dpi=300)

# Evaluating Remaining Models That Could be Poor
# Extract all fits that are above error=0.10, for further examination.
underfit_error_threshold = 0.100 # based off of the report output above
underfit_error_check = []
underfit_error_ICs = []  # Store the formatted information

for ind, res in enumerate(fg):
    if res.error > underfit_error_threshold:
        underfit_error_check.append(fg.get_model(ind, regenerate=True))
        data_entry = cleaned_data[ind]
        underfit_error_ICs.append(f"{data_entry['id']}_{data_entry['experience']}_IC{int(data_entry['component_number'].item())}")

print(f"Total Number of Models with Error > 0.10: {len(underfit_error_check)}")

# Loop through the problem fits check the plots
for i, fm in enumerate(underfit_error_check):
    fig = fm.plot()
    # Save the figure with a name that includes the original index
    plt.savefig(f"../../../results/specparam/afterCleaning/FlaggedPSDs/ErrorAbove0.10/{underfit_error_ICs[i]}.png", dpi=300, bbox_inches='tight')

# Extract all fits that are r^2 < 0.8, for further examination
underfit_r2_threshold = 0.8 # based off of the report output above
underfit_r2_check = []
underfit_r2_ICs = []  # Store the formatted information

for ind, res in enumerate(fg):
    if res.r_squared < underfit_r2_threshold:
        underfit_r2_check.append(fg.get_model(ind, regenerate=True))
        data_entry = cleaned_data[ind]
        underfit_r2_ICs.append(f"{data_entry['id']}_{data_entry['experience']}_IC{int(data_entry['component_number'].item())}")

print(f"Total Number of Models with R^2 < 0.8: {len(underfit_r2_check)}")

# Loop through the problem fits check the plots
for i, fm in enumerate(underfit_r2_check):
    #original_ind = int(IC_numbers[underfit_original_indices[i]].item())
    fig = fm.plot()
    # Save the figure with a name that includes the original index
    plt.savefig(f"../../../results/specparam/afterCleaning/FlaggedPSDs/R2Below0.80/{underfit_r2_ICs[i]}.png", dpi=300, bbox_inches='tight')

# Remove Remaining "Bad" Models After Subjective Review of PSDs
# Define Spectra to Remove
spectra_to_remove = ["mj02_watchingCypher1_IC9", "mj02_watchingCypher1_IC2"]
# Add to list of flagged spectra and export as a .csv file
flagged_spectra.extend(spectra_to_remove)
flagged_df = pd.DataFrame(flagged_spectra, columns=['Erroneous Models'])
flagged_df.to_csv("../../../results/specparam/afterCleaning/flagged_spectra.csv", index=False)

final_data = remove_spectra(cleaned_data, spectra_to_remove)
print(f"Removed spectrum from cleaned_data: {spectra_to_remove}")
print(f"Total number of removed spectra: {len(cleaned_data) - len(final_data)}")

# Compile Final Report for Analysis
spectra_list = [entry['spectra'] for entry in final_data]
spectra_compiled = np.stack(spectra_list)
print(f"Spectra array shape: {spectra_compiled.shape}")
# Fit Model
fg = SpectralGroupModel(peak_width_limits=[2,8], min_peak_height=0.2,
                peak_threshold=2, max_n_peaks=6, verbose=False)
# Fit the power spectrum model across all components
fg.fit(freqs, spectra_compiled, freq_range)
fg.save_report('../../../results/specparam/finalModel/mj_FINAL_group_report')

# Export Final List of Spectra for Analysis
with open("../../../results/specparam/finalModel/final_data.pkl", "wb") as f:
    pickle.dump(final_data, f)

print("Data saved as final_data.pkl in results/specparam/finalModel.")
