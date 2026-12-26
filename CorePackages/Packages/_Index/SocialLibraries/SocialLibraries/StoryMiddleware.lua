local dependencies = require(script.Parent.dependencies)
local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox

local AppStyleProvider = UIBlox.App.Style.AppStyleProvider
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

local function StoryMiddleware(props)
	return function(props2)
		return Roact.createElement(AppStyleProvider, {
			style = props2 and v[props2.theme] or v.Default,
		}, {
			Child = Roact.createElement(props, props2),
		})
	end
end

return StoryMiddleware