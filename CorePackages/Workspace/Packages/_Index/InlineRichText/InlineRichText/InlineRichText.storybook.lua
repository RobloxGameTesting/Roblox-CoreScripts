local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent
local UIBlox = require(parent.UIBlox)
local RobloxAppUIBloxConfig = require(parent.Dev.RobloxAppUIBloxConfig)

UIBlox.init(RobloxAppUIBloxConfig)

local Roact = require(parent.Dev.Roact)
local Cryo = require(parent.Cryo)

local MockProviders = require(InlineRichText.MockProviders)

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

return {
	roact = Roact,
	mapStory = function(props)
		return function(p)
			local definitionProps = p and p.definition and p.definition.props or {}
			local v2 = p and v[p.theme] or v.Default

			return Roact.createElement(MockProviders, { themeName = v2.themeName }, {
				story = Roact.createElement(props, Cryo.Dictionary.union(definitionProps, p)),
			})
		end
	end,
}