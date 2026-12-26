local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.Dev.ReactRoblox)

local FoundationProvider = Foundation.FoundationProvider

local MockProviders = require(script.Parent.MockProviders)

local Dictionary = Cryo.Dictionary

local Logger = require(GenericAbuseReporting.Logger)
Logger:addSink({
	maxLevel = Logger.Levels.fromString("trace"),
	log = function(_, p, p2)
		print(`[{p2.loggerName}] {p}`)
	end,
})

return {
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = function(props)
		return function(props2)
			local props3 = Dictionary.union(props2, props2.definition and props2.definition.props or {})
			return React.createElement(MockProviders, {}, {
				FoundationProvider = React.createElement(FoundationProvider, {
					colorMode = "Dark",
					preferences = props2.settings,
					overlayGui = props2.focus,
				}, {
					story = React.createElement(props, props3),
				}),
			})
		end
	end,
	storyRoots = { GenericAbuseReporting },
}