local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local RobloxAppLocales = require(parent.RobloxAppLocales)

local LocalizationProvider = Localization.LocalizationProvider
local localization = RobloxAppLocales.Localization

local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device

local colorModes = {
	Dark = ColorMode.Dark,
	Light = ColorMode.Light,
}

local useStyleSheet = Foundation.Hooks.useStyleSheet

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
			React.createElement(FoundationProvider, {
				colorMode = colorModes[props2.theme] or ColorMode.Dark,
				device = Device[props2.platform] or Device.Phone,
				preferences = props2.settings,
				scale = props2.settings and props2.settings.scale,
				overlayGui = ref.current,
			}, {
				Story = React.createElement(props, props2),
				StyleLink = React.createElement(StyleLinkPortal, { overlay = ref.current }),
			}),
		})
	end
end

return {
	name = "ShareSheet",
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
	storyRoot = ShareSheet,
}