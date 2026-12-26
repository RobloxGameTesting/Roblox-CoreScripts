local CorePackages = game:GetService("CorePackages")

local Rodux = require(CorePackages.Packages.Rodux)
local Cryo = require(CorePackages.Packages.Cryo)

local parent = script.Parent
local parent2 = parent.Parent

local CloseOpenPrompt = require(parent2.Actions.CloseOpenPrompt)
local AddAnalyticsInfo = require(parent2.Actions.AddAnalyticsInfo)

local v = {
	addedAssets = nil,
	removedAssets = nil,
}

local reducer = Rodux.createReducer(v, {
	[AddAnalyticsInfo.name] = function(p, p2)
		return Cryo.Dictionary.join(p, p2.info)
	end,

	[CloseOpenPrompt.name] = function(_, _)
		return {}
	end,
})

return reducer