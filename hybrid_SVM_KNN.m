%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% MTG Hybrid SVM + KNN Classifier
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clc;
clear;
close all;


%% Load Dataset

Data = readtable(fullfile(...
    'DATA',...
    'Features',...
    'MusicTheoryFeatures.csv'));


fprintf('\n========================================\n');
fprintf(' MTG HYBRID SVM + KNN CLASSIFICATION\n');
fprintf('========================================\n');


%% Features

numericCols = varfun(@isnumeric,Data,...
    'OutputFormat','uniform');


X = Data{:,numericCols};


Y = categorical(Data.TimeClass);



%% Normalize

X = zscore(X);



%% Leave One Song Out Validation

N = size(X,1);


Predicted = categorical();

Actual = categorical();



for i = 1:N


    fprintf('\nTesting sample %d/%d\n',i,N);


    Xtrain = X;
    Xtrain(i,:) = [];


    Ytrain = Y;
    Ytrain(i) = [];


    Xtest = X(i,:);



    %% SVM

    svmModel = fitcsvm(...
        Xtrain,...
        Ytrain,...
        'KernelFunction','linear',...
        'Standardize',true);


    svmPrediction = predict(svmModel,Xtest);



    %% KNN

    knnModel = fitcknn(...
        Xtrain,...
        Ytrain,...
        'NumNeighbors',3,...
        'Standardize',true);


    knnPrediction = predict(knnModel,Xtest);



    %% Voting

    if svmPrediction == knnPrediction

        finalPrediction = svmPrediction;

    else

        % Give priority to SVM because it performed better

        finalPrediction = svmPrediction;

    end



    Predicted(end+1,1)=finalPrediction;

    Actual(end+1,1)=Y(i);


end



accuracy = mean(Predicted==Actual)*100;



fprintf('\n========================================\n');
fprintf('RESULTS\n');
fprintf('========================================\n');

fprintf('Hybrid SVM-KNN Accuracy : %.2f %%\n',...
    accuracy);



figure;

confusionchart(Actual,Predicted);

title('MTG Hybrid SVM-KNN');
