local patterns = { "<system_reminder>.-</system_reminder>" }

local function shouldOptimisticallyDisplay(text: string): boolean
	for _, pattern in patterns do
		if string.find(text, pattern) ~= nil then
			return false
		end
	end
	return true
end

return { shouldOptimisticallyDisplay = shouldOptimisticallyDisplay }