local parent = script.Parent
local Foundation = script:FindFirstAncestor("Foundation")
local foundationParent = Foundation.Parent
local TextSizeOffsetContext = require(parent.TextSizeOffsetContext)

local React = require(foundationParent.React)

local function useTextSizeOffset()
	return React.useContext(TextSizeOffsetContext)
end

return useTextSizeOffset