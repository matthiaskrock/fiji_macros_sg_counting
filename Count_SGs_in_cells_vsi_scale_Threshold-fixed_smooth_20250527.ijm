folder=getDirectory("Choose a Directory to PROCESS"); 
filenames=getFileList(folder);
savefolder=getDirectory("Choose a Directory to SAVE the processed files");
X=filenames.length;
extension = ".vsi";
for(i=0;i<X;i++)
{
	file_to_open=folder+filenames[i];
	print("loop" +i+" of" +X);
	print(file_to_open);
	if (filenames[i].endsWith(extension)) {
        open(file_to_open);
        ourname = getTitle();
        dotIndex = indexOf(ourname, ".");
        title = substring(ourname, 0, dotIndex);
        // reads filename and checks if it contains 488 or 560 as channel 
        // information to add it to the name afterwards
       
       if (indexOf(ourname, "488") != -1) {
            suffix = "_488";
        } else if (indexOf(ourname, "560") != -1) {
            suffix = "_560";
        } else {
            suffix = "";
        }
		
		if(roiManager("count")>0)
		{
			roiManager("Deselect");
			roiManager("Delete");
		}
		
		//try with average projection and see if it is smoother, or use gaussian blur or smoothen before analysing the area
		
		run("Z Project...", "projection=[Max Intensity]");
		run("Duplicate...", "title=Original duplicate");
		selectWindow("Original");
		wait(500);
		run("Duplicate...", "title=Mask duplicate");
		wait(500);
		selectWindow("Mask");
		wait(500);
		//Changed from otsu to huang for -glucose. For KCL Otsu works well
		//Huang not ideal, try Triangle -> not good either
		// Mean was ok but also not great
		//try Li
		//setAutoThreshold("Otsu dark");
		//wait(500);
		run("Threshold...");
		setThreshold(20, 65535, "raw");
		run("Close");
		setOption("BlackBackground", true);
		wait(500);
		run("Convert to Mask");
		wait(500);
		selectWindow("Original");
		run("Smooth");
		//removed area mean min
		run("Set Measurements...", "redirect=Original decimal=3");
		wait(500);
		selectWindow("Mask");
		run("Analyze Particles...", "size=10-Infinity exclude overlay add");
	
			for (j=0;j<roiManager("count");j++)
			{
				selectWindow("Original");
				roiManager("Select",j);
				// add secondary threshold and replace find maxima with analyze particles, redirect image again to roi? look how to do that
				run("Find Maxima...","prominence=50 output=Count exclude");
			}
		wait(500);
		selectWindow("Results");
		saveAs("txt",savefolder+title+suffix+"_spotspercell");
		selectWindow("Original");
		getDimensions(width, height, channels, slices, frames);
        pixelSize = getWidth();
        unit = getInfo("unit");

        // Check if metadata contains necessary scale information
        //if (unit != "" && pixelSize > 0) {
          //  run("Set Scale...", "distance=" + pixelSize + " known=1 unit=" + unit);
        //} else {
          //  print("Scale metadata information not found for file: " + file_to_open);
        //}
		run("Scale Bar...", "width=10 height=6 thickness=4 font=14 color=White background=None location=[Lower Right] horizontal bold hide label");
		run("RGB Color");
		saveAs("png", savefolder+title+suffix+"_maxproj");
		close("Results"); 
        roiManager("Reset");
		run("Close All");
		}

}
