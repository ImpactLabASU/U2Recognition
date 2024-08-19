%% Probability distribution evaluation
clc
clear all
close all
SMD = 'SMDV2.mat';
SMAP = 'SMAPV2.mat';
MSL = 'MSLV2.mat';
UAVSimG = 'UAVSimGV2.mat';
UAVEMA = 'UAVEMAV2.mat';
F8SlowTest = 'testDataF8V4.mat';
F8SlowLabel = 'testLabelsF8V4.mat';
F8StuckTest = 'testDataF8.mat';
F8StuckLabel = 'testLabelsF8.mat';


load(SMD)
subplot(1,3,1)
[pdf_valuesA, x_valuesA] = ksdensity(reshape(dataA(:,1),[],1));
% Plot the estimated PDF
%figure;
plot(x_valuesA, pdf_valuesA, 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
hold on
[pdf_valuesB, x_valuesB] = ksdensity(reshape(dataB(:,1),[],1));
% Plot the estimated PDF
plot(x_valuesB, pdf_valuesB,'r--', 'LineWidth', 2);
legend({'Anomalous';'Normal'})

xlabel('Data values');
ylabel('Probability Density');
[h,p,ksstat] = kstest2(reshape(dataA(:,1),[],1),reshape(dataB(:,1),[],1))
title('Probability Density Function (PDF)');
X = reshape(dataA(:,:),[],1);
Y = reshape(dataB(:,:),[],1);
ksstat = ksstat*sqrt(max(size(X))*max(size(Y))/(max(size(X))+max(size(Y))))

load(SMAP)
subplot(1,3,2)
[pdf_valuesA, x_valuesA] = ksdensity(reshape(dataA(:,1),[],1));
% Plot the estimated PDF
%figure;
plot(x_valuesA, pdf_valuesA, 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
hold on
[pdf_valuesB, x_valuesB] = ksdensity(reshape(dataB(:,1),[],1));
% Plot the estimated PDF
plot(x_valuesB, pdf_valuesB,'r--', 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
[h,p,ksstat] = kstest2(reshape(dataA(:,1),[],1),reshape(dataB(:,1),[],1))
X = reshape(dataA(:,:),[],1);
Y = reshape(dataB(:,:),[],1);
ksstat = ksstat*sqrt(max(size(X))*max(size(Y))/(max(size(X))+max(size(Y))))
legend({'Anomalous';'Normal'})

load(MSL)
subplot(1,3,3)
%%
[pdf_valuesA, x_valuesA] = ksdensity(reshape(dataA(:,[1 12:55]),[],1));
% Plot the estimated PDF
%figure;
plot(x_valuesA, pdf_valuesA, 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
hold on
[pdf_valuesB, x_valuesB] = ksdensity(reshape(dataB(:,[1 12:55]),[],1));
% Plot the estimated PDF
plot(x_valuesB, pdf_valuesB,'r--', 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
[h,p,ksstat] = kstest2(reshape(dataA(:,[1 12:55]),[],1),reshape(dataB(:,[1 12:55]),[],1))
X = reshape(dataA(:,:),[],1);
Y = reshape(dataB(:,:),[],1);
ksstat = ksstat*sqrt(max(size(X))*max(size(Y))/(max(size(X))+max(size(Y))))
legend({'Anomalous';'Normal'})

figure
load(UAVSimG)
subplot(1,4,1)
%%
[pdf_valuesA, x_valuesA] = ksdensity(reshape(dataA(:,:),[],1));
% Plot the estimated PDF
%figure;
plot(x_valuesA, pdf_valuesA, 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
hold on
[pdf_valuesB, x_valuesB] = ksdensity(reshape(dataB(:,:),[],1));
% Plot the estimated PDF
plot(x_valuesB, pdf_valuesB,'r--', 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
[h,p,ksstat] = kstest2(reshape(dataA(:,:),[],1),reshape(dataB(:,:),[],1))
X = reshape(dataA(:,:),[],1);
Y = reshape(dataB(:,:),[],1);
ksstat = ksstat*sqrt(max(size(X))*max(size(Y))/(max(size(X))+max(size(Y))))
legend({'Anomalous';'Normal'})


load(UAVEMA)
subplot(1,4,2)
%%
[pdf_valuesA, x_valuesA] = ksdensity(reshape(dataA(:,:),[],1));
% Plot the estimated PDF
%figure;
plot(x_valuesA, pdf_valuesA, 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
hold on
[pdf_valuesB, x_valuesB] = ksdensity(reshape(dataB(:,:),[],1));
% Plot the estimated PDF
plot(x_valuesB, pdf_valuesB,'r--', 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
[h,p,ksstat] = kstest2(reshape(dataA(:,:),[],1),reshape(dataB(:,:),[],1))
X = reshape(dataA(:,:),[],1);
Y = reshape(dataB(:,:),[],1);
ksstat = ksstat*sqrt(max(size(X))*max(size(Y))/(max(size(X))+max(size(Y))))
legend({'Anomalous';'Normal'})



load(F8StuckTest)
load(F8StuckLabel)
subplot(1,4,3)
[GA,HA] = find(testLabels == 1);
[GB,HB] = find(testLabels == 0);
dataA = testData(GA,:);
dataB = testData(GB,:);
[pdf_valuesA, x_valuesA] = ksdensity(reshape(dataA(:,end),[],1));
% Plot the estimated PDF
%figure;
plot(x_valuesA, pdf_valuesA, 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
hold on
[pdf_valuesB, x_valuesB] = ksdensity(reshape(dataB(:,end),[],1));
% Plot the estimated PDF
plot(x_valuesB, pdf_valuesB,'r--', 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
[h,p,ksstat] = kstest2(reshape(dataA(:,end),[],1),reshape(dataB(:,end),[],1))
X = reshape(dataA(:,end),[],1);
Y = reshape(dataB(:,end),[],1);
ksstat = ksstat*sqrt(max(size(X))*max(size(Y))/(max(size(X))+max(size(Y))))
legend({'Anomalous';'Normal'})


load(F8SlowTest)
load(F8SlowLabel)
subplot(1,4,4)
[GA,HA] = find(testLabels == 1);
[GB,HB] = find(testLabels == 0);
dataA = testData(GA,:);
dataB = testData(GB,:);
[pdf_valuesA, x_valuesA] = ksdensity(reshape(dataA(:,end),[],1));
% Plot the estimated PDF
%figure;
plot(x_valuesA, pdf_valuesA, 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
hold on
[pdf_valuesB, x_valuesB] = ksdensity(reshape(dataB(:,end),[],1));
% Plot the estimated PDF
plot(x_valuesB, pdf_valuesB,'r--', 'LineWidth', 2);
title('Probability Density Function (PDF)');
xlabel('Data values');
ylabel('Probability Density');
[h,p,ksstat] = kstest2(reshape(dataA(:,end),[],1),reshape(dataB(:,end),[],1))
X = reshape(dataA(:,end),[],1);
Y = reshape(dataB(:,end),[],1);
ksstat = ksstat*sqrt(max(size(X))*max(size(Y))/(max(size(X))+max(size(Y))))
legend({'Anomalous';'Normal'})

