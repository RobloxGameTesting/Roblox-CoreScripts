local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Flags = require(Foundation.Utility.Flags)
local StudioUri = require(Foundation.Utility.Plugin.StudioUri)
local usePlugin = require(Foundation.Providers.Plugin.usePlugin)
local useWidgetsContext = require(Foundation.Providers.StudioWidgets.useWidgetsContext)

local PanelsContext = require(script.Parent.PanelsContext)
local PopoverManager = require(script.Parent.Managers.PopoverManager)

local Types = require(script.Parent.Types)

local function PanelsProvider(props)
	local Plugin = usePlugin()
	if Plugin == nil then
		error("PanelsProvider must be used within a plugin context")
	end
	local widgetsContext = if Flags.FoundationPopoverPluginAnchorRefresh then useWidgetsContext() else nil

	local popoverManager = React.useMemo(function()
		return PopoverManager.new(Plugin, props.uriScope)
	end, { Plugin, props.uriScope })

	React.useEffect(function()
		local thread = task.spawn(function()
			popoverManager:prewarmPoolAsync(2)
		end)

		return function()
			if thread then
				task.cancel(thread)
			end

			popoverManager:destroy()
		end
	end, { popoverManager })

	local registerPopoverAsync = React.useCallback(
		function(targetWidgetUri, data, callback, p: number?, p2: string?, flag: boolean?, vector2: Vector2?)
			if Flags.FoundationPopoverPluginAnchorRefresh then
				widgetsContext.refreshAsync(targetWidgetUri)
			end
			local result = popoverManager:openAtAsync(
				{
					targetWidgetUri = targetWidgetUri,
					targetAnchorPoint = data.targetAnchorPoint,
					subjectAnchorPoint = data.subjectAnchorPoint,
					offset = data.offset,
				},
				callback,
				p,
				p2,
				flag,
				if Flags.FoundationPopoverPluginPoolReclaim then vector2 else nil
			)

			return result, function()
				result.close()
			end
		end,
		{ popoverManager, widgetsContext }
	)

	local value = React.useMemo(function()
		return { registerPopoverAsync = registerPopoverAsync }
	end, { registerPopoverAsync })

	return React.createElement(PanelsContext.Provider, { value = value }, props.children)
end

return PanelsProvider