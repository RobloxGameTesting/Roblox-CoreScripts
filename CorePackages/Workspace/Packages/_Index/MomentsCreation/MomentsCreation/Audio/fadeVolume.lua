local TweenService = game:GetService("TweenService")

local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsCommon = require(parent.MomentsCommon)
local audioDuckingFastInts = MomentsCommon.Media.audioDuckingFastInts

local object = setmetatable({}, { __mode = "k" })

local function fadeVolume(instance, volume: number, flag: boolean?)
	local entry = object[instance]
	if entry ~= nil then
		entry:Cancel()
		object[instance] = nil
	end

	local compressorParams = audioDuckingFastInts.getCompressorParams()
	local duration
	if flag then
		duration = 0
	elseif volume < instance.Volume then
		duration = compressorParams.attack
	else
		duration = compressorParams.release
	end
	if duration <= 0 then
		instance.Volume = volume
		return
	end

	local tween = TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Volume = volume })
	object[instance] = tween
	tween:Play()
end

return fadeVolume