# General Imports to work with files
import scipy.io as sio
import os
import pandas as pd

# Loading from EEGLAB Datasets
# Step 1: Define a function to process each .mat file
def process_mat_file(filepath):
    # Load the .mat file
    data = sio.loadmat(filepath, spmatrix=False)

    # Extract variables of interest
    filename = data.get("filename", "Unknown_File")

    # Extract id and experience from filename
    part_id = filename[0][:4]
    experience = filename[0][5:]

    spectra = data.get("icaSpectra")
    component_number = data['dipfit_params']['component_number'].squeeze()
    areadk = data['dipfit_params']['areadk'].squeeze()

    # Return processed data as a dictionary
    return {
        'id': part_id,
        'experience': experience,
        'spectra': spectra,
        'areadk': areadk,
        'component_number': component_number
    }

# Step 2: Process all .mat files in a directory
def compile_spectra(directory):
    compiled_data = []  # To hold rows of data

    for file in os.listdir(directory):
        if file.endswith('.mat'):  # Only process .mat files
            filepath = os.path.join(directory, file)
            mat_data = process_mat_file(filepath)

            # Combine spectra with metadata
            for i in range(mat_data['spectra'].shape[0]):  # Iterate over rows
                compiled_data.append({
                    'id': mat_data['id'],
                    'experience': mat_data['experience'],
                    'areadk': mat_data['areadk'][i],
                    'component_number': mat_data['component_number'][i],
                    'spectra': mat_data['spectra'][i, :]
                })

    return compiled_data

# Step 3: Save compiled data as a structured NumPy array or exportable format
def save_compiled_data(compiled_data, output_file):
    # Convert compiled data to a DataFrame
    df = pd.DataFrame(compiled_data)
    df.to_csv(output_file, index=False)  # Save as a CSV file

# Removing remaining spectra
def remove_spectra(cleaned_data, identifiers):
    """
    Remove spectra from cleaned_data based on a list of identifiers.

    Parameters:
    - cleaned_data (list): The list of dictionaries to remove spectra from.
    - identifiers (list): A list of strings in the format '{id}_{experience}_IC{component_number}'.

    Returns:
    - list: The updated cleaned_data with specified spectra removed.
    """
    updated_data = [
        entry for entry in cleaned_data
        if f"{entry['id']}_{entry['experience']}_IC{int(entry['component_number'].item())}" not in identifiers
    ]
    return updated_data