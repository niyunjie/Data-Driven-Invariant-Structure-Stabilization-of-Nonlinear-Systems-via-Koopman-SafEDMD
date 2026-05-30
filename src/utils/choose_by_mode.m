function value = choose_by_mode(cfg, quickValue, completeValue)
%CHOOSE_BY_MODE Pick compact values for quick/rich and larger values for complete.

if strcmpi(cfg.mode, "complete")
    value = completeValue;
else
    value = quickValue;
end
end
