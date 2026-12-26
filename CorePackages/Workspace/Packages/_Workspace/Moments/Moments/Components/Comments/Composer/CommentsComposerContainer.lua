local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local CommentsComposerView = require(script.Parent.CommentsComposerView)
local useCommentsComposerViewModel = require(script.Parent.useCommentsComposerViewModel)

local function CommentsComposerContainer(p)
	local commentsComposerViewModel = useCommentsComposerViewModel(p)
	return React.createElement(CommentsComposerView, commentsComposerViewModel)
end

return CommentsComposerContainer