%% Evaluate Anomaly

function [Accuracy, Precision, Recall, F1, TP, TN, FP, FN] = EvalAcc(anomaly,anomalyFP)
TP = 0;
TN = 0;
FP = 0;
FN = 0;
%for i = 3:size(anomaly,2)
    TP = TP + sum(anomaly);
    FN = FN + size(anomaly,2)-sum(anomaly);
    FP = FP + sum(anomalyFP);
    TN = TN + sum(1-anomalyFP);
%end

Precision = TP/(TP+FP);
Recall = TP/(TP+FN);
F1 = 2/(1/Precision + 1/Recall);
Accuracy = (TP+TN)/(TP+TN+FP+FN);

if(isnan(Precision))
    Precision = 0;
end

if(isnan(Recall))
    Recall = 0;
end

if(isnan(F1))
    F1  = 0;
end



