local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local Logger = require(FriendsLanding.Logger)
local dependencies = require(FriendsLanding.dependencies)
local UIBlox = dependencies.UIBlox
local AppStyleProvider = UIBlox.App.Style.AppStyleProvider
local Roact = dependencies.Roact
local UniversalAppPolicy = dependencies.UniversalAppPolicy
local llama = dependencies.llama

local parent = FriendsLanding.Parent
local mockLocale = require(parent.Dev.SocialTestHelpers).StoryHelpers.mockLocale

local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode

local Lumberyak = dependencies.Lumberyak
local logger = Lumberyak.Logger.new()

local levels = logger.Levels.fromString("info")

logger:addSink({
	maxLevel = levels,
	log = function(_, p, _)
		print(p)
	end,
})

Logger:setParent(logger)

local v = {
	Default = {
		themeName = "Light",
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

local colorModes = {
	Light = ColorMode.Light,
	Dark = ColorMode.Dark,
}

local v2 = { language = "en-us" }

local Storybook = {}

function Storybook.mapDefinition(props)
	local joined = llama.Dictionary.join(v2, props.controls or {})
	return llama.Dictionary.join(props, { controls = joined })
end
Storybook.roact = Roact
function Storybook.mapStory(props)
	return function(props2)
		local style = props2 and v[props2.theme] or v.Default

		return Roact.createElement(FoundationProvider, { colorMode = colorModes[style.themeName] }, {
			AppStyle = Roact.createElement(AppStyleProvider, { style = style }, {
				Roact.createElement(UniversalAppPolicy.Provider, {
					policy = {
						function()
							return {
								getShowDisplayName = function()
									return props2.controls.getShowDisplayName
								end,
							}
						end,
					},
				}, { Child = mockLocale(props, props2) }),
			}),
		})
	end
end

return Storybook