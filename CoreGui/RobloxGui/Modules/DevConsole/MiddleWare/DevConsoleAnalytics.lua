local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CorePackages = game:GetService("CorePackages")

local Dash = require(CorePackages.Packages.Dash)

local SetActiveTab = require(script.Parent.Parent.Actions.SetActiveTab)
local SetDevConsoleVisibility = require(script.Parent.Parent.Actions.SetDevConsoleVisibility)
local SetDevConsoleMinimized = require(script.Parent.Parent.Actions.SetDevConsoleMinimized)

local defineFastInt = game:DefineFastInt("ReportDevConsoleTabEventsThrottleHundredthsPercent", 0)

function ReportDevConsoleOpenClose(object, data)
	if data.type == SetDevConsoleVisibility.name then
		local isVisible = object:getState().DisplayOptions.isVisible
		local visibleStartTime = object:getState().DisplayOptions.visibleStartTime

		if data.isVisible ~= isVisible then
			if data.isVisible then
				RbxAnalyticsService:ReportCounter("DevConsoleStartVisible", 1)
			else
				local elapsed = tick() - visibleStartTime
				RbxAnalyticsService:ReportStats("DevConsoleSessionTime", elapsed)
			end
		end
	end
end

function getTabAnalyticsKeyName(tabIndex, isClientView): string
	if isClientView ~= nil then
		return string.format("%s_%s", tabIndex, isClientView and "Client" or "Server")
	end
	return string.format("%s", tabIndex)
end

function dispatchTabAnalytics(p)
	local joined = Dash.join({
		placeId = game.PlaceId,
		calledFrom = "devConsoleTabChange",
	}, p)
	RbxAnalyticsService:ReportInfluxSeries(
		"devConsoleMetric",
		joined,
		defineFastInt
	)
end

function ReportTabChange(object, data)
	if data.type == SetActiveTab.name then
		local mainView = object:getState().MainView

		local newTabIndex = data.newTabIndex
		local isClientView = data.isClientView

		if newTabIndex ~= mainView.currTabIndex or isClientView ~= nil and isClientView ~= mainView.isClientView then
			local tabAnalyticsKeyNames = {
				initTab = getTabAnalyticsKeyName(mainView.currTabIndex, mainView.isClientView),
				endTab = getTabAnalyticsKeyName(newTabIndex, isClientView),
			}

			dispatchTabAnalytics(tabAnalyticsKeyNames)
		end
	elseif data.type == SetDevConsoleVisibility.name then
		local mainView = object:getState().MainView
		local displayOptions = object:getState().DisplayOptions

		local v
		if data.isVisible then
			v = {
				initTab = "StartVisible",
				endTab = getTabAnalyticsKeyName(mainView.currTabIndex, mainView.isClientView),
			}
		elseif displayOptions.isMinimized then
			v = { initTab = "Minimized", endTab = "EndVisible" }
		else
			v = {
				initTab = getTabAnalyticsKeyName(mainView.currTabIndex, mainView.isClientView),
				endTab = "EndVisible",
			}
		end

		dispatchTabAnalytics(v)
	elseif data.type == SetDevConsoleMinimized.name then
		local mainView = object:getState().MainView

		local v
		if data.isMinimized then
			v = {
				initTab = getTabAnalyticsKeyName(mainView.currTabIndex, mainView.isClientView),
				endTab = "Minimized",
			}
		else
			v = {
				initTab = "Minimized",
				endTab = getTabAnalyticsKeyName(mainView.currTabIndex, mainView.isClientView),
			}
		end

		dispatchTabAnalytics(v)
	end
end

local function DevConsoleAnalytics(callback, object)
	return function(data)
		ReportTabChange(object, data)
		ReportDevConsoleOpenClose(object, data)
		callback(data)
	end
end

return DevConsoleAnalytics