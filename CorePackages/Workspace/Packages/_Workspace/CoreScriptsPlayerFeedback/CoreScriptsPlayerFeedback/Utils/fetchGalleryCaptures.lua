local function fetchGalleryCaptures(p, p2)
	local v = p2 or { Enum.CaptureType.Screenshot }

	local v2 = if p ~= nil then p else game:GetService("CaptureService")

	local success, result = pcall(function()
		local capturesFromGalleryAsync, v3 = v2:ReadCapturesFromGalleryAsync(v, false)
		if capturesFromGalleryAsync == Enum.ReadCapturesFromGalleryResult.Success then
			return v3
		end
		return nil
	end)
	if not success or result == nil then
		return nil
	end

	return result
end

return fetchGalleryCaptures