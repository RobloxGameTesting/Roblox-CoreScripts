local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)
local Tokens = require(Foundation.Providers.Style.Tokens)
local Types = require(script.Parent.Rules.Types)
local formatTokens = require(script.Parent.formatTokens)

local function generateRules(p, callback)
	local formattedTokens = formatTokens(p)
	local v, v2, v3, v4 = callback(p, formattedTokens)
	local joinedArrays = Dash.joinArrays(v, v2, v3)

	return joinedArrays, v, v2, v3, v4
end

return generateRules