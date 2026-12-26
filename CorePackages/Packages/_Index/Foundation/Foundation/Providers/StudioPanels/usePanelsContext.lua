local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local PanelsContext = require(script.Parent.PanelsContext)
local Types = require(script.Parent.Types)

local function usePanelsContext()
	local panels = React.useContext(PanelsContext)
	if panels == nil then
		error("usePanelsContext must be used within a PanelsContext")
	end
	return panels
end

return usePanelsContext