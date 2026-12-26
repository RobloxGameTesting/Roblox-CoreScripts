local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)

local WidgetListBreakPointEnum = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListBreakPointEnum)
local WidgetPanelView = require(script.Parent.WidgetPanelView)
local useWidgetPanelViewModel = require(script.Parent.useWidgetPanelViewModel)

local function WidgetPanelContainer(p)
	local widgetPanelViewModel = useWidgetPanelViewModel(p)
	if widgetPanelViewModel.status ~= "visible" then
		return nil
	end
	return React.createElement(WidgetPanelView, widgetPanelViewModel.viewProps)
end

return React.memo(WidgetPanelContainer)