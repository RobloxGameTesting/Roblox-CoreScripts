local parent = script.Parent
local Foundation = script:FindFirstAncestor("Foundation")
local foundationParent = Foundation.Parent

local Tokens = require(parent.Tokens)
local TokensContext = require(parent.TokensContext)

local React = require(foundationParent.React)

local function useTokens()
	local tokens = React.useContext(TokensContext)
	return tokens
end

return useTokens