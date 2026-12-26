local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Orientation = require(Foundation.Enums.Orientation)

local OptionSelectorGroupContext = require(script.Parent.OptionSelectorGroupContext)

local function useOptionSelectorGroup()
	return React.useContext(OptionSelectorGroupContext)
end

return useOptionSelectorGroup