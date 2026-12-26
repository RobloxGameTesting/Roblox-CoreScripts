local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)

local None = Dash.None

local context = React.createContext(None)

local function useStyleSheet()
	local context2 = React.useContext(context)
	return if context2 ~= None then context2 else nil
end

return {
	Provider = context.Provider,
	useStyleSheet = useStyleSheet,
}