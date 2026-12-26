local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local ListContext = require(script.Parent.ListContext)

local function useList()
	return React.useContext(ListContext)
end

return useList