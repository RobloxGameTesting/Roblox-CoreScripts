local ChatLineReporting = script:FindFirstAncestor("ChatLineReporting")
local parent = ChatLineReporting.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local ReactRoblox = require(parent.Dev.ReactRoblox)

local MockProviders = require(script.Parent.MockProviders)

local Dictionary = Cryo.Dictionary

return {
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = function(props)
		return function(p)
			local props2 = Dictionary.union(p, p.definition and p.definition.props or {})
			return React.createElement(MockProviders, {}, {
				story = React.createElement(props, props2),
			})
		end
	end,
	storyRoots = { ChatLineReporting },
}