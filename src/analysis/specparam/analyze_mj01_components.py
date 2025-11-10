import numpy as np
import matplotlib.pyplot as plt
from specparam import SpectralGroupModel


def analyze_mj01_components(final_data, subject_id, freqs, freq_range, output_dir):
    # Define experiences and their groupings
    experience_groups = {
        "pre_baseline": ["pre_baseline"],
        "watching_dance": ["mj02Battle1", "mj02Battle2", "watchingCypher1", "watchingCypher2"],
        "choreographed_dance": ["choreoSync1", "choreoSync2"],
        "improvised_dance": ["mj01Battle", "freestyleMirror", "mj01Cypher"],
        "end_baseline": ["end_baseline"],
    }

    # Helper function to extract data from models
    def extract_data(model, indices):
        peak_fits = []
        ap_fits = []
        for ind in indices:
            fm = model.get_model(ind=ind, regenerate=True)
            peak_fits.append(fm._peak_fit)
            ap_fits.append(fm._ap_fit)
        return np.array(peak_fits), np.array(ap_fits)

    # Get all unique component numbers for the subject
    unique_components = np.unique([
        entry['component_number'][0][0]
        for entry in final_data
        if entry['id'] == subject_id
    ])

    for component in unique_components:
        print(f"Processing component {component} for subject {subject_id}...")

        # Filter data for the current component
        component_data = [
            entry for entry in final_data
            if entry['id'] == subject_id and entry['component_number'][0][0] == component
        ]

        # Model the Extracted Spectra
        idIC_spectra = [entry['spectra'] for entry in component_data]
        idIC_spectra_compiled = np.stack(idIC_spectra)
        print(f"Spectra array shape for component {component}: {idIC_spectra_compiled.shape}")

        model = SpectralGroupModel(peak_width_limits=[2, 8], min_peak_height=0.2,
                                   peak_threshold=2, max_n_peaks=6, verbose=False)
        model.fit(freqs, idIC_spectra_compiled, freq_range)

        # Match indices of experiences
        experience_indices = {key: [] for key in experience_groups.keys()}
        for idx, entry in enumerate(component_data):
            experience = entry["experience"]
            for group, sub_experiences in experience_groups.items():
                if experience in sub_experiences:
                    experience_indices[group].append(idx)

        # Compute averages and full ranges for each group
        average_data = {}
        for group, indices in experience_indices.items():
            if indices:
                peak_data, ap_data = extract_data(model, indices)
                average_peak = np.mean(peak_data, axis=0)
                full_range_peak = (np.min(peak_data, axis=0), np.max(peak_data, axis=0))
                average_ap = np.mean(ap_data, axis=0)
                average_data[group] = {
                    "average_peak": average_peak * 10,
                    "full_range_peak": (
                        full_range_peak[0] * 10,
                        full_range_peak[1] * 10,
                    ),
                    "average_ap": average_ap * 10,
                }

        # Plot results
        freq_axis = np.arange(1, 45)
        colormap = plt.colormaps['tab10']
        colors = {
            "pre_baseline": colormap(0),
            "watching_dance": colormap(1),
            "choreographed_dance": colormap(2),
            "improvised_dance": colormap(3),
            "end_baseline": colormap(4),
        }

        plt.figure()
        for group, data in average_data.items():
            avg_peak = data["average_peak"]
            full_range_peak = data["full_range_peak"]
            avg_ap = data["average_ap"]

            combined_peak = avg_peak + avg_ap
            full_range_combined = (
                full_range_peak[0] + avg_ap,
                full_range_peak[1] + avg_ap,
            )
            plt.plot(freq_axis, combined_peak, label=f"{group}", color=colors[group], linewidth=3)
            plt.fill_between(freq_axis, full_range_combined[0], full_range_combined[1], color=colors[group], alpha=0.2)
            plt.plot(freq_axis, avg_ap, linestyle="--", color=colors[group], linewidth=2)

        plt.xlabel("Frequency (Hz)")
        plt.ylabel("Power (dB)")
        plt.title(f"Peak Fit + AP Fit and AP Fit for Component {component}")
        plt.legend()
        plt.savefig(f"{output_dir}/final_model_compiled_spectra/png/{subject_id}_IC{component}_spectraAP.png")
        plt.savefig(f"{output_dir}/final_model_compiled_spectra/svg/{subject_id}_IC{component}_spectraAP.svg")
        plt.show()

        plt.figure()
        for group, data in average_data.items():
            avg_peak = data["average_peak"]
            full_range_peak = data["full_range_peak"]
            plt.plot(freq_axis, avg_peak, label=f"{group}", color=colors[group], linewidth=3)
            plt.fill_between(freq_axis, full_range_peak[0], full_range_peak[1], color=colors[group], alpha=0.2)

        plt.xlabel("Frequency (Hz)")
        plt.ylabel("Power (dB)")
        plt.title(f"Peak Fit for Component {component}")
        plt.legend()
        plt.savefig(f"{output_dir}/final_model_compiled_spectra/png/{subject_id}_IC{component}_flatSpectra.png")
        plt.savefig(f"{output_dir}/final_model_compiled_spectra/svg/{subject_id}_IC{component}_flatSpectra.svg")
        plt.show()

        # Individual spectra plots
        for ind in range(len(model)):
            fm = model.get_model(ind=ind, regenerate=True)
            dataset = component_data[ind]
            fm.plot()
            plt.savefig(
                f"{output_dir}/final_model_individual_spectra/{dataset['id']}_{dataset['experience']}_IC{int(dataset['component_number'].item())}.png")
