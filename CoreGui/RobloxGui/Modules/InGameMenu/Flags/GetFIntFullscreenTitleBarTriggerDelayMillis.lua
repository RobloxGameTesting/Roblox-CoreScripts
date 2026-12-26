game:DefineFastInt("FullscreenTitleBarTriggerDelayMillis", 0)

return function()
	local fullscreenTitleBarTriggerDelayMillis = game:GetFastInt("FullscreenTitleBarTriggerDelayMillis")
	if fullscreenTitleBarTriggerDelayMillis < 0 then
		fullscreenTitleBarTriggerDelayMillis = 0
	end
	return fullscreenTitleBarTriggerDelayMillis
end