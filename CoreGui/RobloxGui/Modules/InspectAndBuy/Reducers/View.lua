local CorePackages = game:GetService("CorePackages")
local Rodux = require(CorePackages.Packages.Rodux)
local Package = script.Parent.Parent
local SetView = require(Package.Actions.SetView)
local Constants = require(Package.Constants)

return Rodux.createReducer(Constants.View.Wide, {
	[SetView.name] = function(_, p)
		return p.view
	end,
})