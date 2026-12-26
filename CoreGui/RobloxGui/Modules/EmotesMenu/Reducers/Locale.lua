local CorePackages = game:GetService("CorePackages")

local Rodux = require(CorePackages.Packages.Rodux)

local parent = script.Parent
local parent2 = parent.Parent

local actions = parent2.Actions

local SetLocale = require(actions.SetLocale)
local Constants = require(parent2.Constants)

return Rodux.createReducer(Constants.FallbackLocale, {
	[SetLocale.name] = function(_, p)
		return p.locale
	end,
})