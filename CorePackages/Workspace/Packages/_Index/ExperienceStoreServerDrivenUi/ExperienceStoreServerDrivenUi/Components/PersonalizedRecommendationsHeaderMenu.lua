local HttpService = game:GetService("HttpService")

local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local AppBlox = require(parent.AppBlox)
local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local useFocusRoot = FocusNavigationUtils.useFocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local NavigateBack = FocusNavigationUtils.FocusNavigationEventNameEnum.NavigateBack

local eventMap = {
	[Enum.KeyCode.ButtonB] = NavigateBack,
	[Enum.KeyCode.Escape] = NavigateBack,
}

local function PersonalizedRecommendationsHeaderMenu()
	local label = useLocalization({ label = "Feature.AccountSettings.Heading.Tab.PersonalizedRecommendations" }).label
	local menuKey = React.useState(function()
		return `dev-store-see-all-personalized-recommendations-{HttpService:GenerateGUID(false)}`
	end)

	local callback = React.useCallback(function()
		AppBlox.getOverflowMenuSignalStore().closeMenu(menuKey)
	end, { menuKey })

	React.useEffect(function()
		return callback
	end, { callback })

	local eventHandlers = React.useMemo(function()
		return {
			[NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					callback()
					object:cancel()
				end),
			},
		}
	end, { callback })

	local focusRoot = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
		isAutoFocusRoot = true,
		shouldRestoreFocus = false,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})
	local setFocusRef = React.useCallback(function(p)
		if type(focusRoot) == "function" then
			focusRoot(p)
		end
	end, { focusRoot })

	return React.createElement(AppBlox.OverflowMenu, {
		hasOverflowButton = true,
		shouldShowAnchor = true,
		menuKey = menuKey,
		setFocusRef = setFocusRef,
		menuItems = {
			{
				id = "personalizedRecommendations",
				icon = Foundation.Enums.IconName.Gear,
				text = label,
				onActivated = function()
					local AccountSettingsEntryPoints = require(parent.AccountSettingsEntryPoints)
					AccountSettingsEntryPoints.openAccountSettings(
						AccountSettingsEntryPoints.Page.PersonalizedRecommendations,
						{ surfaceKey = "ExperienceDetails_Store" }
					)
				end,
			},
		},
	})
end

return React.memo(PersonalizedRecommendationsHeaderMenu)