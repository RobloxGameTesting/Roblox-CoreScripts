local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local LocalizationService = game:GetService("LocalizationService")

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local RobloxAppLocales = require(parent.RobloxAppLocales)

local FoundationProvider = Foundation.FoundationProvider
local LocalizationProvider = Localization.LocalizationProvider
local Device = Foundation.Enums.Device
local ColorMode = Foundation.Enums.ColorMode
local localization = RobloxAppLocales.Localization
local useStyleSheet = Foundation.Hooks.useStyleSheet

local colorModes = {
	Light = ColorMode.Light,
	Dark = ColorMode.Dark,
}

local devices = {
	Console = Device.Console,
	Desktop = Device.Desktop,
}

local function StyleLinkPortal(props)
	local styleSheet = useStyleSheet()
	return ReactRoblox.createPortal(
		React.createElement("StyleLink", { StyleSheet = styleSheet }),
		props.overlay
	)
end

local function mapStory(props)
	return function(props2)
		local ref = React.useRef(Instance.new("Frame"))
		if ref.current.Parent ~= props2.focus then
			ref.current.Parent = props2.focus
		end

		React.useLayoutEffect(function()
			ref.current.Size = UDim2.fromScale(1, 1)
			ref.current.BackgroundTransparency = 1
		end, {})

		local localization2 = React.useMemo(function()
			return localization.new(LocalizationService.RobloxLocaleId)
		end, {})

		return React.createElement(LocalizationProvider, { localization = localization2 }, {
			FoundationProvider = React.createElement(FoundationProvider, {
				colorMode = colorModes[props2.theme],
				device = devices[props2.platform],
				preferences = props2.settings,
				overlayGui = ref.current,
			}, {
				Story = React.createElement(props, props2),
				StyleLink = React.createElement(StyleLinkPortal, { overlay = ref.current }),
			}),
		})
	end
end

return {
	name = BuildExperience.Name,
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
	storyRoots = { BuildExperience },
}