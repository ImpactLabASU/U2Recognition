%% SMD data preprocessing

clc 
clear all
trainDir = dir('../../UnknownUnknown/OmniAnomaly/ServerMachineDataset/train/');
trainDir = dir('../../UnknownUnknown/OmniAnomaly/ServerMachineDataset/test/');
smoothWindow = 500;
for jM = 3:size(trainDir,1)
    dataM1 = dlmread(strcat([trainDir(jM).folder '\' trainDir(jM).name]));
    
    dataM1sm = [];

    for i = 1:size(dataM1,2)
        dataM1sm(:,i) = smooth(dataM1(:,i),smoothWindow); 
        
    end



    [coeff,score,latent] = pca(dataM1sm);

pcaThresh = 1;

pcaThreshVal = latent(1)*pcaThresh/100;

[GL,HL] = find(latent > pcaThreshVal);

%GL = 1:6;

finalScoreData = score(:,GL);

DERIV_NOISE = 0;
dt = 0.1;
InputSignalType = 'sine2';
ModelName = 'SINDYc';
polyorder = 3;
usesine = 0;%randi([1 2])-1;

lambda = 0.5;
Th = 1.0;

windowL = 1000;
kL = 1;
XiN = [];
for i = 1:windowL:size(finalScoreData,1)-windowL

    x = finalScoreData(i:i+windowL-1,1:end-1);
    u = finalScoreData(i:i+windowL-1,end);

    trainSINDYc

    XiN{kL} = Xi;
    kL = kL + 1;

end

[rho1,rho2, meanRho] = findConformalInterval(XiN,30,kL);
rho1 
rho2


%% Testing for Anomaly


%for j = 3:3
    dataM1 = dlmread(strcat([testDir(jM).folder '\' testDir(jM).name]));
    testLabels = dlmread(strcat(['../../UnknownUnknown/OmniAnomaly/ServerMachineDataset/test_label/' testDir(jM).name]));
    

    for i = 1:size(dataM1,2)
        dataM1sm(:,i) = smooth(dataM1(:,i),smoothWindow); 
        
    end

%end

score = dataM1*coeff;

%[coeff,score,latent] = pca(dataM1sm);

%pcaThresh = 1;

%pcaThreshVal = latent(1)*pcaThresh/100;

%[G,H] = find(latent > pcaThreshVal);

finalScoreData = score(:,GL);

testData = finalScoreData;
P = size(testData,1)
tic
bF12 = 0;
windowL = 100;
kW = 1;
anom = [];
anomalyAnom2 = [];
XiTest = [];
for iW = 1:windowL:size(testData,1)-windowL
    if(mod(iW,1000)==0)
        toc
        P
        iW
        tic
    end
    
    x = testData(iW:iW+windowL-1,1:end-1);
    u = testData(iW:iW+windowL-1,end);


    

    trainSINDYc

    XiTest{kW} = Xi;
    
    %[anomalyAnom(iW), meanRhoJ(iW)] = findConformalIntervalTest(XiN,XiTest{iW-windowL+1},kL,rho1, rho2, meanRho,Th);
    [anomalyAnom2(kW), meanRhoJ2(kW)] = findConformalIntervalTest(XiN,XiTest{kW},kL,rho1, rho2, meanRho,Th);
    anom(iW:iW+windowL-1) = anomalyAnom2(kW)*ones(1,max(size(iW:iW+windowL-1)));
    kW = kW+1;

end

anom2 = anom;
anomaly_state = 0;
for i = 1:size(anom,2)
    if(testLabels(i) == 1 && anom2(i) == 1 && anomaly_state == 0)
        anomaly_state = 1;
        for j = i:-1:1
            if(testLabels(j) == 0)
                break;
            else
                if(anom2(j) == 0)
                    anom2(j) = 1;
                end
            end
        end

        for j = i:size(anom2,2)
            if(testLabels(j) == 0)
                break;
            else
                if(anom2(j) == 0)
                    anom2(j) = 1;
                end
            end
        end
    elseif(testLabels(i) == 0)
        anomaly_state = 0;
    end
    if(anomaly_state == 1)
        anom2(i) = 1;
    end
end
anomF{jM-2} = anom2;
%[Acc, Prec, Rec, F1] = EvalAccV2(anomalyAnom(windowL:end),testLabels(windowL:end))
[Acc2(jM -2), Prec2(jM-2), Rec2(jM-2), F12(jM-2)] = EvalAccV2(anom,testLabels(1:size(anom2,2)))




end






function [rho1, rho2, meanRho] = findConformalInterval(XiP,valid,kNN)



simCos = zeros(kNN-1);
for k = floor((kNN-1)*valid/100)+1:kNN-1
    for j = k+1:kNN-1
       simCos(k,j) = (cosineSimilarity(XiP{k},XiP{j}));
    end
end

nonZsimCos = simCos(simCos ~= 0);

meanRho = mean(nonZsimCos);


%% valid_data 
kNum = 1;
for k = 1:floor((kNN-1)*(valid/100))
    for j = floor((kNN-1)*valid/100)+1:kNN-1
        simCosT(j-(floor((kNN-1)*valid/100)+1)+1) = (cosineSimilarity(XiP{k},XiP{j}));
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

B = prctile(A,[25 75]);

rho1 = B(1);
rho2 = B(2);
%threshold = 0.5;

%val = prctile(abs(nonZsimCos),100*threshold);

end





function y = cosineSimilarity(A, B)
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

    similarity = 1-similarity;
    y = mean(similarity);
   % P = (A - B).^2;

   % G = P(P ~= 0);
   % similarity = sum(G)/max(size(G));
    % Normalize the rows of A and B
    
end


function [y, meanRho] = findConformalIntervalTest(XiP,XiPtest,kNN, bR1, bR2, bMeanRho, Th)



simCos = zeros(1,kNN-1);

    for j = 1:kNN-1
       simCos(j) = (cosineSimilarity(XiP{j},XiPtest));
    end


nonZsimCos = simCos(simCos ~= 0);

meanRho = mean(nonZsimCos)-bMeanRho;

meanRhoTr = (bR1+bR2)/2;
sdRhoTr = meanRhoTr - bR1;

sixSigmaRange = [meanRhoTr - Th*sdRhoTr, meanRhoTr + Th*sdRhoTr];

sixSigmaRange = [bR1 bR2];

%sixSigmaRange = [-bR2 bR2];

%sixSigmaRange = [-Th Th];

if(meanRho > sixSigmaRange(2) || meanRho < sixSigmaRange(1))
    
    y = 1;
else
    y = 0;
end





end



