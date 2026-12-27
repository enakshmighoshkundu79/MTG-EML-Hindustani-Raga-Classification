function features = ExtractMusicTheoryFeaturesV2(...
    cleanPitch,...
    tonicHz,...
    swaraSequence)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% ExtractMusicTheoryFeaturesV2
%
% MTG-EML Music Theory Feature Extractor
%
% Adds:
% - Swara distribution
% - Entropy
% - Melodic movement
% - Transition features
% - Stability features
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%% Remove invalid values

swaraSequence = string(swaraSequence);

valid = swaraSequence ~= "" & ...
        ~ismissing(swaraSequence);


swaraSequence = swaraSequence(valid);



%% ==========================================================
% BASIC PITCH FEATURES
% ===========================================================


features.TonicHz = tonicHz;


features.MeanPitch = mean(cleanPitch,'omitnan');


features.PitchStd = std(cleanPitch,'omitnan');


features.PitchRange = range(cleanPitch);


features.PitchMedian = median(cleanPitch,'omitnan');



relativePitch = cleanPitch./tonicHz;


features.MeanRelativePitch = ...
    mean(relativePitch,'omitnan');



%% ==========================================================
% SWARA DISTRIBUTION
% ===========================================================


swaraNames = ["Sa","Re","Ga","Ma","Pa","Dha","Ni"];


for i=1:length(swaraNames)

    count = sum(swaraSequence==swaraNames(i));

    features.(swaraNames(i)) = ...
        count/length(swaraSequence);

end



%% ==========================================================
% SWARA ENTROPY
% ===========================================================


prob = zeros(1,7);


for i=1:7

    prob(i)=features.(swaraNames(i));

end


prob(prob==0)=eps;


features.SwaraEntropy = ...
    -sum(prob.*log2(prob));



%% ==========================================================
% NUMERIC SWARA CONVERSION
% ===========================================================


numericSwara=zeros(length(swaraSequence),1);


for i=1:length(swaraSequence)

    switch swaraSequence(i)

        case "Sa"
            numericSwara(i)=1;

        case "Re"
            numericSwara(i)=2;

        case "Ga"
            numericSwara(i)=3;

        case "Ma"
            numericSwara(i)=4;

        case "Pa"
            numericSwara(i)=5;

        case "Dha"
            numericSwara(i)=6;

        case "Ni"
            numericSwara(i)=7;

    end

end



%% ==========================================================
% MELODIC MOVEMENT FEATURES
% ===========================================================


movement = diff(numericSwara);


movement = movement(movement~=0);



if isempty(movement)

    movement = 0;

end



features.AscendingRatio = ...
    sum(movement>0)/length(movement);



features.DescendingRatio = ...
    sum(movement<0)/length(movement);



features.MeanInterval = ...
    mean(abs(movement));


features.MaxInterval = ...
    max(abs(movement));


features.IntervalStd = ...
    std(movement);



%% ==========================================================
% SWARA TRANSITIONS
% ===========================================================


transitionNames = [...
    "Sa_Re",...
    "Re_Ga",...
    "Ga_Ma",...
    "Ma_Pa",...
    "Pa_Dha",...
    "Dha_Ni",...
    "Ni_Sa"];



for i=1:length(transitionNames)

    features.(transitionNames(i))=0;

end



for i=1:length(swaraSequence)-1


    transition = swaraSequence(i)+"_"+swaraSequence(i+1);


    if isfield(features,transition)

        features.(transition)= ...
            features.(transition)+1;

    end


end



% Normalize transitions

for i=1:length(transitionNames)

    features.(transitionNames(i)) = ...
        features.(transitionNames(i))/...
        max(length(swaraSequence)-1,1);

end



%% ==========================================================
% SWARA STABILITY
% ===========================================================


for i=1:length(swaraNames)

    duration = sum(swaraSequence==swaraNames(i));

    features.(swaraNames(i)+"_Stability") = ...
        duration/length(swaraSequence);

end



end