local LocalizationService = game:GetService("LocalizationService")

local ProfileCard = script:FindFirstAncestor("ProfileCard")
local parent = ProfileCard.Parent

local Foundation = require(parent.Foundation)
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local React = require(parent.React)
local ReactRoblox = require(parent.Dev.ReactRoblox)
local Localization = require(parent.Dev.RobloxAppLocales).Localization
local UIBlox = require(parent.UIBlox)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

UIBlox.init(require(parent.Dev.RobloxAppUIBloxConfig))

local AppFeaturePolicies = UniversalAppPolicy.AppFeaturePolicies
local AppStyleProvider = UIBlox.App.Style.AppStyleProvider
local RoactAppPolicy = UniversalAppPolicy.RoactAppPolicy

local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device
local FoundationProvider = Foundation.FoundationProvider

local defaults = {
	Default = ColorMode.Dark,
	Dark = ColorMode.Dark,
	Light = ColorMode.Light,
}

local function isControlEnabled(controls, key: string): boolean
	if controls == nil then
		return false
	end
	if controls[key] == true then
		return true
	end
	for text, control in controls do
		if type(text) == "string" and string.sub(text, 1, #key) == key and control == true then
			return true
		end
	end
	return false
end

local function mapStory(props)
	return function(props2)
		local localization = React.useMemo(function()
			return Localization.new(LocalizationService.RobloxLocaleId)
		end, {})

		local default = defaults[props2.theme] or defaults.Default
		local controlEnabled = isControlEnabled(props2.controls, "showUncheckedBadge")

		return React.createElement(LocalizationProvider, { localization = localization }, {
			Policy = React.createElement(RoactAppPolicy.Provider, {
				key = tostring(controlEnabled),
				policy = { AppFeaturePolicies },
				policyData = { ShowUncheckedBadge = controlEnabled },
			}, {
				Foundation = React.createElement(FoundationProvider, {
					colorMode = default,
					device = Device[props2.platform] or Device.Desktop,
					preferences = props2.settings,
					scale = props2.settings and props2.settings.scale,
				}, {
					AppStyle = React.createElement(AppStyleProvider, {
						style = {
							themeName = default,
							fontName = "Gotham",
						},
					}, {
						Story = React.createElement(props, props2),
					}),
				}),
			}),
		})
	end
end

return {
	name = "ProfileCard",
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
	storyRoots = { ProfileCard },
}