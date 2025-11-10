# Final Analysis of Memphis Jookin Independent Components Using SpecParam
# Noisy models have been removed and the model and has been fine-tuned for use
# in our final analysis. All the spectra that we plan to use are saved under a
# pickle file labeled `final_data.pkl` in the `../data/` directory.

# Import Libraries
# General imports
import pandas as pd
import pickle

# Custom Functions
from analyze_mj01_components import *

# Load Spectra
with open("../../../results/specparam/finalModel/final_data.pkl", "rb") as f:
    final_data = pickle.load(f)

# Report Spectra values in the list
final_data_df = pd.DataFrame(final_data)
count_df = final_data_df.groupby(['id', 'experience']).size().reset_index(name='component_count')
count_df.to_csv('../../../results/specparam/finalModel/final_model_counts.csv',index=False)

# Fit Final SpecParam Group Model

# We do this to extract model metrics of interest
spectra_list = [entry['spectra'] for entry in final_data]
spectra_compiled = np.stack(spectra_list) # stack all power spectra
print(f"Spectra array shape: {spectra_compiled.shape}")
fg = SpectralGroupModel(peak_width_limits=[2,8], min_peak_height=0.2,
                peak_threshold=2, max_n_peaks=6, verbose=False)
# Define the frequency range to fit and the frequency range that was used to calculated power
freqs = np.arange(251)
freq_range = [1, 44]
# Fit the power spectrum model across all components
fg.fit(freqs, spectra_compiled, freq_range)

# Export Model Metrics and Peaks Values

# Extract peak parameters
peaks = fg.get_params('peak_params')  # 4 columns: cfs, pws, bws, model index
aps = fg.get_params('aperiodic_params')  # 2 columns: offsets, exps [in order of channels/models]
# Extract goodness-of-fit metrics
errors = fg.get_params('error')
r2s = fg.get_params('r_squared')

# Peaks Export
peaks_export = pd.DataFrame(peaks, columns=['cf', 'pw', 'bw', 'model_ind'])

# Convert Model Indices to integers to pull ICA numbers
peaks_export['model_ind'] = peaks_export['model_ind'].astype(int)

# Creating a column for frequency bands
def assign_freq_band(cf_value):
    if 4 <= cf_value < 8:
        return "theta"
    elif 8 <= cf_value < 12:
        return "alpha"
    elif 12 <= cf_value < 30:
        return "beta"
    elif 30 <= cf_value < 45:
        return "gamma"
    else:
        return None  # Default if cf doesn't fall within the specified ranges
peaks_export['freq_band'] = peaks_export['cf'].apply(assign_freq_band)

# Adding information regarding id, experience, areadk, and IC number
def extract_data(row):
    # Reference the dictionary from final_data using the model_ind value
    entry = final_data[row['model_ind']]
    return {
        'id': entry['id'],
        'experience': entry['experience'],
        'areadk': str(entry['areadk'][0]),  # Convert the ndarray-like value to a string
        'component_number': int(entry['component_number'].item())  # Extract as integer
    }

# Apply the extraction logic to each row in the DataFrame
extracted_peaks = peaks_export.apply(extract_data, axis=1)

# Create a new DataFrame from the extracted data and merge it with the original DataFrame
extracted_peaks_df = pd.DataFrame(list(extracted_peaks))
peaks_export = pd.concat([peaks_export, extracted_peaks_df], axis=1)

# Export to results folder
peaks_export.to_csv('../../../results/specparam/finalModel/peaks.csv', index=False)

# Aperiodic Parameters, R^2s, and Errors Export
# Ensure all arrays are 2D
r2s = r2s.reshape(-1, 1)  # Reshape r2s to (12, 1)
errors = errors.reshape(-1, 1)  # Reshape errors to (12, 1)

model_metrics = pd.DataFrame(
    data=np.hstack([aps, r2s, errors]),  # Horizontally stack arrays
    columns=["offset", "exp", "r2", "error"]  # Column names
)

# Add model_ind as integer
model_metrics["model_ind"] = np.arange(len(final_data), dtype=int)

# Define extract_data function with explicit integer conversion
def extract_data(row):
    model_index = int(row['model_ind'])  # Ensure integer type
    entry = final_data[model_index]
    return {
        'id': entry['id'],
        'experience': entry['experience'],
        'areadk': str(entry['areadk'][0]),  # Convert ndarray-like to string
        'component_number': int(entry['component_number'].item())  # Convert to integer
    }

# Apply the extraction logic
extracted_data = model_metrics.apply(extract_data, axis=1)

# Create a new DataFrame from the extracted data and merge it with the original DataFrame
extracted_metrics_df = pd.DataFrame(list(extracted_data))
model_metrics = pd.concat([model_metrics, extracted_metrics_df], axis=1)

# Export to results folder
model_metrics.to_csv('../../../results/specparam/finalModel/model_metrics.csv', index=False)

# Pulling out Peak Fits for Each Subject and Experience
# MJ01
analyze_mj01_components(
    final_data=final_data,
    subject_id='mj01',
    freqs=freqs,
    freq_range=freq_range,
    output_dir="../../../figures/specparam/"
)
