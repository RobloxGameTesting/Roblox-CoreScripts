local MemStorageService = game:GetService("MemStorageService")

local InExperienceCloudPlay = script:FindFirstAncestor("InExperienceCloudPlay")
local CloudPlayTelemetry = require(InExperienceCloudPlay.CloudPlayTelemetry)

local function markUnsuccessfulJoin(value: string?)
	MemStorageService:SetItem("CloudPlayUnsuccessfulJoin", value or "true")
end

local function consumeUnsuccessfulJoin(): (boolean, string?)
	local cloudPlayUnsuccessfulJoin = MemStorageService:GetItem("CloudPlayUnsuccessfulJoin")
	if cloudPlayUnsuccessfulJoin == "" then
		return false, nil
	end
	MemStorageService:RemoveItem("CloudPlayUnsuccessfulJoin")
	local text = cloudPlayUnsuccessfulJoin == "cloud" and "cloud"
		or cloudPlayUnsuccessfulJoin == "restyle" and "restyle"
		or nil
	return true, text
end

return {
	markUnsuccessfulJoin = markUnsuccessfulJoin,
	consumeUnsuccessfulJoin = consumeUnsuccessfulJoin,
}