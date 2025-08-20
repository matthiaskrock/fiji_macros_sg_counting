import os
import shutil
import pandas as pd
import re

# === STEP 1: SORT FILES INTO FOLDER STRUCTURE ===
def sort_files(source_folder, destination_root):
    for file_name in os.listdir(source_folder):
        if file_name.endswith(".txt") and len(file_name) >= 13:
            strain = file_name[9:13]
            full_path = os.path.join(source_folder, file_name)

            # Determine media
            if "Glycerol" in file_name:
                media = "1,5% Glycerol"
            else:
                media = "EMM"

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


# === STEP 2: ONLY MERGE IN LEAF FOLDERS ===
def process_leaf_folders(root_folder):
    for subdir, dirs, files in os.walk(root_folder):
        # Check if leaf folder (no subdirectories)
        if not dirs:
            txt_files = [f for f in files if f.endswith(".txt")]
            if not txt_files:
                continue

            all_data = []
            cell_counter = 1
            folder_name = os.path.basename(subdir)

            for file in sorted(txt_files):
                file_path = os.path.join(subdir, file)
                try:
                    df = pd.read_csv(file_path, sep="\t", header=None, names=["Cell", "Spots"], skiprows=1)
                    df["Cell"] = df["Cell"].fillna(cell_counter)
                    df["Spots"] = pd.to_numeric(df["Spots"], errors='coerce')
                    df["Cell"] = df["Cell"].astype(int) + cell_counter - 1
                    cell_counter = df["Cell"].max() + 1
                    all_data.append(df)
                except Exception as e:
                    print(f"❌ Error reading {file_path}: {e}")
                    continue

            if all_data:
                final_df = pd.concat(all_data, ignore_index=True)

                # Clean folder name for safe filenames
                clean_folder_name = re.sub(r"[,%\s/\\]", "_", folder_name)

                # Save Excel and TXT
                 # === Generate a clean name from the full folder path
                relative_path = os.path.relpath(subdir, root_folder)
                clean_name = re.sub(r"[,%\s/\\]", "_", relative_path)

                excel_path = os.path.join(subdir, f"merged_data_{clean_name}.xlsx")
                txt_path = os.path.join(subdir, f"merged_data_{clean_name}.txt")

                final_df.to_excel(excel_path, index=False)
                final_df.to_csv(txt_path, sep="\t", index=False, header=False)
                
                print(f"✅ Saved: {excel_path}")
                print(f"✅ Saved: {txt_path}")


# === MAIN ===
if __name__ == "__main__":
    source_folder = input("Enter the source folder (with .txt files): ")
    destination_root = input("Enter the output root folder: ")

    print("\n📂 Sorting files into structured folders...")
    sort_files(source_folder, destination_root)

    print("\n📊 Processing only leaf subfolders...")
    process_leaf_folders(destination_root)

    print("\n🎉 All done.")
