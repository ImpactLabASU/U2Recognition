%% Test for threshold

clc
clear all
load('bigdataset.mat')

trainDir = dir('../../UnknownUnknown/OmniAnomaly/ServerMachineDataset/test/');

kM = 1;
%for Th = 0.5:0.2:2.0
    %Th = 1.2;
for jM = 3:size(trainDir,1)
    windowL = 1000;
    %valid = 20;
    %epoch = 50;
    thK = 1;
    tic
    for Th = 0.1:0.2:1.0
        for anom = 1:size(XiPtest{jM-2},2)
    
            load(strcat(['bestParameters_' trainDir(jM).name(1:end-4) '_expand.mat']))
            
            DERIV_NOISE = 0;
            dt = 0.1;
            InputSignalType = 'sphs';
            ModelName = 'SINDYc';
            polyorder = bestPoly;
            usesine = bestSin;%randi([1 2])-1;
            
            lambda = bestLamda;
    %        indices = col{anom};
            
            [anomalyV2{jM}(anom), dummy] = findConformalInterval(XiP,XiPtest{jM-2}{anom},bestKnn,anom,rho1, rho2, meanRho, bestRho1,bestRho2, bestMeanRho,Th);
    
        end
    
        load(strcat(['bestParameters_' trainDir(jM).name(1:end-4) '_expand.mat']))
        DERIV_NOISE = 0;
        dt = 0.1;
        InputSignalType = 'sphs';
        ModelName = 'SINDYc';
        polyorder = bestPoly;
        usesine = bestSin;%randi([1 2])-1;
        
        lambda = bestLamda;
        %indices = col{anom};
        windowL = 1000;
        kL = 1;
        overlap = windowL;
        for i = 1:size(XiPFP{jM-2},2)
    
            [anomalyFPV2{jM}(kL), dummy] = findConformalInterval(XiP,XiPFP{jM-2}{kL},bestKnn,1,rho1, rho2,meanRho, bestRho1,bestRho2, bestMeanRho,Th);
            
            kL = kL + 1;
        end
    
        [Acc, Prec, Rec, F1] = EvalAcc(anomalyV2{jM},anomalyFPV2{jM});
        
        F1Score(kM) = F1;
        PrecScore(kM) = Prec;
        
        F1Th(thK) = F1; 
        PrecTh(thK) = Prec;
        thK = thK + 1;
    end            
    [maxF1(kM), I] = max(F1Th);
    maxPrec(kM) = PrecTh(I(1));
    besttH(kM) = 0.1 + 0.2*(I(1)-1);
    kM = kM + 1;
    toc
    
end


function [y, meanRho] = findConformalInterval(XiP,XiPtest,kNN,anom, bestRho1, bestRho2, meanRho, bR1, bR2, bMeanRho, Th)



simCos = zeros(1,kNN-1);

    for j = 1:kNN-1
       simCos(j) = mean(cosineSimilarity(XiP{anom}{j},XiPtest));
    end


nonZsimCos = simCos(simCos ~= 0);

meanRho = mean(nonZsimCos)-bMeanRho;

meanRhoTr = (bR1+bR2)/2;
sdRhoTr = meanRhoTr - bR1;

sixSigmaRange = [meanRhoTr - Th*sdRhoTr, meanRhoTr + Th*sdRhoTr];

if(meanRho > sixSigmaRange(2) || meanRho < sixSigmaRange(1))
    
    y = 1;
else
    y = 0;
end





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