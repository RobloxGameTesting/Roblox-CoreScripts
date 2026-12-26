local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)

local context = React.createContext(nil)

local function useCommentsListRow()
	local context2 = React.useContext(context)
	assert(context2 ~= nil, "Comments list rows must render inside CommentsListRowContext")
	return context2
end

return {
	CommentsListRowContext = context,
	useCommentsListRow = useCommentsListRow,
}