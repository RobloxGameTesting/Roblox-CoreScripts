local StarterGui = game:GetService("StarterGui")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CorePackages = game:GetService("CorePackages")

local eventStream = require(CorePackages.Workspace.Packages.Analytics).AnalyticsReporters.EventStream

local CoreGuiFinalStateAnalytics = {}
CoreGuiFinalStateAnalytics.__index = CoreGuiFinalStateAnalytics

function CoreGuiFinalStateAnalytics.new()
	local self = {
		evenStream = eventStream.new(RbxAnalyticsService),
	}
	setmetatable(self, CoreGuiFinalStateAnalytics)
	return self
end

function CoreGuiFinalStateAnalytics:sendCoreGuiFinalAnalytic()
	local state = {
		placeid = tostring(game.PlaceId),
		universeid = tostring(game.GameId),
		sessionid = RbxAnalyticsService:GetSessionId(),
	}
	for _, enumItem in Enum.CoreGuiType:GetEnumItems() do
		state[enumItem.Name] = tostring(StarterGui:GetCoreGuiEnabled(enumItem))
	end

	local resetButtonCallback = ""
	pcall(function()
		resetButtonCallback = tostring(StarterGui:GetCore("ResetButtonCallback"))
	end)
	state.ResetButtonCallback = resetButtonCallback
	self.evenStream:sendEventDeferred("core_gui_final_state", "core_gui_final_state", state)
end

return CoreGuiFinalStateAnalytics