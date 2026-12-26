local Impressions = script:FindFirstAncestor("Impressions")
local parent = Impressions.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local useRouteName = require(parent.Navigation).useRouteName
local ImpressionsVisualizer = require(script.Parent.ImpressionsVisualizer)

local ImpressionsTrackerWithoutNavigation = require(script.Parent.ImpressionsTrackerWithoutNavigation)

local function ImpressionsTracker(p)
	local routeName = useRouteName()
	local joined = Cryo.Dictionary.join(p, { routeName = routeName })
	return React.createElement(ImpressionsTrackerWithoutNavigation, joined)
end

return ImpressionsTracker