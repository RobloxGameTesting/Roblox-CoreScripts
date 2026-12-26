local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local InputHandlers = require(parent.InputHandlers)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local autoFocusNavigation = require(script.Parent.autoFocusNavigation)

local function isolatedAutoFocusNavigation(p, surfaceIdentifier, callback)
	return function(props)
		local result = React.useMemo(function()
			return {
				[FocusNavigationEventNameEnum.NavigateBack] = {
					handler = InputHandlers.onRelease(function(object)
						if callback then
							callback(props)
							object:cancel()
						end
					end),
				},
			}
		end, { callback })

		return React.createElement(FocusNavigationUtils.FocusNavigableSurfaceWrapper, {
			surfaceIdentifier = surfaceIdentifier,
			isIsolated = true,
			shouldRestoreFocus = true,
			isAutoFocusRoot = false,
			isFocusable = true,
			customEventHandlers = if callback then result else nil,
		}, { content = React.createElement(autoFocusNavigation(p), props) })
	end
end

return isolatedAutoFocusNavigation