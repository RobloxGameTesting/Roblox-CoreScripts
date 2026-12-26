local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local parent = script.Parent.Parent
local OpenReportSentDialog = require(parent.Actions.OpenReportSentDialog)

return function(p, p2, userId)
	return function(object)
		if userId ~= nil then
			local player = Players:GetPlayerByUserId(userId)
			if player then
				coroutine.wrap(function()
					Players:ReportAbuse(player, p, p2)
					object:dispatch(OpenReportSentDialog())
				end)()
			end
		else
			local state = object:getState()

			local name = state.gameInfo.name
			local description = state.gameInfo.description

			if name ~= "" then
				local text = string.format(
					"User Report: \n    %s \nPlace Title: \n    %s \nPlaceId: \n    %s \nPlace Description: \n    %s \n",
					p2,
					name,
					tostring(game.PlaceId),
					description
				)
				coroutine.wrap(function()
					if not RunService:IsStudio() then
						Players:ReportAbuse(nil, p, text)
					end
					object:dispatch(OpenReportSentDialog())
				end)()
			end
		end
	end
end