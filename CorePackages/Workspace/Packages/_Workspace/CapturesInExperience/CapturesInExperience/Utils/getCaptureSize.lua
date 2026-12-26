local CaptureService = game:GetService("CaptureService")

local function getCaptureSize(p)
	local success, result = pcall(function()
		return CaptureService:GetCaptureSizeAsync(p)
	end)

	if not success or result == Vector2.new(0, 0) then
		return nil
	end

	return result
end

return getCaptureSize