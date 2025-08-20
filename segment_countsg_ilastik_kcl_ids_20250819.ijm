
folder=getDirectory("Input Directory"); 
filenames=getFileList(folder);
savefolder=getDirectory("Output Directory");
X=filenames.length;
extension = ".vsi";
project = "/Users/matzekrock/Desktop/ilastik_pombe_pixel_class/pombe_pixel_class_kcl.ilp";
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
		
	
		
		run("Z Project...", "projection=[Max Intensity]");
		run("Duplicate...", "title=Original duplicate");
		//selectWindow("Original");
		idorig= getImageID();
		//set scale
		selectImage(idorig);
		getDimensions(width, height, channels, slices, frames);
        pixelSize = getWidth();
        unit = getInfo("unit");
        
        selectImage(idorig);
        
	//	cellprob = "green";
	//	sgprob = "red"
		
		
		
		run("Run Pixel Classification Prediction", "projectfilename=["+project+"] input=["+idorig+"] pixelclassificationtype=[" +type+ "]");
		wait(500);
		idclass = getImageID();
		rename("RGB");
		selectImage(idclass);
		//waitForUser
	
		run("Split Channels");
		//nImages = nImages;
		for (j = 0; j < nImages; j++) {
    		selectImage(j + 1); // Fiji images are 1-indexed
    		imgs = getTitle();
    
   			 if (startsWith(imgs, "C2")) {
   		   	  cells = getImageID();
   		   	  rename("Cells");
   		   	  //selectImage(cells);
   		   	 // run("Duplicate...", "title=Cells duplicate");
   			 } else if (startsWith(imgs, "C3")) {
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
		//size in pixels, one cell is around 150 pixels so I will use 50 for smaller cells to be detected
		run("Analyze Particles...", "size=50-Infinity show=[Count Masks]  exclude");
		count_mask = getImageID();
		
		imageCalculator("Multiply create",count_mask,spots_d);
		result = getImageID();
		rename("Result");
		
		run("Set Measurements...", "area mean modal min shape redirect=Result decimal=3");
		
		selectImage(spots);
		//to identify spots and not random single pixels, size 0.1 does not change much specially in YES, try 3, 1 does not change much
		run("Analyze Particles...", " size=5-Infinity show=[Nothing] display exclude add");
		
		selectWindow("Results");
		saveAs("txt",savefolder+title+suffix+"_spotspercell");
		

		

		
		
		// gets dimensions to add a scale
		
		// adds scale bar
		run("Scale Bar...", "width=10 height=6 thickness=4 font=14 color=White background=None location=[Lower Right] horizontal bold hide label");
		run("RGB Color");
		saveAs("png", savefolder+title+suffix+"_maxproj");
		close("Results"); 
        roiManager("Reset");
		run("Close All");
		}

}
