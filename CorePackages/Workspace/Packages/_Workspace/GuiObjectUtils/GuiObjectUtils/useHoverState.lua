local useGuiState = require(script.Parent.useGuiState)

local function useHoverState(p): boolean
	local guiState = useGuiState(p)
	return guiState == Enum.GuiState.Hover
end

return useHoverState