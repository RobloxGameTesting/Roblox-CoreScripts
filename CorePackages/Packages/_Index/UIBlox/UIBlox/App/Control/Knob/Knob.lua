local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local Cryo = require(parent5.Cryo)

local BaseKnob = require(parent.BaseKnob)
local ControlState = require(parent4.Core.Control.Enum.ControlState)
local Colors = require(parent3.Style.Colors)

local colorMaps = {
	contextual = {
		[ControlState.Default] = {
			Color = Colors.White,
			Transparency = 0,
		},
		[ControlState.Hover] = {
			Color = Colors.White,
			Transparency = 0,
		},
		[ControlState.Pressed] = {
			Color = Colors.Green,
			Transparency = 0,
		},
		[ControlState.Disabled] = {
			Color = Colors.Pumice,
			Transparency = 0,
		},
		[ControlState.Selected] = {
			Color = Colors.White,
			Transparency = 0,
		},
		[ControlState.SelectedPressed] = {
			Color = Colors.White,
			Transparency = 0,
		},
	},
	system = {
		[ControlState.Default] = {
			Color = Colors.White,
			Transparency = 0,
		},
		[ControlState.Hover] = {
			Color = Colors.White,
			Transparency = 0,
		},
		[ControlState.Pressed] = {
			Color = Colors.Pumice,
			Transparency = 0,
		},
		[ControlState.Disabled] = {
			Color = Colors.Pumice,
			Transparency = 0,
		},
		[ControlState.Selected] = {
			Color = Colors.White,
			Transparency = 0,
		},
		[ControlState.SelectedPressed] = {
			Color = Colors.White,
			Transparency = 0,
		},
	},
}

local function buildKnob(key) -- 2 equivalent calls inferred from this helper
	return Roact.forwardRef(function(p, forwardedRef)
		local colorMap = colorMaps[key]
		local joined = Cryo.Dictionary.join({}, p, {
			colorMap = colorMap,
			forwardedRef = forwardedRef,
		})
		return Roact.createElement(BaseKnob, joined)
	end)
end

return {
	ContextualKnob = buildKnob("contextual"), -- inferred equivalent call
	SystemKnob = buildKnob("system"), -- inferred equivalent call
}