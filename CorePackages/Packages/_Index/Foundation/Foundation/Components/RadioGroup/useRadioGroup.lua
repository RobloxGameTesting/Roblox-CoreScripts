local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local RadioGroupContext = require(script.Parent.RadioGroupContext)

local function useRadioGroup()
	return React.useContext(RadioGroupContext)
end

return useRadioGroup