%% Lotka Anomaly Detection

clc
clear all
load('trainDataF8V2.mat')

windowL = 300;
kL = 1;
tic
for iM = 1:windowL:size(trainDataF8,1)-windowL
    
    x = trainDataF8(iM:iM+windowL-1,1:end-1);
    u = trainDataF8(iM:iM+windowL-1,end);
    InputSignalType = 'sine3';%'sine2'; sine3, %prbs; noise; sine2; sphs; 
    ONLY_TRAINING_LENGTH = 1;
    ENSEMBLE_DATA = 0;
    DERIV_NOISE = 0;
    dt = 0.01;
    %InputSignalType = 'sphs';
    polyorder = 3;
    usesine = 0;
    % lambda_vec = [.01,.01,0.1]; % sphs // WORKED IN MPC
    lambda_vec = [.0001,.01,0.01]; % sine2 // WORKED IN MPC
    eps = 0;
    trainSINDYc
    
    XiN{kL} = Xi;

    kL = kL + 1;
    

    
end



[rho1,rho2, meanRho] = findConformalInterval(XiN,30,kL);

toc

%% Testing each time point

load('testDataF8.mat')

load('testLabelsF8.mat')

P = size(testData,1)
tic
bF12 = 0;

kW = 1;
for iW = 1:windowL:size(testData,1)-windowL
    if(mod(iW,1000)==0)
        toc
        P
        iW
        tic
    end
    
    x = testData(iW:iW+windowL-1,1:end-1);
    u = testData(iW:iW+windowL-1,end);


    InputSignalType = 'sine3';%'sine2'; sine3, %prbs; noise; sine2; sphs; 
    ONLY_TRAINING_LENGTH = 1;
    ENSEMBLE_DATA = 0;
    DERIV_NOISE = 0;
    dt = 0.01;
    %InputSignalType = 'sphs';
    polyorder = 3;
    usesine = 0;
    % lambda_vec = [.01,.01,0.1]; % sphs // WORKED IN MPC
    lambda_vec = [.0001,.01,0.01]; % sine2 // WORKED IN MPC
    eps = 0;

    trainSINDYc

    XiTest{kW} = Xi;
    Th = 5.0;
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

%[Acc, Prec, Rec, F1] = EvalAccV2(anomalyAnom(windowL:end),testLabels(windowL:end))
[Acc2, Prec2, Rec2, F12] = EvalAccV2(anom,testLabels(1:size(anom2,2)))
[Acc, Prec, Rec, F1] = EvalAccV2(anom2,testLabels(1:size(anom2,2)))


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

%sixSigmaRange = [-bR2 bR2];

%sixSigmaRange = [-Th Th];

if(meanRho > sixSigmaRange(2) || meanRho < sixSigmaRange(1))
    
    y = 1;
else
    y = 0;
end





end


