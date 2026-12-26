local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local CorePackages = game:GetService("CorePackages")
local Package = script.Parent.Parent

local GetDefaultQualityLevel = require(CorePackages.Workspace.Packages.AppCommonLib).GetDefaultQualityLevel
local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)

return function()
	SendAnalytics(Constants.AnalyticsInGameMenuName, Constants.AnalyticsLeaveGameName, {
		confirmed = Constants.AnalyticsConfirmedName,
	})
	GuiService.SelectedCoreObject = nil
	for _ = 1, 2 do
		RunService.RenderStepped:Wait()
	end
	game:Shutdown()
	settings().Rendering.QualityLevel = GetDefaultQualityLevel()
end