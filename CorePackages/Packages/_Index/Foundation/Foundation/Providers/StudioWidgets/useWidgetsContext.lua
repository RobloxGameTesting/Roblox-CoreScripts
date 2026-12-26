local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Types = require(script.Parent.Types)
local WidgetsContext = require(script.Parent.WidgetsContext)

local function useWidgetsContext()
	local widgets = React.useContext(WidgetsContext)
	if widgets == nil then
		error("useWidgetsContext must be used within a WidgetsProvider")
	end
	return widgets
end

return useWidgetsContext