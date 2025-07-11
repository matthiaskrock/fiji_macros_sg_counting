folder=getDirectory("Input Directory"); 
filenames=getFileList(folder);
savefolder=getDirectory("Output Directory");
X=filenames.length;
extension = ".vsi";
project = "/Users/matzekrock/Desktop/ilastik_pombe_pixel_class/pombe_pixel_class_sg.ilp";
type = "Probabilities";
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
        
		if (indexOf(ourname, "488") != -1) {
            suffix = "_488";
       	 } else if (indexOf(ourname, "560") != -1) {
            suffix = "_560";	
         } else {
            suffix = "";
        }
		
		// defines path for new directory
		counts_dir = savefolder+ File.separator +title+"_counts";
		// makes directory
		File.makeDirectory(counts_dir);
		
		if(roiManager("count")>0)
		{
			roiManager("Deselect");
			roiManager("Delete");
		}
		
		//try with average projection and see if it is smoother, or use gaussian blur or smoothen before analysing the area
		
		run("Z Project...", "projection=[Max Intensity]");
		run("Duplicate...", "title=Original duplicate");
		selectWindow("Original");
		idorig= getImageID();
		
	//	cellprob = "green";
	//	sgprob = "red"
		
		
		
		run("Run Pixel Classification Prediction", "projectfilename=["+project+"] input=["+idorig+"] pixelclassificationtype=[" +type+ "]");
		idclass = getImageID();
		//waitForUser
		run("Split Channels");
		//nImages = nImages;
		for (i = 0; i < nImages; i++) {
    		selectImage(i + 1); // Fiji images are 1-indexed
    		imgs = getTitle();
    
   			 if (endsWith(imgs, "(green)")) {
   		   	  cells = getImageID();
   		   	  rename("Cells");
   		   	  //selectImage(cells);
   		   	 // run("Duplicate...", "title=Cells duplicate");
   			 } else if (endsWith(imgs, "(blue)")) {
   		   	  spots = getImageID();
   		   	  rename("Spots");
   		   	  //run("Duplicate...", "title=Spots duplicate");
   			 }
			}
		selectImage(cells);
		run("Invert");
		run("Make Binary");
		
		selectImage(spots);
		run("Make Binary");
		run("Duplicate...", "title=spots_d duplicate");
		spots_d = getImageID();
		run("Divide...", "value=255.000");
		
		
		run("Set Measurements...", "  redirect=None decimal=3");
		
		selectImage(cells);
		run("Analyze Particles...", "  show=[Count Masks]  exclude");
		count_mask = getImageID();
		
		imageCalculator("Multiply create",count_mask,spots_d);
		result = getImageID();
		rename("Result");
		
		run("Set Measurements...", "area mean modal min shape redirect=Result decimal=3");
		
		selectImage(spots);
		run("Analyze Particles...", "  show=[Nothing] display exclude add");
		
		selectWindow("Results");
		saveAs("txt",savefolder+title+suffix+"_spotspercell");
		waitForUser

		

		
		
		// gets dimensions to add a scale
		selectWindow("Original");
		getDimensions(width, height, channels, slices, frames);
        pixelSize = getWidth();
        unit = getInfo("unit");
		// adds scale bar
		run("Scale Bar...", "width=10 height=6 thickness=4 font=14 color=White background=None location=[Lower Right] horizontal bold hide label");
		run("RGB Color");
		saveAs("png", savefolder+title+suffix+"_maxproj");
		close("Results"); 
        roiManager("Reset");
		run("Close All");
		}

}
print(thresh);
print(secthresh);
selectWindow("Log");
saveAs("txt", savefolder+title+suffix+"Log");