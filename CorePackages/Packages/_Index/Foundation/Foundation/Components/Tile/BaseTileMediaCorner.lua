local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local getBaseTileMediaCorners = require(script.Parent.getBaseTileMediaCorners)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function BaseTileMediaCorner(props)
	local tokens = useTokens()
	return React.createElement("UICorner", getBaseTileMediaCorners(tokens, props.isContained))
end

return React.memo(BaseTileMediaCorner)