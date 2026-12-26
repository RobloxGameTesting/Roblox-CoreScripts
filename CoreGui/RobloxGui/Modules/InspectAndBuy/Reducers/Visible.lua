local CorePackages = game:GetService("CorePackages")
local Rodux = require(CorePackages.Packages.Rodux)
local Package = script.Parent.Parent
local ShowMenu = require(Package.Actions.ShowMenu)
local HideMenu = require(Package.Actions.HideMenu)

return Rodux.createReducer(true, {
	[ShowMenu.name] = function(_, _): boolean
		return true
	end,
	[HideMenu.name] = function(_, _): boolean
		return false
	end,
})