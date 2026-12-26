local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Analytics = require(Package.Services.Analytics)
local SetTryingOnInfo = require(Package.Actions.SetTryingOnInfo)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = { Analytics }

local function TryOnItem(p, p2, p3, flag, p4)
	return Thunk.new(script.Name, list, function(object, analytics)
		local analytics2 = analytics[Analytics]
		local text, v

		if flag then
			text = "Bundle"
			v = p4
		else
			text = "Asset"
			v = p2
		end

		analytics2.reportTryOnButtonClicked(text, v)
		object:dispatch(SetTryingOnInfo(p, p2, p3))
		object:dispatch(SendCounter(Constants.Counters.TryOnButtonClicked))
	end)
end

return TryOnItem