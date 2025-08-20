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

    # After copying, merge txt files per destination subfolder
    concatenate_txt_in_subfolders(destination_root)

def concatenate_txt_in_subfolders(root_folder):
    for root, dirs, files in os.walk(root_folder):
        txt_files = [f for f in files if f.endswith(".txt")]
        if txt_files:
            dfs = []
            for f in txt_files:
                file_path = os.path.join(root, f)
                try:
                    df = pd.read_csv(file_path, sep="\t", engine="python")
                    df["source_file"] = f  # keep track of origin
                    dfs.append(df)
                except Exception as e:
                    print(f"⚠️ Could not read {file_path}: {e}")

            if dfs:
                combined_df = pd.concat(dfs, ignore_index=True)

                # Save combined TXT
                combined_txt_path = os.path.join(root, "combined.txt")
                combined_df.to_csv(combined_txt_path, sep="\t", index=False)

                # Save combined XLSX
                combined_xlsx_path = os.path.join(root, "combined.xlsx")
                combined_df.to_excel(combined_xlsx_path, index=False)

                print(f"📑 Combined {len(txt_files)} files in {root} → combined.txt & combined.xlsx")

if __name__ == "__main__":
    source_folder = "/Users/matzekrock/Desktop/20241113-14_Output"
    destination_root = "/Users/matzekrock/Desktop/20241113-14_Histograms_ilastik"

    if source_folder in destination_root:
        print("❌ Destination folder must not be inside the source folder.")
    else:
        print("\n📂 Sorting files into structured folders...\n")
        sort_files(source_folder, destination_root)
