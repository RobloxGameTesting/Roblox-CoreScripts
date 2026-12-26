local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)

local VideoService = game:GetService("VideoService")

local Full = Enum.VideoSampleSize.Full

local function useVideoPosterFrame(p)
	local state, setState = React.useState(nil)

	React.useEffect(function()
		setState(nil)
		if p == nil then
			return
		end

		local flag = false
		task.spawn(function()
			local videoSamplerAsync
			local success, result = pcall(function()
				videoSamplerAsync = VideoService:CreateVideoSamplerAsync(p, { Size = Full })
				return videoSamplerAsync:GetSamplesAtTimesAsync({ 0 })
			end)
			if videoSamplerAsync ~= nil then
				pcall(function()
					videoSamplerAsync:Destroy()
				end)
			end
			if flag then
				return
			end
			local guiObject = if success then result[1] else nil
			if guiObject ~= nil and guiObject.Image ~= nil then
				setState(guiObject.Image)
			end
		end)

		return function()
			flag = true
		end
	end, { p })

	return state
end

return useVideoPosterFrame