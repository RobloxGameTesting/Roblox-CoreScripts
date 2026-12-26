local AppPageShell = script:FindFirstAncestor("AppPageShell")
local parent = AppPageShell.Parent

local AppCommonLib = require(parent.AppCommonLib)
local React = require(parent.React)

local PageTypes = require(AppPageShell.PageTypes)
local createPageScrollStore = require(AppPageShell.createPageScrollStore)

return React.createContext({
	scrollViewPositionChangedSignal = nil,
	verticalScrollingFrameRef = nil,
	impressionsParentScrollingFrameRef = nil,
})