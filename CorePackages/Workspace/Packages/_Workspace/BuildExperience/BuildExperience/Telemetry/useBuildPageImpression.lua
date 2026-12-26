local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local function useBuildPageImpression(page: string, data, flag: boolean?, items)
	local universeId = if data ~= nil then data.universeId else nil
	local placeId = if data ~= nil then data.placeId else nil
	local sessionId = if data ~= nil then data.sessionId else nil
	local flag2 = flag ~= false

	React.useEffect(function()
		if not flag2 then
			return
		end
		local dict = {
			page = page,
			isInExperience = game.GameId == 0 and "false" or "true",
		}
		if items ~= nil then
			for k, item in items do
				dict[k] = item
			end
		end
		sendBuildExperienceEvent("PAGE_IMPRESSION", {
			universeId = universeId,
			placeId = placeId,
			conversationId = sessionId,
		}, dict)
	end, { page, universeId, flag2 })
end

return useBuildPageImpression