local CoreScriptsPlayerFeedback = script:FindFirstAncestor("CoreScriptsPlayerFeedback")
local CaptureTypes = require(CoreScriptsPlayerFeedback.CaptureTypes)

return function(p): string
	if p.CaptureTime ~= nil then
		return `{p.LocalId}_{p.CaptureTime.UnixTimestampMillis}`
	end
	if p.LocalId ~= nil then
		return tostring(p.LocalId)
	end
	return tostring(p)
end