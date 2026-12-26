local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local CommentsListView = require(script.Parent.CommentsListView)
local useCommentsListViewModel = require(script.Parent.useCommentsListViewModel)

local function CommentsListContainer(p)
	local commentsListViewModel = useCommentsListViewModel(p)
	return React.createElement(CommentsListView, commentsListViewModel)
end

return CommentsListContainer