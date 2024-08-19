%% Model parameter distribution

clc
clear all
close all
ModelF8Stuck = 'F8ModelProbStuck.mat';
ModelF8Slow = 'F8ModelProbSlow.mat';
UAVSimG = 'UAVSimG.mat';
UAVEMA = 'LVModelProb.mat';


load(ModelF8Stuck)
dataA = [];
dataB = [];
for i = 1:size(XiTest,2)
    if(anomalyAnom2(i) == 1)
        
        dataA = [dataA XiTest{i}];
    else

        dataB = [dataB XiN{i}];
    end

end
X = reshape(dataA(:,:),[],1);
Y = reshape(dataB(:,:),[],1); 

[G,H] = find(abs(X) < 10^(-4));
X(H) = [];
[G,H] = find(abs(Y) < 10^(-4));
Y(H) = [];

[pdf_valuesA, x_valuesA] = ksdensity(X);
% Plot the estimated PDF
%figure;
subplot(1,4,1)
semilogx(x_valuesA, (pdf_valuesA)*10^4, 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
hold on
[pdf_valuesB, x_valuesB] = ksdensity(Y);
% Plot the estimated PDF
semilogx(x_valuesB, (pdf_valuesB)*10^8/4,'r--', 'LineWidth', 2);
legend({'Anomalous';'Normal'})
xlabel('Data values');
ylabel('Probability Density');
[h,p,ksstat] = kstest2(X,Y)
title('Probability Density Function (PDF)');

ksstat = ksstat*sqrt(max(size(X))*max(size(Y))/(max(size(X))+max(size(Y))))



load(ModelF8Slow)
dataA = [];
dataB = [];
for i = 1:size(XiTest,2)
    if(anomalyAnom2(i) == 1)
        
        dataA = [dataA XiTest{i}];
    else

        dataB = [dataB XiTest{i}];
    end

end
subplot(1,4,2)
X = reshape(dataA(:,:),[],1);
Y = reshape(dataB(:,:),[],1); 

[G,H] = find(abs(X) < 10^(-4)*max(X));
X(H) = [];
[G,H] = find(abs(Y) < 10^(-4)*max(Y));
Y(H) = [];

[pdf_valuesA, x_valuesA] = ksdensity(X);
% Plot the estimated PDF
%figure;

semilogx(x_valuesA, pdf_valuesA, 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
hold on
[pdf_valuesB, x_valuesB] = ksdensity(Y);
% Plot the estimated PDF
semilogx(x_valuesB, pdf_valuesB/200,'r--', 'LineWidth', 2);
legend({'Anomalous';'Normal'})
xlabel('Data values');
ylabel('Probability Density');
[h,p,ksstat] = kstest2(X,Y)
title('Probability Density Function (PDF)');

ksstat = ksstat*sqrt(max(size(X))*max(size(Y))/(max(size(X))+max(size(Y))))

load(UAVSimG)
dataA = [];
dataB = [];
for i = 1:size(XiTest,2)
    if(anomalyAnom2(i) == 1)
        
        dataA = [dataA XiTest{i}];
    else

        dataB = [dataB XiTest{i}];
    end

end

% Plot the estimated PDF
%figure;
subplot(1,4,3)
X = reshape(dataA(:,:),[],1);
Y = reshape(dataB(:,:),[],1); 

[G,H] = find(abs(X) < 10^(-4)*max(X));
X(H) = [];
[G,H] = find(abs(Y) < 10^(-4)*max(Y));
Y(H) = [];

[pdf_valuesA, x_valuesA] = ksdensity(X);
% Plot the estimated PDF
%figure;

semilogx(x_valuesA, pdf_valuesA, 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
hold on
[pdf_valuesB, x_valuesB] = ksdensity(Y);
% Plot the estimated PDF
semilogx(x_valuesB, pdf_valuesB/75,'r--', 'LineWidth', 2);
legend({'Anomalous';'Normal'})
xlabel('Data values');
ylabel('Probability Density');
[h,p,ksstat] = kstest2(X,Y)
title('Probability Density Function (PDF)');

ksstat = ksstat*sqrt(max(size(X))*max(size(Y))/(max(size(X))+max(size(Y))))


load(UAVEMA)
dataA = [];
dataB = [];
for i = 1:size(XiTest,2)
    if(anomalyAnom2(i) == 1)
        
        dataA = [dataA XiTest{i}];
    else

        dataB = [dataB XiTest{i}];
    end

end

% Plot the estimated PDF
%figure;
subplot(1,4,4)
X = reshape(dataA(:,:),[],1);
Y = reshape(dataB(:,:),[],1); 

[G,H] = find(abs(X) < 10^(-4)*max(X));
X(H) = [];
[G,H] = find(abs(Y) < 10^(-4)*max(Y));
Y(H) = [];

[pdf_valuesA, x_valuesA] = ksdensity(X);
% Plot the estimated PDF
%figure;

semilogx(x_valuesA, pdf_valuesA, 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
hold on
[pdf_valuesB, x_valuesB] = ksdensity(Y);
% Plot the estimated PDF
semilogx(x_valuesB, pdf_valuesB/50,'r--', 'LineWidth', 2);
legend({'Anomalous';'Normal'})
xlabel('Data values');
ylabel('Probability Density');
[h,p,ksstat] = kstest2(X,Y)
title('Probability Density Function (PDF)');

ksstat = ksstat*sqrt(max(size(X))*max(size(Y))/(max(size(X))+max(size(Y))))


