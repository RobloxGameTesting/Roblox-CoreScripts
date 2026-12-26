local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)

local context = React.createContext(nil)

local function useObservingUserId()
	return React.useContext(context)
end

return {
	Context = context,
	useObservingUserId = useObservingUserId,
}