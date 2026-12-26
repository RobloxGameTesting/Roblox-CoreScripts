local GuiService = game:GetService("GuiService")

local Package = script.Parent.Parent
local SetMenuOpen = require(Package.Actions.SetMenuOpen)
local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)
local SetCurrentPage = require(Package.Actions.SetCurrentPage)
local SetMenuIconTooltipOpen = require(Package.Actions.SetMenuIconTooltipOpen)

return function(source)
	return function(object)
		GuiService:SetMenuIsOpen(true, "InGameMenu")
		object:dispatch(SetMenuOpen(true))
		object:dispatch(SetCurrentPage(Constants.MainPagePageKey))

		if object:getState().nativeClosePrompt.menuIconTooltipOpen then
			object:dispatch(SetMenuIconTooltipOpen(false))
		end

		SendAnalytics(Constants.AnalyticsMenuOpenName, Constants.AnalyticsMenuActionName, {
			source = source,
		})
	end
end