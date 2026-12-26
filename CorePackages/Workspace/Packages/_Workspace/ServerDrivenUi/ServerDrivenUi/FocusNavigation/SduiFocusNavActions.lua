local GuiService = game:GetService("GuiService")
local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local SduiCoreSystem = require(parent.SduiCoreSystem)

local function SduiFocusNavActions(p)
	local keys = p.focusNavActions.keys
	local events = p.focusNavActions.events
	local result = React.useMemo(function()
		if p.guiObject then
			return p.guiObject
		end
		return GuiService.SelectedCoreObject
	end, { p.guiObject })

	local eventMap = ReactFocusNavigation.useEventMap(keys)

	local eventHandlerMap = ReactFocusNavigation.useEventHandlerMap(events, eventMap)

	React.useEffect(function()
		if eventHandlerMap then
			eventHandlerMap(result)
		end
		return function()
			eventHandlerMap(nil)
		end
	end, { eventHandlerMap, result })

	return nil
end

return React.memo(SduiFocusNavActions)