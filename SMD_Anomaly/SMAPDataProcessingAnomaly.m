%% SMD data preprocessing

clc 
clear all
trainDir = dir('../../UnknownUnknown/SMAP/SMAP/*_train*');
testDir = dir('../../UnknownUnknown/SMAP/SMAP/*_test.*');
testLabelDir = dir('../../UnknownUnknown/SMAP/SMAP/*_test_label.*');

smoothWindow = 10;
for jM = 1:size(trainDir,1)
    dataM1 = readNPY(strcat([trainDir(jM).folder '\' trainDir(jM).name]));
    
    dataM1sm = [];

    for i = 1:size(dataM1,2)
        dataM1sm(:,i) = smooth(dataM1(:,i),smoothWindow); 
        
    end



    [coeff,score,latent] = pca(dataM1sm(:,2:10));

pcaThresh = 0.01;

pcaThreshVal = latent(1)*pcaThresh/100;

[GL,HL] = find(latent > pcaThreshVal);

%GL = 1:6;

finalScoreData = score(:,GL(1:min(6,size(GL,1))));
redo = 1;
DERIV_NOISE = 0;
dt = 0.1;
InputSignalType = 'sine2';
ModelName = 'SINDYc';
polyorder = 1;
usesine = 0;%randi([1 2])-1;

lambda = 0.5;
Th = 1.0;
pastTrigger = [];
windowL = 1000;
pw = 0;
if(redo)
kL = 1;
XiN = [];

%[windowIndex] = findWindows(finalScoreData(:,1));

for iM = 1:windowL:size(finalScoreData,1)-windowL
    iM
    tic
    x = finalScoreData(iM:iM+windowL-1,1:end-1);
    u = finalScoreData(iM:iM+windowL-1,end);

    x_upsampled = linspace(1, size(x,1), 100 * size(x,1));
    % Perform the interpolation (upsampling)
    for jk = 1:size(x,2)
        y_upsampled(:,jk) = (interp1(1:size(x,1), x(:,jk), x_upsampled, 'linear'));
    end
    u_upsampled = interp1(1:size(x,1), u, x_upsampled, 'linear');
    x = (y_upsampled);
    u = (u_upsampled);

    trainSINDYc
    w
    if(w == 0)
        pw = pw + 1;
    end
    if(w == 1 && kL > 1)
        if(~isempty(pastTrigger))
            pastTrigger = [pastTrigger kL];
            XiN{kL} = [];
        else
            XiN{kL} = XiN{kL-1};
        end
    elseif ((kL == 1 && w == 1) )
        XiN{kL} = [];
        pastTrigger = [pastTrigger kL];
    
    else
        XiN{kL} = Xi;
        if(~isempty(pastTrigger))
            for kp = 1:size(pastTrigger,2)
                XiN{pastTrigger(kp)} = Xi;
            end
            pastTrigger = [];
        end
    end
    kL = kL + 1;
    toc

end

else

    load('HyperSMAP.mat')
end
[rho1,rho2, meanRho, GX,HX] = findConformalInterval(XiN,30,kL);
rho1 
rho2
redo = 1;

%% Testing for Anomaly


%for j = 3:3
    dataM1 = readNPY(strcat([testDir(jM).folder '\' testDir(jM).name]));
    testLabels = readNPY(strcat(['../../UnknownUnknown/SMAP/SMAP/' testLabelDir(jM).name]));
    
    dataM1sm = [];
    for i = 1:size(dataM1,2)
        dataM1sm(:,i) = smooth(dataM1(:,i),smoothWindow); 
        
    end

%end

score = dataM1(:,12:size(coeff,2)+12-1)*coeff;

%[coeff,score,latent] = pca(dataM1sm);

%pcaThresh = 1;

%pcaThreshVal = latent(1)*pcaThresh/100;

%[G,H] = find(latent > pcaThreshVal);

finalScoreData = score(:,GL(1:min(6,size(GL,1))));

testData = finalScoreData;
P = size(testData,1)
tic
bF12 = 0;
windowL = 1000;
kW = 1;
anom = [];
anomalyAnom2 = [];
if(redo)

XiTest = [];
end
for iW = 1:windowL:size(testData,1)-windowL
    iW
    tic
    if(mod(iW,1000)==0)
        toc
        P
        iW
        tic
    end
    if(redo)
    x = testData(iW:iW+windowL-1,1:end-1);
    u = testData(iW:iW+windowL-1,end);

    x_upsampled = linspace(1, size(x,1), 100 * size(x,1));
    % Perform the interpolation (upsampling)
    for jk = 1:size(x,2)
        y_upsampled(:,jk) = (interp1(1:size(x,1), x(:,jk), x_upsampled, 'linear'));
    end
    u_upsampled = interp1(1:size(x,1), u, x_upsampled, 'linear');
    x = (y_upsampled);
    u = (u_upsampled);
     

    trainSINDYc

    XiTest{kW} = Xi;
    end
    
    %[anomalyAnom(iW), meanRhoJ(iW)] = findConformalIntervalTest(XiN,XiTest{iW-windowL+1},kL,rho1, rho2, meanRho,Th);
    [anomalyAnom2(kW), meanRhoJ2(kW)] = findConformalIntervalTest(XiN,XiTest{kW},kL,rho1, rho2, meanRho,Th, GX,HX);
    %if(w == 1)
    %    anomalyAnom2(kW) = 1;
    %end
    anom(iW:iW+windowL-1) = anomalyAnom2(kW)*ones(1,max(size(iW:iW+windowL-1)));
    kW = kW+1;
    toc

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
anomF{jM} = anom2;
%[Acc, Prec, Rec, F1] = EvalAccV2(anomalyAnom(windowL:end),testLabels(windowL:end))
[Acc2(jM ), Prec2(jM), Rec2(jM), F12(jM)] = EvalAccV2(anom,testLabels(1:size(anom2,2)))




end
if(redo)
save('HyperSMAP.mat')
end




function [rho1, rho2, meanRho, G,H] = findConformalInterval(XiP,valid,kNN)



simCos = zeros(kNN-1);
for k = floor((kNN-1)*valid/100)+1:kNN-1
    for j = k+1:kNN-1
       simCos(k,j) = (cosineSimilarity(XiP{k},XiP{j}));
    end
end

[G,H] = find(simCos > 0.99);


nonZsimCos = simCos(simCos > 0);

meanRho = mean(nonZsimCos);
%rho1 = meanRho + std(nonZsimCos);
%rho2 = meanRho - std(nonZsimCos);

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

B = prctile(A,[20 80]);
Th = 0;
rho1 = (1+Th)*B(1);
rho2 = (1-Th)*B(2);
%threshold = 0.5;

%val = prctile(abs(nonZsimCos),100*threshold);

end





function y = cosineSimilarity(A, B)
    % Ensure that A and B have the same size
    y = 0;
    similarity = 0;
    for j = 1:size(A,2)
%         if(sum(A(:,i).^2) == 0 && sum(B(:,i).^2) == 0)
%             similarity(i) = 1;
%         elseif(sum(A(:,i).^2) > 0 && sum(B(:,i).^2) > 0)
%             similarity(i) = sum(A(:,i).*B(:,i))/(sqrt(sum(A(:,i).^2))*sqrt(sum(B(:,i).^2)));
%         else
%             similarity(i) = 0;
%         end
        for i = 1:size(A,1)
            if((A(i,j)) > 0 && B(i,j) > 0)
                similarity = similarity + 1;
            elseif(A(i,j) < 0 && B(i,j) < 0)
                similarity = similarity + 1;
            else
                similarity = similarity + 0;
            end
        end
        


%         for j = 1:size(A,1)
%             if( B(i,j) ~=0)
%                 y = y + A(i,j)/B(i,j);
%             else
%                 y = y + 0;
%             end
% 
% 
%         end

    end
    if(isempty(A))
        y = 0;
        return
    end
    y = similarity/(size(A,1)*size(A,2));

    %y = y/(size(A,1)*size(A,2));

   


   
end


function [y, meanRho] = findConformalIntervalTest(XiP,XiPtest,kNN, bR1, bR2, bMeanRho, Th, GX,HX)



simCos = zeros(1,kNN-1);

    for j = 1:kNN-1
       simCos(j) = (cosineSimilarity(XiP{j},XiPtest));
    end



nonZsimCos = simCos(simCos ~= 0);

meanRho = mean(nonZsimCos);

meanRhoTr = (bR1+bR2)/2;
sdRhoTr = meanRhoTr - bR1;

sixSigmaRange = [meanRhoTr - Th*sdRhoTr, meanRhoTr + Th*sdRhoTr];

sixSigmaRange = [bR1 bR2]

%sixSigmaRange = [-bR2 bR2];

%sixSigmaRange = [-Th Th];
Th = 0;
if(meanRho > (1+Th)*sixSigmaRange(1) || meanRho < (1+Th)*sixSigmaRange(2))
    
    y = 1;
else
    y = 0;
end





end

function windows = findWindows(A)
    % Initialize an empty array to hold the start and end indices
    windows = [];
    epsilon = A(1)/100;
    % Initialize start index for the varying region
    startIdx = 1;
    
    % Loop through the array to identify constant regions
    i = 2;
    while i <= length(A)
        % Check for constant regions of at least 10 elements
        if abs(A(i) - A(i-1)) < epsilon
            count = 1;
            while i <= length(A) && (abs(A(i) - A(i-1)) < epsilon)
                count = count + 1;
                i = i + 1;
            end
            
            % If a constant region is found with at least 10 elements
            if count >= 10*100
                % Record the varying region before the constant region
                if startIdx < i - count
                    windows = [windows; startIdx, i - count];
                end
                % Skip to the end of the constant region
                startIdx = i;
            end
        else
            i = i + 1;
        end
    end
    
    % Capture the last varying region, if it exists
    if startIdx <= length(A)
        windows = [windows; startIdx, length(A)];
    end
end

