local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local InputPlacement = require(Foundation.Enums.InputPlacement)
local InputSize = require(Foundation.Enums.InputSize)
local Types = require(Foundation.Components.Types)

local AccordionContext = require(script.Parent.AccordionContext)

local function useAccordion()
	return React.useContext(AccordionContext)
end

return useAccordion