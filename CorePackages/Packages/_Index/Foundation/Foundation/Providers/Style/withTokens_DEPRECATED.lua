local parent = script.Parent
local Foundation = script:FindFirstAncestor("Foundation")
local foundationParent = Foundation.Parent

local React = require(foundationParent.React)

local Tokens = require(parent.Tokens)
local TokensContext = require(parent.TokensContext)

local function withTokens_DEPRECATED(render)
	return React.createElement(TokensContext.Consumer, { render = render })
end

return withTokens_DEPRECATED