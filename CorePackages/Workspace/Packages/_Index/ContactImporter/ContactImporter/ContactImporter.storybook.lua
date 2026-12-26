local parent = script.Parent
local parent2 = parent.Parent

local UIBlox = require(parent2.UIBlox)

UIBlox.init(require(parent2.Dev.RobloxAppUIBloxConfig))

local dependencies = require(parent.dependencies)
local Roact = dependencies.Roact
local llama = dependencies.llama

local mockLocale = require(parent2.Dev.SocialTestHelpers).StoryHelpers.mockLocale
local AppStyleProvider = UIBlox.App.Style.AppStyleProvider

Roact.setGlobalConfig({
	propValidation = true,
	elementTracing = true,
})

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

local v2 = { language = "en-us" }

return {
	name = "ContactImporter",
	storyRoot = parent,
	roact = Roact,
	mapDefinition = function(props)
		local joined = llama.Dictionary.join(v2, props.controls or {})
		return llama.Dictionary.join(props, { controls = joined })
	end,
	mapStory = function(props)
		return function(p)
			return Roact.createElement(AppStyleProvider, {
				style = p and v[p.theme] or v.Default,
			}, { Child = mockLocale(props, p) })
		end
	end,
}