local Style = script:FindFirstAncestor("Style")
local parent = Style.Parent
local ArgCheck = require(parent.ArgCheck)
local Dash = require(parent.Dash)
local React = require(parent.React)
local DesignTokenContext = require(script.Parent.DesignTokenContext)

local function useDesignTokens(callback)
	local designToken = React.useContext(DesignTokenContext)
	local fn = callback or Dash.identity

	ArgCheck.assert(designToken, "Design Tokens not found, ensure AppStyleProvider has been configured correctly.")

	return fn(designToken)
end

return useDesignTokens