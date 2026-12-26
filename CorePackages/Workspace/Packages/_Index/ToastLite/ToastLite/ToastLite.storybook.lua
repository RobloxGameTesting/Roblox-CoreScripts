local ToastLite = script:FindFirstAncestor("ToastLite")
local parent = ToastLite.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)

local ReactRoblox = require(parent.Dev.ReactRoblox)
local RobloxAppUIBloxConfig = require(parent.Dev.RobloxAppUIBloxConfig)

UIBlox.init(RobloxAppUIBloxConfig)

local AppStyleProvider = UIBlox.App.Style.AppStyleProvider

local v = {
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

return {
	name = "ToastLite",
	storyRoot = ToastLite,
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = function(props)
		return function(props2)
			return React.createElement(AppStyleProvider, {
				style = props2 and v[props2.theme] or v.Default,
			}, {
				Child = React.createElement(props, props2),
			})
		end
	end,
}