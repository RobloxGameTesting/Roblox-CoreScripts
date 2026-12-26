local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device
local ReactRoblox = require(parent.ReactRoblox)

local colorModes = {
	Light = ColorMode.Light,
	Dark = ColorMode.Dark,
}

local function mapStory(props)
	return function(props2)
		return React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			}),
			FoundationContext = React.createElement(FoundationProvider, {
				colorMode = colorModes[props2.theme],
				device = Device[props2.platform],
				preferences = props2.settings,
				scale = props2.settings and props2.settings.scale,
			}, {
				Child = React.createElement(props, props2),
			}),
		})
	end
end

return {
	name = "SduiSharedUtilities",
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
}