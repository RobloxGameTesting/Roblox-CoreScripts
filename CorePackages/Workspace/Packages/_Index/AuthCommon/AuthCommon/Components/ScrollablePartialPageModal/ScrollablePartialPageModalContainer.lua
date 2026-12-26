local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local React = require(parent.React)

local ScrollablePartialPageModalView = require(script.Parent.ScrollablePartialPageModalView)
local useScrollablePartialPageModalViewModel = require(script.Parent.useScrollablePartialPageModalViewModel)

local function ScrollablePartialPageModalContainer(p)
	local scrollablePartialPageModalViewModel = useScrollablePartialPageModalViewModel(p)
	return React.createElement(ScrollablePartialPageModalView, scrollablePartialPageModalViewModel)
end

return ScrollablePartialPageModalContainer