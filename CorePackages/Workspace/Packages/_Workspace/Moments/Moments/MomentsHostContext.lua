local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local context = React.createContext(nil)

local function useMomentsHost()
	local context2 = React.useContext(context)
	if context2 == nil then
		return {}
	end
	return context2
end

return {
	MomentsHostContext = context,
	useMomentsHost = useMomentsHost,
}