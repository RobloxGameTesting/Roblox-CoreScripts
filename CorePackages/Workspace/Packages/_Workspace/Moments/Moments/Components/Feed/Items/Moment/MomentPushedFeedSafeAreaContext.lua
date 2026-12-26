local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local context = React.createContext(nil)

local function useMomentPushedFeedSafeArea()
	return React.useContext(context)
end

return {
	Context = context,
	useMomentPushedFeedSafeArea = useMomentPushedFeedSafeArea,
}