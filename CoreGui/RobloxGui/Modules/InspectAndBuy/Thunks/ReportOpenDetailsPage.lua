local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Analytics = require(Package.Services.Analytics)
local UtilityFunctions = require(Package.UtilityFunctions)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = { Analytics }

local function ReportOpenDetailsPage(p)
	return Thunk.new(script.Name, list, function(object, analytics)
		local analytics2 = analytics[Analytics]
		local text, id

		if p and p.parentBundleId ~= nil then
			text = "Bundle"
			id = UtilityFunctions.getBundleId(p)
		else
			text = "Asset"
			id = p.assetId
		end

		analytics2.reportItemDetailPageOpened(text, id)
		object:dispatch(SendCounter(Constants.Counters.ItemDetailPageOpened))
	end)
end

return ReportOpenDetailsPage