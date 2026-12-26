local useGuiState = require(script.Parent.useGuiState)

local function usePressState(p): boolean
	local guiState = useGuiState(p)
	return guiState == Enum.GuiState.Press
end

return usePressState