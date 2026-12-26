local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local Foundation = require(parent.Foundation)
local DataHydration = require(parent.DataHydration)
local ButtonVariant = Foundation.Enums.ButtonVariant

local Types = require(script.Parent.Types)
local actionFactories = require(script.Parent.actionFactories)

local function resolveJoinCardActions(p, p2)
	local joinCardActions = {}
	if p == nil or p.actions == nil then
		return joinCardActions
	end

	local flag = false
	for _, action in p.actions do
		local actionFactory = actionFactories[action.type]
		if actionFactory ~= nil then
			local joinCardAction = actionFactory(p2)
			if joinCardAction ~= nil then
				if joinCardAction.render == nil then
					if not flag then
						joinCardAction.variant = joinCardAction.variant or ButtonVariant.Emphasis
					elseif joinCardAction.variant ~= ButtonVariant.Utility then
						joinCardAction.variant = ButtonVariant.Standard
					end
					flag = true
				end
				table.insert(joinCardActions, joinCardAction)
			end
		end
	end

	return joinCardActions
end

return resolveJoinCardActions