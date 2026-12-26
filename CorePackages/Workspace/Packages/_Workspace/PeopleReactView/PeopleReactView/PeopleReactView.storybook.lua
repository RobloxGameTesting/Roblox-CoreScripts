local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Signal = require(parent.AppCommonLib).Signal
local LocalizationProvider = require(parent.Localization).LocalizationProvider

local FoundationProvider = Foundation.FoundationProvider
local useStyleSheet = Foundation.Hooks.useStyleSheet

local byPlatform = {
	Default = "Desktop",
	Desktop = "Desktop",
	Console = "Console",
}

local dict = {
	["Feature.SettingsHub.Action.Block"] = "Block",
	["Feature.SettingsHub.Action.Unblock"] = "Unblock",
	["Feature.SettingsHub.Label.Mute"] = "Mute",
	["Feature.SettingsHub.Label.Unmute"] = "Unmute",
	["CoreScripts.InGameMenu.QuickActions.Report"] = "Report",
	["CoreScripts.InGameMenu.GameSettings.Volume"] = "Volume",
	["Feature.SettingsHub.Label.VoiceChat"] = "Voice chat",
	["CoreScripts.InGameMenu.VoiceChatVolumeLower"] = "Voice chat volume",
	["Feature.SettingsHub.Prompt.BuyWhatTheyreWearing"] = "Buy what they’re wearing\t",
	["Feature.SettingsHub.Description.SelectAvatarToCheckoutItems"] = "Select an avatar to check out their items.",
	["Feature.SettingsHub.Description.SelectUsernameToViewProfile"] = "View profiles by selecting a username.",
	["Feature.SettingsHub.Action.Ok"] = "Ok",
}

local localization = {
	Format = function(_, key: string)
		return dict[key] or key
	end,
	changed = Signal.new(),
	GetLocale = function(): string
		return "en-us"
	end,
}

local function StyleLinkPortal(props)
	local styleSheet = useStyleSheet()
	return ReactRoblox.createPortal(
		React.createElement("StyleLink", { StyleSheet = styleSheet }),
		props.overlay
	)
end

local function StoryBookMapStory(props)
	return function(props2)
		local ref = React.useRef(Instance.new("Frame"))
		if ref.current.Parent ~= props2.focus then
			ref.current.Parent = props2.focus
		end

		React.useLayoutEffect(function()
			ref.current.Size = UDim2.fromScale(1, 1)
			ref.current.BackgroundTransparency = 1
		end, {})

		return React.createElement(LocalizationProvider, { localization = localization }, {
			FoundationProvider = React.createElement(FoundationProvider, {
				colorMode = Foundation.Enums.ColorMode.Dark,
				device = props2 and byPlatform[props2.platform] or "Desktop",
				overlayGui = ref.current,
			}, {
				Child = React.createElement(props, props2),
				StyleLink = React.createElement(StyleLinkPortal, { overlay = ref.current }),
			}),
		})
	end
end

return {
	name = PeopleReactView.Name,
	storyRoot = PeopleReactView,
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = StoryBookMapStory,
}