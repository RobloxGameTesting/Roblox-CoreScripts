local GuiService = game:GetService("GuiService")

local Package = script.Parent.Parent
local SetMenuOpen = require(Package.Actions.SetMenuOpen)
local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)
local SetCurrentPage = require(Package.Actions.SetCurrentPage)

local list = { Constants.ReportDialogKey }

return function(source, p)
	return function(object)
		if not p then
			p = Constants.defaultPageKey
		end

		if not table.find(list, p) then
			if p ~= Constants.InitalPageKey then
				GuiService:SetMenuIsOpen(true, "InGameMenu")
			end

			object:dispatch(SetMenuOpen(true))
			object:dispatch(SetCurrentPage(p))
		end
		SendAnalytics(Constants.AnalyticsMenuOpenName, Constants.AnalyticsMenuActionName, {
			source = source,
		})
	end
end