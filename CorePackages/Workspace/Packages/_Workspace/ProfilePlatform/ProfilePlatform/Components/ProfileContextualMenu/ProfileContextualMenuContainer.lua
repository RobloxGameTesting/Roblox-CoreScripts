local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local Navigation = require(parent.Navigation)
local InputHandlers = require(parent.InputHandlers)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)

local ProfileContextualMenu = require(script.Parent.ProfileContextualMenu)
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local useProfileActions = require(ProfilePlatform.Hooks.useProfileActions)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useNavigation = Navigation.useNavigation
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useAppFocusRoot = FocusNavigationUtils.useAppFocusRoot
local Constants = require(ProfilePlatform.Common.Constants)
local Enums = require(ProfilePlatform.Common.Enums)
local FFlagProfilePlatformAddTC = require(parent.SharedFlags).FFlagProfilePlatformAddTC
local FFlagProfileContextualMenuDisableFix = require(parent.SharedFlags).FFlagProfileContextualMenuDisableFix
local FFlagProfileFixMenuNavigation = require(parent.SharedFlags).FFlagProfileFixMenuNavigation

local function ProfileContextualMenuContainer(_)
	local screenSize = useScreenSize()
	local navigation = useNavigation()

	local param = navigation.getParam(Constants.Navigation.ON_CLOSE)
	local param2 = navigation.getParam(Constants.Navigation.GET_ROOT_ELEMENT_REF)
	local param3 = navigation.getParam(Constants.Navigation.ON_DISMISS_REF)

	local current = param2()
	local rootElementPosition = if current then current.AbsolutePosition else Vector2.new(0, 0)

	local profileJsonComponent = useProfileJsonComponent(Enums.Components.Actions) or {}

	local profileActions = useProfileActions(Enums.ButtonSurface.ContextualMenu)
	local contextual = profileJsonComponent.contextual

	local state, setState = React.useState(true)

	local callback = React.useCallback(function()
		setState(false)
		navigation.pop()
		param()
	end, { navigation, param })

	local menuRef = if FFlagProfileFixMenuNavigation
		then useAppFocusRoot({
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
			customEventHandlers = {
				[FocusNavigationEventNameEnum.NavigateBack] = {
					handler = InputHandlers.onRelease(function()
						callback()
					end),
				},
			},
			isAutoFocusRoot = true,
			isFocusable = state,
		})
		else nil

	React.useEffect(function()
		if not param3 then
			return
		end
		param3.current = callback
		return function()
			param3.current = nil
		end
	end, { callback })

	local buttonProps = React.useMemo(function()
		if not contextual then
			return {}
		end

		local result = {}
		for _, key in contextual do
			local profileAction = profileActions[key]

			if profileAction then
				table.insert(result, {
					text = profileAction.text,
					disabled = if FFlagProfileContextualMenuDisableFix then nil
						elseif FFlagProfilePlatformAddTC then profileAction.isDisabled
						else nil,
					isDisabled = if FFlagProfileContextualMenuDisableFix then profileAction.isDisabled else nil,
					onActivated = function()
						callback()
						profileAction.onActivated()
					end,
				})
			end
		end
		return result
	end, { contextual, callback, profileActions })

	if FFlagProfileFixMenuNavigation then
		return React.createElement(ProfileContextualMenu, {
			buttonProps = buttonProps,
			screenSize = screenSize,
			onDismiss = callback,
			rootElementPosition = rootElementPosition,
			rootElementRef = { current = current },
			isOpen = state,
			menuRef = menuRef,
		})
	end
	return (React.createElement(FocusNavigableSurfaceWrapper, {
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isIsolated = true,
		customEventHandlers = {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					callback()
					object:cancel()
				end),
			},
		},
	}, {
		React.createElement(ProfileContextualMenu, {
			buttonProps = buttonProps,
			screenSize = screenSize,
			onDismiss = callback,
			rootElementPosition = rootElementPosition,
			rootElementRef = { current = current },
			isOpen = state,
		}),
	}))
end

return ProfileContextualMenuContainer