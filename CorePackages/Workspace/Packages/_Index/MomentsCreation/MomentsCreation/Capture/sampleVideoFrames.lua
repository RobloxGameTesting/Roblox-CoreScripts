local MomentsCreation = script:FindFirstAncestor("MomentsCreation")

local GetFFlagMomentsTTSAudioOverlay = require(MomentsCreation.Flags.GetFFlagMomentsTTSAudioOverlay)

local function sampleVideoFrames(count, p: number, callback, value: number?, p2)
	task.spawn(function()
		local success, result = pcall(function()
			local videoSamplerAsync = (p2 or game:GetService("VideoService")):CreateVideoSamplerAsync(count)
			local v = value or 0
			local list = {}

			local v2
			if GetFFlagMomentsTTSAudioOverlay then
				v2 = math.max(1, math.floor(p))
			else
				v2 = math.floor(p)
			end
			for i = 0, v2 - 1 do
				table.insert(list, v + i)
			end
			return videoSamplerAsync:GetSamplesAtTimesAsync(list)
		end)
		if success then
			callback(result)
		else
			callback({})
		end
	end)
end

return sampleVideoFrames