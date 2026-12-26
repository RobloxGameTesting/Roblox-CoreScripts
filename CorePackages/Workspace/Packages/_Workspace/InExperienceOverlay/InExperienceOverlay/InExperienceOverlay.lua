local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")

local inExperienceOverlay = script:FindFirstAncestor("InExperienceOverlay")
local parent = inExperienceOverlay.Parent

local CoreGuiCommon = require(parent.CoreGuiCommon)
local Foundation = require(parent.Foundation)
local Localization = require(parent.InExperienceLocales).Localization
local Localization2 = require(parent.Localization)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Songbird = require(parent.Songbird)

local Components = CoreGuiCommon.Components
local View = Foundation.View

local FFlagEnableUISelector = CoreGuiCommon.Flags.FFlagEnableUISelector

local function renderInExperienceOverlay()
	local inExperienceOverlay = Instance.new("ScreenGui")
	inExperienceOverlay.Name = "InExperienceOverlay"
	inExperienceOverlay.DisplayOrder = 6
	inExperienceOverlay.IgnoreGuiInset = true
	inExperienceOverlay.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	inExperienceOverlay.ClipToDeviceSafeArea = false
	inExperienceOverlay.ScreenInsets = Enum.ScreenInsets.None
	inExperienceOverlay.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
	inExperienceOverlay.Parent = CoreGui

	local element = React.createElement(
		Foundation.FoundationProvider,
		{ colorMode = Foundation.Enums.ColorMode.Dark },
		{
			LocalizationProvider = React.createElement(
				Localization2.LocalizationProvider,
				{
					localization = Localization.new(LocalizationService.RobloxLocaleId),
				},
				{
					Popups = React.createElement(
						View,
						{ tag = "size-full" },
						{
							HeadsetDisconnectDialog = React.createElement(Components.HeadsetDisconnectDialog),
							HurtOverlay = React.createElement(Components.HurtOverlay),
							InExperienceUiSelector = if FFlagEnableUISelector
								then React.createElement(Components.InExperienceUiSelector)
								else nil,
						}
					),

					Binders = React.createElement(React.Fragment, {}, {
						SongbirdDebugAudio = React.createElement(Songbird.DebugAudioEmitters),
					}),
				}
			),
		}
	)

	local root = ReactRoblox.createRoot(inExperienceOverlay)
	root:render(element)

	return root
end

return renderInExperienceOverlay