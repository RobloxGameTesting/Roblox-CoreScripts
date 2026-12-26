local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local result = require(ExpChatShared.Logger):new("ExpChat/Command/Team")

local Actions = ExpChatShared.Actions
local ChatInputBarActivatedTeamMode = require(Actions.ChatInputBarActivatedTeamMode)

local types = require(script.Parent.types)

return {
	name = script.Name,
	alias = { "/team", "/t", "%%" },
	clientRun = function(object, _, _)
		local localTeam = object:getState().LocalTeam
		if localTeam then
			object:dispatch(ChatInputBarActivatedTeamMode())

			return {
				key = "",
				metadata = "Roblox.Team.Info.Success",
			}
		end

		result:debug("Could not team chat because not in team")
		return {
			key = "CoreScripts.TextChat.TeamChat.Error.NotOnTeam",
			metadata = "Roblox.Team.Error.CannotTeamChatIfNotInTeam",
		}
	end,
}