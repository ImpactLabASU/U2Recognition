%% Load SMD data

clear all
clc

trainDir = dir('../../UnknownUnknown/OmniAnomaly/ServerMachineDataset/train/');


for j = 3:size(trainDir,1)
    dataM1 = dlmread(strcat([trainDir(j).folder '\' trainDir(j).name]));
    
    [index, col] = readSMD(strcat(['../../UnknownUnknown/OmniAnomaly/ServerMachineDataset/interpretation_label/' trainDir(j).name ]));
    
    
    
    windowL = 1000;
    valid = 30;
    epoch = 10;
    for anom = 1:1%size(col,2)
        
        spThresh = 0.3;
        badInd = [];
    %     for j = 1:size(col{anom},1)
    %         [G,H] = find(dataM1(:,col{anom}(j))==0);
    %         if(size(H,1)/size(dataM1,1) > spThresh)
    %             badInd = [badInd j];
    %         end
    %     end
        
        [coeff,score] = pca(dataM1(:,col{anom}));
    
        eK = 1;
        bestRho = 1000;
        while (eK < epoch)
            tic
        kNN = 1;
        DERIV_NOISE = 0;
        dt = 0.1;
        InputSignalType = 'sphs';
        ModelName = 'SINDYc';
        polyorder = randi([2 3]);
        usesine = 0;% randi([1 2])-1;
        range = 0.0001:0.0001:0.0005;
        lambda = range(randi([1,size(range,2)]));
        indices = col{anom};
        indices(badInd) = [];
        for i = 1:windowL:size(dataM1,1)-windowL
            
            if(size(col{anom},1) > 2)
                x = score(i:i+windowL-1,1:min(6,size(score,2)-1));
                u = score(i:i+windowL-1,size(score,2));
            elseif(size(col{anom},1) == 2)
                x = [score(i:i+windowL-1,1:min(6,size(score,2)-1)) [score(i,1:min(6,size(score,2)-1)); diff(score(i:i+windowL-1,1:min(6,size(score,2)-1)))]];
                u = score(i:i+windowL-1,size(score,2));

            else
                x = [score(i:i+windowL-1,1:min(6,size(score,2))) [score(i,1:min(6,size(score,2))); diff(score(i:i+windowL-1,1:min(6,size(score,2))))]];

                u = zeros(size(x,1),1);

            end
             
            trainSINDYc
            
            XiP{anom}{kNN} = Xi;
            kNN = kNN + 1;
            %if(w == 1)
            %    break;
            %end
            
        end
        %if(w ~=1)
        %if(kNN > 10)
        [rho1,rho2, meanRho] = findConformalInterval(XiP,valid,kNN,anom);
        if(rho1 ~= rho2)
            if(bestRho > rho2 - rho1)
                bestRho1 = rho1;
                bestRho2 = rho2;
                bestRho = rho2 - rho1;
                bestPoly = polyorder;
                bestSin = usesine;
                bestLamda = lambda;
                bestKnn = kNN;
                bestXiP = XiP;
                bestMeanRho = meanRho;
            end
            eK = eK + 1;
            
        end
        %end
           
        eK
        bestRho
        toc
        end
    
    
        %% finding anomaly
        
        %load('machine1_1_learned_param.mat')
        save(strcat([trainDir(j).name(1:end-4) '_learned_param_V2.mat']))
        save(strcat(['bestParams_' trainDir(j).name(1:end-4) '.mat']),'bestKnn','bestLamda','bestPoly','bestRho','bestRho1','bestRho2','bestSin','bestXiP','bestMeanRho');
    end
end



function [rho1, rho2, meanRho] = findConformalInterval(XiP,valid,kNN,anom)



simCos = zeros(kNN-1);
for k = 1:floor((1-valid/100)*(kNN-1))
    for j = k+1:floor((1-valid/100)*(kNN-1))
       simCos(k,j) = mean(cosineSimilarity(XiP{anom}{k},XiP{anom}{j}));
    end
end

nonZsimCos = simCos(simCos ~= 0);

meanRho = mean(nonZsimCos);


%% valid_data 
kNum = 1;
for k = floor((1-valid/100)*(kNN-1))+1:kNN-1
    for j = 1:floor((1-valid/100)*(kNN-1))
        simCosT(j) = mean(cosineSimilarity(XiP{anom}{k},XiP{anom}{j}));
    end
    
    meanSimCosT(kNum) = mean(simCosT)-meanRho;
    simCosT = [];
    kNum = kNum + 1;
end

[A,I] = sort(meanSimCosT);

medSimCosT = A(floor(size(meanSimCosT,2)/2));

stdCosT = std(meanSimCosT);

rho1 = medSimCosT - stdCosT;
rho2 = medSimCosT + stdCosT;


end





function similarity = cosineSimilarity(A, B)
    % Ensure that A and B have the same size
    
    for i = 1:size(A,2)
        if(sum(A(:,i).^2) == 0 && sum(B(:,i).^2) == 0)
            similarity(i) = 1;
        elseif(sum(A(:,i).^2) > 0 && sum(B(:,i).^2) > 0)
            similarity(i) = sum(A(:,i).*B(:,i))/(sqrt(sum(A(:,i).^2))*sqrt(sum(B(:,i).^2)));
        else
            similarity(i) = 0;
        end


    end
    % Normalize the rows of A and B
    
end





function [index, col] = readSMD(filename)

% Open the file for reading
fid = fopen(filename, 'r');
if fid == -1
    error('File could not be opened.');
end

% Initialize variables to store results
rangeMatrix = [];
numberCells = {};

% Read the file line by line
while ~feof(fid)
    % Get the line of data
    line = fgetl(fid);
    
    % Split the line into the range part and the numbers part
    parts = strsplit(line, ':');
    
    % Get the range part and the numbers part
    rangePart = parts{1};
    numbersPart = parts{2};
    
    % Split the range part into the start and end numbers
    range = str2num(rangePart); %#ok<ST2NM>
    startEnd = str2double(strsplit(rangePart, '-'));
    
    % Split the numbers part into a list of numbers
    numbers = str2double(strsplit(numbersPart, ','));
    
    % Store the start and end numbers in the matrix
    rangeMatrix = [rangeMatrix; startEnd];
    
    % Store the numbers in the cell array as a column vector
    numberCells{end+1} = numbers(:);
end

% Close the file
fclose(fid);

index = rangeMatrix;

col = numberCells;

end