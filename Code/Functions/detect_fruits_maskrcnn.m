function [count, result_img] = detect_fruits_maskrcnn(in_img, detector_path)
    % Detect fruits using pre-trained Mask R-CNN model
    % in_img: Input RGB image
    % detector_path: Path to .mat file containing 'detector' object
    
    % If detector not found, use fallback (Color-based) and warn user
    if nargin < 2 || ~isfile(detector_path)
        warning('Deep learning model not found at %s. Switching to Color-based detection.', detector_path);
        [count, result_img] = detect_fruits(in_img); % Fallback to existing function
        
        % Add text indicating fallback
        result_img = insertText(result_img, [10, 10], 'Fallback: Color Detection', ...
            'FontSize', 18, 'BoxColor', 'red', 'TextColor', 'white');
        return;
    end
    
    % Load detector
    loaded = load(detector_path);
    if ~isfield(loaded, 'detector')
        error('Invalid model file. Must contain "detector" variable.');
    end
    detector = loaded.detector;
    
    % Inference
    % [bboxes, scores, labels, masks] = detect(detector, in_img);
    % Note: older versions might not return masks or have different signature.
    try
        [masks, labels, scores, bboxes] = detect(detector, in_img, 'Threshold', 0.5);
    catch
        % Fallback for R-CNN variants that might not be Mask R-CNN or different version
        [bboxes, scores, labels] = detect(detector, in_img, 'Threshold', 0.5);
        masks = [];
    end
    
    count = length(scores);
    result_img = in_img;
    
    % Visualize
    if ~isempty(masks)
        % Overlay masks
        result_img = insertObjectMask(result_img, masks, 'Opacity', 0.5, 'Color', 'yellow');
    end
    
    % Overlay bounding boxes and scores
    if ~isempty(bboxes)
        annotations = string(labels) + ": " + string(scores);
        result_img = insertObjectAnnotation(result_img, 'rectangle', bboxes, annotations, ...
            'LineWidth', 2, 'Color', 'yellow', 'TextColor', 'black');
    end
    
    % Add count text
    result_img = insertText(result_img, [10, 10], sprintf('DL Count: %d', count), ...
            'FontSize', 18, 'BoxColor', 'blue', 'TextColor', 'white');

end
