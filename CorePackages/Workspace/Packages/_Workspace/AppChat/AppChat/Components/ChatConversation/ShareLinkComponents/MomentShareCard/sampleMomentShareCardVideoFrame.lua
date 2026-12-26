local VideoService = game:GetService("VideoService")

local Full = Enum.VideoSampleSize.Full

local function sampleMomentShareCardVideoFrame(p, p2)
	local v = p2 or VideoService
	local videoSamplerAsync
	local success, result = pcall(function()
		videoSamplerAsync = v:CreateVideoSamplerAsync(p, { Size = Full })
		return videoSamplerAsync:GetSamplesAtTimesAsync({ 0 })
	end)
	if videoSamplerAsync ~= nil then
		pcall(function()
			videoSamplerAsync:Destroy()
		end)
	end

	if not success then
		return nil
	end
	local guiObject = result[1]
	return if guiObject ~= nil then guiObject.Image else nil
end

return sampleMomentShareCardVideoFrame