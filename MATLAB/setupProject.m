function report = setupProject()
%SETUPPROJECT Add project folders to the path and check installed products.
%   REPORT = SETUPPROJECT() adds the MATLAB and Simulink folders of this
%   repository to the search path and returns a table that lists each
%   product, whether the project requires it, and whether it is installed.
%
%   Run this once at the start of every MATLAB session.

rootFolder = fileparts(fileparts(mfilename("fullpath")));
addpath(fullfile(rootFolder, "MATLAB"), fullfile(rootFolder, "Simulink"));

Product = ["MATLAB"
    "Simulink"
    "Antenna Toolbox"
    "Optimization Toolbox"
    "Communications Toolbox"
    "Statistics and Machine Learning Toolbox"
    "RF Toolbox"
    "DSP System Toolbox"
    "Signal Processing Toolbox"];
% Communications Toolbox requires the DSP System and Signal Processing toolboxes.
Required = [true; true; true; true; true; true; false; true; true];

installedProducts = ver;
Installed = ismember(Product, string({installedProducts.Name}));
report = table(Product, Required, Installed);

missingProducts = Product(Required & ~Installed);
if isempty(missingProducts)
    disp("All required products are installed.")
else
    disp("Missing required products: " + join(missingProducts, ", "))
end
end
