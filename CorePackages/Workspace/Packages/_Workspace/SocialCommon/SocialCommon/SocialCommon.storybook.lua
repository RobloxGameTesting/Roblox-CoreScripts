local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent

local React = require(parent.React)
local ReactRoblox = require(parent.Dev.ReactRoblox)
local RoactRodux = require(parent.RoactRodux)
local Rodux = require(parent.Rodux)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local UnitTestHelpers = require(parent.Dev.UnitTestHelpers)
local SocialTestHelpers = require(parent.Dev.SocialTestHelpers)

local FoundationProvider = Foundation.FoundationProvider
local LocalizationProvider = Localization.LocalizationProvider
local LocalizationRoactContext = Localization.LocalizationRoactContext
local createStyleProvider = UnitTestHelpers.createStyleProvider
local mockLocale = SocialTestHelpers.StoryHelpers.mockLocale

local store = Rodux.Store.new(function(resolve)
	return resolve
end, { ScreenSize = Vector2.new(390, 844) }, { Rodux.thunkMiddleware })

local function withTolerantLocalization(p) -- 1 equivalent call inferred from this helper
	return function(props)
		local localizationRoact = React.useContext(LocalizationRoactContext)

		local localization = React.useMemo(function()
			return setmetatable({
				Format = function(self, p, p2)
					local success, result = pcall(function()
						return localizationRoact:Format(p, p2)
					end)
					return if success then result else `«{p}»`
				end,
			}, { __index = localizationRoact })
		end, { localizationRoact })

		return React.createElement(LocalizationProvider, { localization = localization }, {
			Story = React.createElement(p, props),
		})
	end
end

local function mapStory(props)
	local result = withTolerantLocalization(props) -- inferred equivalent call
	return function(p)
		return React.createElement(FoundationProvider, {
			device = "Phone",
			colorMode = p and p.theme == "Light" and "Light" or "Dark",
		}, {
			Store = React.createElement(RoactRodux.StoreProvider, { store = store }, {
				Style = createStyleProvider({ Localization = mockLocale(result, p) }),
			}),
		})
	end
end

return {
	name = "SocialCommon",
	storyRoots = { SocialCommon },
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
}