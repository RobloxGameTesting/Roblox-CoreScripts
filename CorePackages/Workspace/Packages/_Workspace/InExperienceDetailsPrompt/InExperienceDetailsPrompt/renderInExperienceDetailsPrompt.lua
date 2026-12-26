local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")
local InExperienceDetailsPrompt = script:FindFirstAncestor("InExperienceDetailsPrompt")
local parent = InExperienceDetailsPrompt.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceRegistry = FocusNavigationUtils.FocusNavigableSurfaceRegistry
local Provider = FocusNavigableSurfaceRegistry.Provider
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local Localization = require(parent.InExperienceLocales).Localization
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local ReactRoblox = require(parent.ReactRoblox)

local InExperienceDetailsPromptApp = require(InExperienceDetailsPrompt.InExperienceDetailsPromptApp)

local FFlagLuaAppIedpOverlayAndNavigationFix = require(parent.SharedFlags).FFlagLuaAppIedpOverlayAndNavigationFix

local displayOrder = game:DefineFastInt("InExperienceDetailsPromptDisplayOrder", -1)

local function createFocusNavigationService() -- 1 equivalent call inferred from this helper
	return ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
end

local function renderInExperienceDetailsPrompt()
	local folder = Instance.new("Folder")
	folder.Name = FFlagLuaAppIedpOverlayAndNavigationFix and "InExperienceDetailsPromptApp"
		or "InExperienceDetailsPrompt"

	folder.Parent = CoreGui
	local inExperienceDetailsPromptOverlay
	if FFlagLuaAppIedpOverlayAndNavigationFix then
		inExperienceDetailsPromptOverlay = Instance.new("ScreenGui")
		inExperienceDetailsPromptOverlay.Parent = folder
		inExperienceDetailsPromptOverlay.Name = "InExperienceDetailsPromptOverlay"
		inExperienceDetailsPromptOverlay.DisplayOrder = displayOrder
		inExperienceDetailsPromptOverlay.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		inExperienceDetailsPromptOverlay.Enabled = true
		inExperienceDetailsPromptOverlay.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
		inExperienceDetailsPromptOverlay.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
		inExperienceDetailsPromptOverlay.ClipToDeviceSafeArea = false
	end
	local focusNavigationService = createFocusNavigationService() -- inferred equivalent call
	local element = React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			FoundationProvider = React.createElement(FoundationProvider, {
				colorMode = Foundation.Enums.ColorMode.Dark,
				overlayGui = if FFlagLuaAppIedpOverlayAndNavigationFix then inExperienceDetailsPromptOverlay else nil,
			}, {
				FocusNavigationProvider = React.createElement(
					ReactFocusNavigation.FocusNavigationContext.Provider,
					{ value = focusNavigationService },
					{
						FocusNavigationRegistryProvider = React.createElement(Provider, nil, {
							InExperienceDetailsPromptApp = React.createElement(InExperienceDetailsPromptApp),
						}),
					}
				),
			}),
		}
	)

	local root = ReactRoblox.createRoot(if FFlagLuaAppIedpOverlayAndNavigationFix then inExperienceDetailsPromptOverlay else folder)
	root:render(element)
	return root
end

return renderInExperienceDetailsPrompt