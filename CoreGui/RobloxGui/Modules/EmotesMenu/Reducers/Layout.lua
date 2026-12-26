local CorePackages = game:GetService("CorePackages")

local Rodux = require(CorePackages.Packages.Rodux)

local parent = script.Parent
local parent2 = parent.Parent

local actions = parent2.Actions

local SetLayout = require(actions.SetLayout)
local Constants = require(parent2.Constants)

return Rodux.createReducer(Constants.Layout.Large, {
	[SetLayout.name] = function(_, p)
		return p.layout
	end,
})