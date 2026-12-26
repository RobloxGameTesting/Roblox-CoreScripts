local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local CommentsPanelBodyView = require(script.Parent.CommentsPanelBodyView)
local useCommentsPanelBodyViewModel = require(script.Parent.useCommentsPanelBodyViewModel)

local function CommentsPanelBodyContainer(p)
	local commentsPanelBodyViewModel = useCommentsPanelBodyViewModel(p)
	return React.createElement(CommentsPanelBodyView, commentsPanelBodyViewModel)
end

return CommentsPanelBodyContainer