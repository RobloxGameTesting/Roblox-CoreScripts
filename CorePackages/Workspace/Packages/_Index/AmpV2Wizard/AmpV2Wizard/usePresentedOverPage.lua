local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local ComponentRegistry = require(AmpV2Wizard.ComponentRegistry)
local Types = require(AmpV2Wizard.Types)

local function usePresentedOverPage(node, component, flag: boolean)
	local ref = React.useRef(nil)
	if node == nil or component == nil then
		return nil
	end
	if node.behavior == nil or node.behavior.presentsOverPrevious ~= true then
		if flag then
			ref.current = {
				node = node,
				component = component,
			}
		else
			ref.current = nil
		end

		return nil
	end
	return ref.current
end

return usePresentedOverPage