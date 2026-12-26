local GuiService = game:GetService("GuiService")

local Package = script.Parent.Parent
local SetMenuOpen = require(Package.Actions.SetMenuOpen)
local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)
local SetCurrentPage = require(Package.Actions.SetCurrentPage)

return function(object)
	GuiService:SetMenuIsOpen(false, "InGameMenu")
	GuiService.SelectedCoreObject = nil
	object:dispatch(SetMenuOpen(false))
	object:dispatch(SetCurrentPage(Constants.InitalPageKey))
	SendAnalytics(Constants.AnalyticsMenuCloseName, Constants.AnalyticsMenuActionName, {})
end