local function isDmrReady(object)
	if object == nil then
		return false
	end

	local success, result = pcall(function()
		return object.CaptureType
	end)
	if not success or result ~= Enum.CaptureType.Video then
		return false
	end
	local success2, result2 = pcall(function()
		return object:GetDmrInfo()
	end)
	return success2 and typeof(result2) == "table" and result2.Status == "Ready"
end

return isDmrReady