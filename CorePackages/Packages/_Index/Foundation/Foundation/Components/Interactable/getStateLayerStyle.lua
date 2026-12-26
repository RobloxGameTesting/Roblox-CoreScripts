local Foundation = script:FindFirstAncestor("Foundation")

local Tokens = require(Foundation.Providers.Style.Tokens)
local Types = require(Foundation.Components.Types)

local ColorNamespace = require(Foundation.Enums.ColorNamespace)

local StateLayerMode = require(Foundation.Enums.StateLayerMode)

local ControlState = require(Foundation.Enums.ControlState)

function guiStateToStateLayer(p): string
	if p == ControlState.Pressed then
		return "Press"
	elseif p == ControlState.SelectedPressed then
		return "Press"
	elseif p == ControlState.Hover then
		return "Hover"
	end

	return "Idle"
end

function stateLayerModeToTokenNamespace(p)
	if p == StateLayerMode.Default then
		return ColorNamespace.Color
	elseif p == StateLayerMode.Inverse then
		return ColorNamespace.Inverse
	elseif p == StateLayerMode.Light then
		return ColorNamespace.LightMode
	elseif p == StateLayerMode.Dark then
		return ColorNamespace.DarkMode
	end

	return ColorNamespace.Color
end

local function getStateLayerStyle(dict, p, p2)
	local key = stateLayerModeToTokenNamespace(p)
	local key2 = guiStateToStateLayer(p2)

	return dict[key].State[key2]
end

return getStateLayerStyle