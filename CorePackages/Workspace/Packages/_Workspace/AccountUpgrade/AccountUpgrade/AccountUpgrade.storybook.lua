local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Http = require(parent.Dev.Http)
local mockHttpResponse = require(parent.Dev.UnitTestHelpers).mockHttpResponse
local Promise = require(parent.Promise)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local mockServices = require(parent.Dev.AuthTestHelpers).TestHelpers.mockServices

local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device

local StatusCodes = Http.StatusCodes

local function validationEndpoint(p: string)
	return Promise.resolve(mockHttpResponse.new(p, { code = 0 }, 0, StatusCodes.OK))
end
local v = {
	Default = { themeName = "Dark", fontName = "Gotham" },
	Dark = { themeName = "Dark", fontName = "Gotham" },
	Light = { themeName = "Light", fontName = "Gotham" },
}

local v2 = {
	Default = ColorMode.Dark,
	Dark = ColorMode.Dark,
	Light = ColorMode.Light,
}

local byPlatform = {
	Default = "Desktop",
	Desktop = "Desktop",
	Phone = "Phone",
	Tablet = "Tablet",
	Console = "Console",
}

local function mapStory(props)
	return function(props2)
		local v3 = props2 and v[props2.theme] or v.Default
		local deviceType = props2 and byPlatform[props2.platform] or "Desktop"
		local colorMode = props2 and v2[props2.theme] or v2.Default

		return mockServices({
			FoundationProvider = React.createElement(FoundationProvider, {
				colorMode = colorMode,
				device = props2 and Device[props2.platform] or Device.Desktop,

				overlayGui = props2 and props2.focus,
			}, {
				Story = React.createElement(props, props2),
			}),
		}, {
			includeStoreProvider = true,

			appStyle = {
				themeName = v3.themeName,
				fontName = v3.fontName,
				deviceType = deviceType,
			},
			extraServices = { [RoactNetworking] = validationEndpoint },
		})
	end
end

return {
	name = "AccountUpgrade",
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
	storyRoots = { AccountUpgrade },
}