local BuildExperience = script:FindFirstAncestor("BuildExperience")

local chatTypes = require(BuildExperience.Chat.chatTypes)
local sendBuildExperienceEvent = require(script.Parent.sendBuildExperienceEvent)
local startPickedImageUpload = require(BuildExperience.FilePicker.startPickedImageUpload)

local function setMilliseconds(dict, key: string, seconds: number?) -- 3 equivalent calls inferred from this helper
	if seconds ~= nil then
		dict[key] = tostring(math.round(seconds * 1000))
	end
end

local function reportPickedImageUploadFinished(p, outcome, data)
	local v = { outcome = outcome }
	setMilliseconds(v, "loadMs", data.loadSeconds) -- inferred equivalent call
	setMilliseconds(v, "uploadMs", data.uploadSeconds) -- inferred equivalent call
	setMilliseconds(v, "moderationMs", data.moderationSeconds) -- inferred equivalent call
	sendBuildExperienceEvent("CHAT_PHOTO_UPLOAD_FINISHED", p, v)
end

return reportPickedImageUploadFinished