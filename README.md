# Intentional_binding
All files, code, data, for Measuring Intention academic journal publication.

# Instructions:
1. Inside Raw_data_real folder:
    - Place data folder: 'Control'
    - Place data folder: 'Experimental'
    - Create a new folder: 'Control_Processed'
    - Create a new folder: 'Experimental_Processed
2. Set your working directory to be your root project folder
3. Open 'Crunch_Data_in_Batch.m' & run it for both groups:
    - For Control Group Data:
        - Ensure data_dir is set to 'Control' folder
        - Ensure save_dir is set to 'Control_Processed' folder
    - For Experimental Group Data:
        - Ensure data_dir is set to 'Experimental' folder
        - Ensure save_dir is set to 'Experimental_Processed' folder

4. Open "Agency_Psychometric_Combined.m"

5. Generate the Psychometric Function Plot
    - Run Section: "Experimental Group - Psychometric Curve'
    - Run Section: "Control Group - Psychometric Curve"
    - Run Section: "Plotting Psychometric Fits Side-By-Side

6. Generate the PSE Box Plots
    - Run Section: "Comparing & Plotting the Mean PSEs - From Psychometric Functions"

7. Run PSE Statistics
    - Run Section: "Statistical Tests - PSEs"
    - Note: Bayesian Independent Samples T-Tests are done in 'Bayes.Rmd'

8. Generate the JND Box Plots
    - Run Section: "Comparing & Plotting the Mean JNDs - From Psychometric Functions"

9. Run JND Statistics
    - Run Section: "Statistical Tests - JNDs"
    - Note: Rank-Transformed Bayesian T-Test is done in 'Bayes.Rmd'