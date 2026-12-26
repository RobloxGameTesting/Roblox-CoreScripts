local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")

local parent = AvatarExperienceSave.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device
local ReactRoblox = require(parent.Dev.ReactRoblox)

local colorModes = {
	Light = ColorMode.Light,
	Dark = ColorMode.Dark,
}

local devices = {
	Console = Device.Console,
	Desktop = Device.Desktop,
}

local styleTable = {
	Default = {
		themeName = "Dark",
		fontName = "Gotham",
	},
	Light = {
		themeName = "Light",
		fontName = "Gotham",
	},
	Dark = {
		themeName = "Dark",
		fontName = "Gotham",
	},
}

local function mapStory(props)
	return function(props2)
		local colorMode = colorModes[props2.theme]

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
			FoundationProvider = React.createElement(FoundationProvider, {
				styleTable = styleTable,
				colorMode = colorMode,
				device = devices[props2.platform],
				DONOTUSE_colorUpdate = true,
			}, { Child = React.createElement(props, props2) }),
		})
	end
end

return {
	name = "AvatarExperienceSave",
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
}