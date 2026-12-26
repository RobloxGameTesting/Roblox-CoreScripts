local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local MetricDetailSheetView = require(script.Parent.MetricDetailSheetView)
local useMetricDetailSheetViewModel = require(script.Parent.useMetricDetailSheetViewModel)

local function MetricDetailSheet(p)
	local metricDetailSheetViewModel = useMetricDetailSheetViewModel(p)
	return React.createElement(MetricDetailSheetView, metricDetailSheetViewModel)
end

return MetricDetailSheet