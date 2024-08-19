%% Load SMD data

clear all
clc

trainDir = dir('../../UnknownUnknown/OmniAnomaly/ServerMachineDataset/test/');
kM = 1;
%for Th = 0.5:0.2:2.0
    Th = 1/sqrt(2);
for jM = 3:size(trainDir,1)

    dataM1 = dlmread(strcat([trainDir(jM).folder '\' trainDir(jM).name]));
    
    [index, col] = readSMD(strcat(['../../UnknownUnknown/OmniAnomaly/ServerMachineDataset/interpretation_label/' trainDir(jM).name ]));
    
    dataM1Label = dlmread(strcat(['../../UnknownUnknown/OmniAnomaly/ServerMachineDataset/test_label/' trainDir(jM).name]));
    
    windowL = 1000;
    %valid = 20;
    %epoch = 50;
    
    for anom = 1:size(col,2)
        
    
        tic
        [coeff,score] = pca(dataM1(:,col{anom}));
        load(strcat(['bestParametersV2_' trainDir(jM).name(1:end-4) '_expand.mat']))
        
        DERIV_NOISE = 0;
        dt = 0.1;
        InputSignalType = 'sphs';
        ModelName = 'SINDYc';
        polyorder = bestPoly;
        usesine = bestSin;%randi([1 2])-1;
        
        lambda = bestLamda;
        indices = col{anom};
        
        overlap = 15;
            %% Anomalous tests
        for j = 1:overlap    

            if(size(col{anom},1) > 2)
                if(index(anom,1)+windowL+(windowL/(overlap-1))*j < size(score,1) && index(anom,1)-windowL/2-(windowL/(overlap-1))*j > 0)
                    x = score(floor(index(anom,1)-windowL/2+(windowL/(overlap-1))*(j-1)):floor(index(anom,1)+windowL/2+(windowL/(overlap-1))*(j-1)),1:min(6,size(score,2)-1));
                    u = score(floor(index(anom,1)-windowL/2+(windowL/(overlap-1))*(j-1)):floor(index(anom,1)+windowL/2+(windowL/(overlap-1))*(j-1)),size(score,2));
                elseif(index(anom,1)+windowL+(windowL/(overlap-1))*j < size(score,1) && index(anom,1)-windowL/2-(windowL/(overlap-1))*j <= 0)

                    x = score(floor(-(windowL/(overlap-1))+1+(windowL/(overlap-1))*j):floor((windowL/(overlap-1))+1+(windowL/(overlap-1))*j),1:min(6,size(score,2)-1));
                    u = score(floor(-(windowL/(overlap-1))+1+(windowL/(overlap-1))*j):floor((windowL/(overlap-1))+1+(windowL/(overlap-1))*j),size(score,2));
                else
                    x = score(floor(size(score,1)-(2.5)*windowL+(windowL/(overlap-1))*j):floor(size(score,1)-(1.5)*windowL+(windowL/(overlap-1))*j),1:min(6,size(score,2)-1));
                    u = score(floor(size(score,1)-(2.5)*windowL+(windowL/(overlap-1))*j):floor(size(score,1)-(1.5)*windowL+(windowL/(overlap-1))*j),size(score,2));
        
                end

            elseif(size(col{anom},1) == 2)

                if(index(anom,1)+windowL+(windowL/(overlap-1))*j < size(score,1) && index(anom,1)-windowL/2-(windowL/(overlap-1))*j > 0)
                    x = [score(floor(index(anom,1)-windowL/2-(windowL/(overlap-1))*j):floor(index(anom,1)+windowL/2+(windowL/(overlap-1))*j),1) [score(floor(index(anom,1)-windowL/2-(windowL/(overlap-1))*j),1); diff(score(floor(index(anom,1)-windowL/2-(windowL/(overlap-1))*j):floor(index(anom,1)+windowL/2+(windowL/(overlap-1))*j),1))]];
                    u = score(floor(index(anom,1)-windowL/2-(windowL/(overlap-1))*j):floor(index(anom,1)+windowL/2+(windowL/(overlap-1))*j),size(score,2));

                elseif(index(anom,1)+windowL+(windowL/(overlap-1))*j < size(score,1) && index(anom,1)-windowL/2-(windowL/(overlap-1))*j <= 0)
                    
                    x = [score(floor(-(windowL/(overlap-1))+1+(windowL/(overlap-1))*j):floor((windowL/(overlap-1))+1+(windowL/(overlap-1))*j),1) [score(floor(-(windowL/(overlap-1))+1+(windowL/(overlap-1))*j),1); diff(score(floor(-(windowL/(overlap-1))+1+(windowL/(overlap-1))*j):floor((windowL/(overlap-1))+1+(windowL/(overlap-1))*j),1))]];
                    u = score(floor(-(windowL/(overlap-1))+1+(windowL/(overlap-1))*j):floor((windowL/(overlap-1))+1+(windowL/(overlap-1))*j),size(score,2));
                    
                else
                    x = [score(floor(size(score,1)-(2.5)*windowL+(windowL/(overlap-1))*j):floor(size(score,1)-(1.5)*windowL+(windowL/(overlap-1))*j),1) [score(floor(size(score,1)-(2.5)*windowL+(windowL/(overlap-1))*j),1); diff(score(floor(size(score,1)-(2.5)*windowL+(windowL/(overlap-1))*j):floor(size(score,1)-(1.5)*windowL+(windowL/(overlap-1))*j),1))]];
                    u = score(floor(size(score,1)-(2.5)*windowL+(windowL/(overlap-1))*j):floor(size(score,1)-(1.5)*windowL+(windowL/(overlap-1))*j),size(score,2));
        
                end

            else

                if(index(anom,1)+windowL+(windowL/(overlap-1))*j < size(score,1) && index(anom,1)-windowL/2-(windowL/(overlap-1))*j > 0)
                    x = [score(floor(index(anom,1)-windowL/2-(windowL/(overlap-1))*j):floor(index(anom,1)+windowL/2+(windowL/(overlap-1))*j),1) [score(floor(index(anom,1)-windowL/2-(windowL/(overlap-1))*j),1); diff(score(floor(index(anom,1)-windowL/2-(windowL/(overlap-1))*j):floor(index(anom,1)+windowL/2+(windowL/(overlap-1))*j),1))]];
                    u = zeros(size(x,1),1);

                elseif(index(anom,1)+windowL+(windowL/(overlap-1))*j < size(score,1) && index(anom,1)-windowL/2-(windowL/(overlap-1))*j <= 0)

                    x = [score(floor(-(windowL/(overlap-1))+1+(windowL/(overlap-1))*j):floor((windowL/(overlap-1))+1+(windowL/(overlap-1))*j),1) [score(floor(-(windowL/(overlap-1))+1+(windowL/(overlap-1))*j),1); diff(score(floor(-(windowL/(overlap-1))+1+(windowL/(overlap-1))*j):floor((windowL/(overlap-1))+1+(windowL/(overlap-1))*j),1))]];
                    u = zeros(size(x,1),1);
                else
                    x = [score(floor(size(score,1)-(2.5)*windowL+(windowL/(overlap-1))*j):floor(size(score,1)-(1.5)*windowL+(windowL/(overlap-1))*j),1) [score(floor(size(score,1)-(2.5)*windowL+(windowL/(overlap-1))*j),1); diff(score(floor(size(score,1)-(2.5)*windowL+(windowL/(overlap-1))*j):floor(size(score,1)-(1.5)*windowL+(windowL/(overlap-1))*j),1))]];
                    u = zeros(size(x,1),1);
        
                end
                
                
            end



            trainSINDYc
            XiVal{j} = Xi;
            
            %kNN = kNN + 1;
            %if(w == 1)
            %    break;
            %end
    
            XiPtest{jM-2}{anom} = Xi;
    
            [anomalyAnom(j), meanRhoJ(j)] = findConformalInterval(XiP,XiPtest{jM-2}{anom},bestKnn,anom,rho1, rho2, meanRho, bestRho1,bestRho2, bestMeanRho,Th);
    
        end    
        
        %if(w ~=1)
        %if(kNN > 10)
        [G,H] = find(anomalyAnom > 0);
        if(~isempty(G))
            anomaly{jM}(anom) = 1;%findConformalInterval(XiP,XiPtest{anom},bestKnn,anom,rho1, rho2, meanRho, bestRho1,bestRho2, bestMeanRho);
            mRhoJ = meanRhoJ(H);
            [R1, HImin] = min(mRhoJ);
            [R2, HImax] = max(mRhoJ);
            %if(R1 < bestRho1)
                minDev = bestRho1-R1;
            %end
                maxDev = R2 - bestRho2;
            if(minDev < 0 && maxDev > 0)
                XiPtest{jM-2}{anom} = XiVal{H(HImax)};
            elseif(minDev > 0 && maxDev < 0)
                XiPtest{jM-2}{anom} = XiVal{H(HImin)};
            else
                if(abs(minDev) > abs(maxDev))
                    XiPtest{jM-2}{anom} = XiVal{H(HImin)};
                else
                    XiPtest{jM-2}{anom} = XiVal{H(HImax)};
                end

            end

            
        else
            anomaly{jM}(anom) = 0;
            XiPtest{jM-2}{anom} = XiVal{1};
        end
        
        

        
        %end
           
        
        toc
    end
    
    
    %% Non Anomalous Tests
    
    
        tic
        [coeff,score] = pca(dataM1(:,col{1}));
        load(strcat(['bestParameters_' trainDir(jM).name(1:end-4) '_expand.mat']))
        DERIV_NOISE = 0;
        dt = 0.1;
        InputSignalType = 'sphs';
        ModelName = 'SINDYc';
        polyorder = bestPoly;
        usesine = bestSin;%randi([1 2])-1;
        
        lambda = bestLamda;
        indices = col{anom};
        windowL = 1000;
        kL = 1;
        overlap = windowL;
        for i = 1:overlap:size(score,1)-windowL
            %if(index(anom,1)+windowL < size(score,1))


            if(size(col{1},1) > 2)
                x = score(i:i+windowL,1:min(6,size(score,2)-1));
                u = score(i:i+windowL,size(score,2));
            elseif(size(col{1},1) == 2)
                x = [score(i:i+windowL,1:min(6,size(score,2)-1)) [score(i,1:min(6,size(score,2)-1)); diff(score(i:i+windowL,1:min(6,size(score,2)-1)))]];
                u = score(i:i+windowL,size(score,2));

            else
                x = [score(i:i+windowL,1:min(6,size(score,2))) [score(i,1:min(6,size(score,2))); diff(score(i:i+windowL,1:min(6,size(score,2))))]];

                u = zeros(size(x,1),1);

            end
            if(size(x,2) == 1)
                disp('here')
            end
                
            %else
            %    x = score(size(score,1)-windowL+1:size(score,1),1:min(6,size(score,2)-1));
            %    u = score(size(score,1)-windowL+1:size(score,1),size(score,2));
    
            %end
            trainSINDYc
            
            XiPFP{jM-2}{kL} = Xi;
            %kNN = kNN + 1;
            %if(w == 1)
            %    break;
            %end
            [anomalyFP{jM}(kL), dummy] = findConformalInterval(XiP,XiPFP{jM-2}{kL},bestKnn,1,rho1, rho2,meanRho, bestRho1,bestRho2, bestMeanRho,Th);
            kL
            kL = kL + 1;
            
        end
    
            
        [Acc, Prec, Rec, F1, TP, TN, FP, FN] = EvalAcc(anomaly{jM},anomalyFP{jM});
    
        F1Score(kM) = F1
        
        TPScore(kM) = TP;
        FPScore(kM) = FP;
        FNScore(kM) = FN;
        TNScore(kM) = TN;
            
        kM = kM + 1;
        %if(w ~=1)
        %if(kNN > 10)
        
        
        %end
           
        
        toc

        

    %% finding anomaly
    
    %load('machine1_1_learned_param.mat')
end
%end

Precision = sum(TPScore)/(sum(TPScore)+sum(FPScore))
Recall = sum(TPScore)/(sum(TPScore)+sum(FNScore))
Acc = (sum(TPScore)+sum(TNScore))/(sum(TPScore)+sum(TNScore)+sum(FPScore)+sum(FNScore))
F1Up = 2/(1/Precision + 1/Recall)


save('bigdatasetV2.mat')





function [y, meanRho] = findConformalInterval(XiP,XiPtest,kNN,anom, bestRho1, bestRho2, meanRho, bR1, bR2, bMeanRho, Th)



simCos = zeros(1,kNN-1);

    for j = 1:kNN-1
       simCos(j) = mean(cosineSimilarity(XiP{anom}{j},XiPtest));
    end


nonZsimCos = simCos(simCos ~= 0);

meanRho = mean(nonZsimCos)-bMeanRho;

meanRhoTr = (bR1+bR2)/2;
sdRhoTr = meanRhoTr - bR1;

%sixSigmaRange = [meanRhoTr - Th*sdRhoTr, meanRhoTr + Th*sdRhoTr];

sixSigmaRange = [bestRho1(anom) bestRho2(anom)];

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