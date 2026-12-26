local Songbird = script:FindFirstAncestor("Songbird")

local RoactCompat = require(Songbird.Parent.Dev.RoactCompat)
local MusicTestingUtils = require(Songbird.Parent.Dev.MusicTestingUtils)

return {
	name = Songbird.Name,
	roact = RoactCompat,
	storyRoots = { Songbird.Components },
	mapStory = function(props)
		return function(props2)
			return RoactCompat.createElement(MusicTestingUtils.ContextProviders, {
				theme = props2.theme,
				overlayGui = props2.focus,
				host = props2.host,
			}, RoactCompat.createElement(props, props2))
		end
	end,
}