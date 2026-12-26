local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local CommentRowView = require(script.Parent.CommentRowView)
local useCommentRowViewModel = require(script.Parent.useCommentRowViewModel)

local function CommentRowContainer(p)
	local commentRowViewModel = useCommentRowViewModel(p)
	return React.createElement(CommentRowView, commentRowViewModel)
end

return CommentRowContainer