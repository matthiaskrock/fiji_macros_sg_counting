import os
import shutil
import pandas as pd

def sort_files(source_folder, destination_root):
    if not os.path.isdir(source_folder):
        print(f"❌ Source folder does not exist: {source_folder}")
        return

    for file_name in os.listdir(source_folder):
        if file_name.endswith(".txt") and len(file_name) >= 13:
            strain = file_name[9:13]
            full_path = os.path.join(source_folder, file_name)

            # Determine media
            media = "1M KCl" if "KCl" in file_name else "YES"

            # Determine channel
            if "488" in file_name:
                channel = "488"
            elif "560" in file_name:
                channel = "560"
            else:
                channel = "Unknown"

            # Create destination folder
            dest_folder = os.path.join(destination_root, strain, media, channel)
            os.makedirs(dest_folder, exist_ok=True)

            # Copy file
            shutil.copy2(full_path, os.path.join(dest_folder, file_name))
            print(f"✅ Copied: {file_name} → {dest_folder}")

if __name__ == "__main__":
    source_folder = "/Users/matzekrock/Desktop/20241113-14_Output"
    destination_root = "/Users/matzekrock/Desktop/20241113-14_histograms_area_mean_new"

    if source_folder in destination_root:
        print("❌ Destination folder must not be inside the source folder.")
    else:
        print("\n📂 Sorting files into structured folders...\n")
        sort_files(source_folder, destination_root)
