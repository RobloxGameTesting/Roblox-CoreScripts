local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local Types = require(Foundation.Components.Types)
local useTokens = require(Foundation.Providers.Style.useTokens)

local context = React.createContext(nil)

function useBackgroundStyle()
	local context2 = React.useContext(context)
	local tokens = useTokens()
	if context2 == nil then
		return tokens.Color.Surface.Surface_0
	end
	return context2
end

return {
	useBackgroundStyle = useBackgroundStyle,
	Provider = context.Provider,
}