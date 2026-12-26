local CorePackages = game:GetService("CorePackages")
local Rodux = require(CorePackages.Packages.Rodux)
local parent = script.Parent.Parent
local SetDetailsInformation = require(parent.Actions.SetDetailsInformation)

local v = {
	viewingDetails = false,
	assetId = nil,
}

return Rodux.createReducer(v, {
	[SetDetailsInformation.name] = function(_, p)
		return {
			viewingDetails = p.viewingDetails,
			assetId = p.assetId,
		}
	end,
})