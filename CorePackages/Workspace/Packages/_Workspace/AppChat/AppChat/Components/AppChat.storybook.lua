local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local Logger = require(AppChat.Logger)
local UIBlox = require(parent.UIBlox)
local RobloxAppUIBloxConfig = require(parent.Dev.RobloxAppUIBloxConfig)

UIBlox.init(RobloxAppUIBloxConfig)

local Roact = require(parent.Roact)
local Cryo = require(parent.Cryo)

local MockProviders = require(AppChat.Components.MockProviders)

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

local Logger2 = require(parent.Loggers).Logger
Logger2:addSink({
	maxLevel = Logger2.Levels.fromString("trace"),
	log = function(_, p, _)
		print(p)
	end,
})

Logger:setParent(Logger2)

return {
	roact = Roact,
	mapStory = function(props)
		return function(p)
			local definitionProps = p and p.definition and p.definition.props or {}
			local v2 = p and v[p.theme] or v.Default

			return Roact.createElement(MockProviders, {
				rodux = definitionProps.rodux,
				themeName = v2.themeName,
			}, {
				story = Roact.createElement(props, Cryo.Dictionary.union(definitionProps, p)),
			})
		end
	end,
}