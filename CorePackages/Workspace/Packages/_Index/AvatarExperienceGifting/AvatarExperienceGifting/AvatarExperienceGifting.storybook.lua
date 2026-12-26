local AvatarExperienceGifting = script:FindFirstAncestor("AvatarExperienceGifting")
local parent = AvatarExperienceGifting.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ReactRoblox = require(parent.Dev.ReactRoblox)

local FoundationProvider = Foundation.FoundationProvider
local Theme = Foundation.Enums.Theme
local Device = Foundation.Enums.Device
local useStyleSheet = Foundation.Hooks.useStyleSheet

local v = {
	Default = Theme.Dark,
	Light = Theme.Light,
	Dark = Theme.Dark,
}

local v2 = {
	Default = Device.Desktop,
	Desktop = Device.Desktop,
	Console = Device.Console,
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
			ref.current.Name = "AvatarExperienceGiftingOverlay"
			ref.current.Size = UDim2.fromScale(1, 1)
			ref.current.BackgroundTransparency = 1
		end, {})

		return React.createElement(FoundationProvider, {
			theme = props2 and v[props2.theme] or v.Default,
			device = props2 and v2[props2.platform] or v2.Default,
			preferences = props2 and props2.settings,
			overlayGui = ref.current,
		}, {
			Story = React.createElement(props, props2),
			StyleLink = React.createElement(StyleLinkPortal, { overlay = ref.current }),
		})
	end
end

return {
	name = AvatarExperienceGifting.Name,
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
	storyRoots = { AvatarExperienceGifting },
}