import os
import pandas as pd

def process_txt_file(filepath):
    df = pd.read_csv(filepath, sep='\t', engine='python')
    grouped = df.groupby('Mode').agg(
        granules_per_cell=('Area', 'count'),
        mean_area=('Area', 'mean')
    ).reset_index()
    return grouped

def process_directory_tree(root_dir, output_dir=None):
    # If no output_dir is given, create "summaries" inside the root_dir
    if output_dir is None:
        output_dir = os.path.join(root_dir, "summaries")
    os.makedirs(output_dir, exist_ok=True)

    for root, dirs, files in os.walk(root_dir):
        txt_files = [f for f in files if f.endswith('.txt')]
        if not txt_files:
            continue

        all_data = []
        for file in txt_files:
            file_path = os.path.join(root, file)
            try:
                df_summary = process_txt_file(file_path)
                df_summary['source_file'] = file
                all_data.append(df_summary)
            except Exception as e:
                print(f"Failed to process {file_path}: {e}")

        if all_data:
            full_df = pd.concat(all_data, ignore_index=True)
            # Extract subfolder names from the path
            rel_path = os.path.relpath(root, root_dir)
            subfolders = rel_path.split(os.sep)
            summary_name = "_".join(subfolders) + '_summary.csv'
            output_path = os.path.join(output_dir, summary_name)
            full_df.to_csv(output_path, index=False)
            print(f"Saved summary to {output_path}")

# Example usage:
main_folder = '/Users/matzekrock/Desktop/20241113-14_histograms_area_mean_new'

# Option 1: Save summaries inside the root folder (default)
#process_directory_tree(main_folder)

# Option 2: Save summaries in a custom location
custom_output = '/Users/matzekrock/Desktop/20241113-14_histograms_area_mean_new'
process_directory_tree(main_folder, output_dir=custom_output)
