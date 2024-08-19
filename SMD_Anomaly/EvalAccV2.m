%% Evaluate Anomaly

function [Accuracy, Precision, Recall, F1] = EvalAccV2(anomaly,anomalyFP)
TP = 0;
TN = 0;
FP = 0;
FN = 0;

for i = 1:size(anomaly,2)
    if(anomalyFP(i) == anomaly(i) && anomaly(i) == 1)
        TP = TP + 1;
    elseif(anomalyFP(i) == anomaly(i) && anomaly(i) == 0)
        TN = TN + 1;
    elseif(anomalyFP(i) ~= anomaly(i) && anomaly(i) == 1)
        FP = FP + 1;
    else
        FN = FN + 1;
    end

    
end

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



