local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local userCtaAction = require(parent.UserCtaCommon).Enums.UserCtaAction

local FFlagCoplayHistoryGameJoinCard = require(parent.SharedFlags).FFlagCoplayHistoryGameJoinCard

local Types = require(script.Parent.Types)

local function buildJoinCardActionsComponent(items, data, callback, callback2, flag: boolean?)
	local result = {}
	local v
	if FFlagCoplayHistoryGameJoinCard and flag then
		v = { title = data.recentCoplay }
	end

	for k, item in items do
		if v == nil then
			if item.id == userCtaAction.JoinExperience then
				v = { title = data.playTogether }
			elseif item.id == userCtaAction.PlayExperience then
				v = {
					title = data.playTogetherSoon,
					subtitle = data.differentServer,
				}
			end
		end

		local v2 = item
		if not item.keepOpenOnActivate then
			v2 = table.clone(item)
			function v2.onActivated(...)
				item.onActivated(...)
				callback()
			end
		end

		result[`Action_{k}`] = if v2.render ~= nil then v2.render(v2, k) else callback2(v2, k)
	end

	return result, v
end

return buildJoinCardActionsComponent