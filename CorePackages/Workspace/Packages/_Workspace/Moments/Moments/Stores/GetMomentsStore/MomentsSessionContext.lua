local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local createMomentsStore = require(script.Parent.createMomentsStore)
local parentModule = require(script.Parent)

local context = React.createContext(nil)

local function useMomentsSession()
	local context2 = React.useContext(context)
	if context2 == nil then
		return parentModule()
	end

	return context2
end

return {
	MomentsSessionContext = context,
	useMomentsSession = useMomentsSession,
}