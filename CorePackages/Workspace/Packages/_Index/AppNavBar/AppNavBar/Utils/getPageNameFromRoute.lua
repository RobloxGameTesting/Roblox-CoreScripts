local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Navigation = require(parent3.Navigation)
local NavigationRodux = require(parent3.NavigationRodux)

local SharedFlags = require(parent3.SharedFlags)
local FFlagAppIaHomeSubTab = SharedFlags.FFlagAppIaHomeSubTab

local homeContainerNameSet = { [NavigationRodux.Constants.TempRnSwitchNavigatorName] = true }
if FFlagAppIaHomeSubTab then
	homeContainerNameSet[NavigationRodux.Constants.HomeContainerName] = true
end

return function(p)
	if not p then
		return nil
	end

	local v = p
	while homeContainerNameSet[v.routeName] and v.routes and v.index do
		v = v.routes[v.index]
	end

	return v.routeName
end