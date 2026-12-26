local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Flags = require(Foundation.Utility.Flags)
local StudioUri = require(Foundation.Utility.Plugin.StudioUri)
local usePlugin = require(Foundation.Providers.Plugin.usePlugin)

local WidgetManager = require(script.Parent.WidgetManager)
local WidgetsContext = require(script.Parent.WidgetsContext)

local Types = require(script.Parent.Types)

local function WidgetsProvider(props)
	local Plugin = usePlugin()
	if Plugin == nil then
		error("WidgetsProvider must be used within a Plugin context")
	end

	local widgetManager = React.useMemo(function()
		return WidgetManager.new(Plugin:GetPluginComponent("Widgets"))
	end, { Plugin })

	React.useEffect(function()
		return function()
			widgetManager:destroy()
		end
	end, { widgetManager })

	local register = React.useCallback(function(a, b)
		widgetManager:register(a, b)
	end, { widgetManager })

	local deregister = React.useCallback(function(a, b)
		widgetManager:deregister(a, b)
	end, { widgetManager })

	local v = if Flags.FoundationPopoverPluginAnchorRefresh
		then React.useCallback(function(p)
			return widgetManager:refreshAsync(p)
		end, { widgetManager })
		else nil

	local nextId = React.useCallback(function()
		return widgetManager:nextId()
	end, { widgetManager })

	local value = React.useMemo(function()
		return {
			register = register,
			deregister = deregister,
			refreshAsync = if Flags.FoundationPopoverPluginAnchorRefresh then v else nil,
			nextId = nextId,
		}
	end, { register, deregister, v, nextId })

	return React.createElement(WidgetsContext.Provider, { value = value }, props.children)
end

return WidgetsProvider