local Foundation = script:FindFirstAncestor("Foundation")

local ControlState = require(Foundation.Enums.ControlState)
local Tokens = require(Foundation.Providers.Style.Tokens)
local Types = require(Foundation.Components.Types)
local blendColors = require(Foundation.Utility.blendColors)
local getStateLayerStyle = require(Foundation.Components.Interactable.getStateLayerStyle)
local mapBindable = require(Foundation.Utility.mapBindable)

local function getSolidColor(p) -- 1 equivalent call inferred from this helper
	return mapBindable(p, function(p)
		return {
			Color3 = p.Color3,
			Transparency = 0,
		}
	end)
end

local function getStateOverlay(p, p2)
	if p2 ~= ControlState.Hover and p2 ~= ControlState.Pressed and p2 ~= ControlState.SelectedPressed then
		return nil
	end
	local stateLayerStyle = getStateLayerStyle(p, nil, p2)
	if stateLayerStyle.Color3 == nil then
		return nil
	end
	return { Color3 = stateLayerStyle.Color3, Transparency = stateLayerStyle.Transparency or 0 }
end

local function getBlendedSurface(p, stateOverlay) -- 1 equivalent call inferred from this helper
	return mapBindable(p, function(p)
		return blendColors(p, stateOverlay)
	end)
end

local function getIndicatorRing(p, p2, p3: number?, flag: boolean, flag2: boolean, p4)
	if p3 ~= nil and not flag then
		return p2, nil
	end
	local v = p3 ~= nil and flag2
	local v2 = if v then p.Color.Shift.Shift_200 else p2
	local stateOverlay = getStateOverlay(p, p4)
	local v3 = if stateOverlay ~= nil then getBlendedSurface(v2, stateOverlay) else v2 -- inferred equivalent call
	if v then
		return v3, (getSolidColor(p2)) -- inferred equivalent call
	end
	return v3, nil
end

return getIndicatorRing