local CoreGui = game:GetService("CoreGui")
local Actions = CoreGui.RobloxGui.Modules.Shell.Actions

local InsertScreen = require(Actions.InsertScreen)
local RemoveScreen = require(Actions.RemoveScreen)

local CorePackages = game:GetService("CorePackages")
local Immutable = require(CorePackages.Workspace.Packages.AppCommonLib).Immutable

return function(options, p)
	options = options or {}
	assert(options, "")

	if p.type == InsertScreen.name then
		local list = Immutable.Append(options, p.item)

		table.sort(list, function(a, b): boolean
			if a.priority == b.priority then
				return a.createdAt > b.createdAt
			end

			return a.priority > b.priority
		end)

		return list
	elseif p.type == RemoveScreen.name then
		return Immutable.RemoveValueFromList(options, p.item)
	end

	return options
end