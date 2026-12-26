local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local MomentsTypes = require(parent.MomentsTypes)

local useSignalState = SignalsReact.useSignalState

local TextOverlayDisplay = require(MomentsCommon.Components.TextOverlayDisplay)

local MediaTypes = require(MomentsCommon.Media.MediaTypes)
local mediaNodeRegistry = require(MomentsCommon.Media.mediaNodeRegistry)

local signal = Signals.createSignal(Enum.ScaleType.Crop)

local function TextOverlayLayer(props)
	local getResolution = props.getResolution
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return getResolution(p)
		end)
	end, { getResolution })

	local itemSize = useSignalState(props.getItemSize)
	local signalState = useSignalState(computed)
	local scaleType = useSignalState(props.getScaleType or signal)

	local itemResolution = signalState
	if signalState == nil then
		itemResolution = itemSize
	end

	return React.createElement(TextOverlayDisplay, {
		itemResolution = itemResolution,
		itemSize = itemSize,
		scaleType = scaleType,
		textOverlayEdits = { props.overlay },
		draggable = false,
		editable = false,
	})
end

local function createTextOverlayNode(data, _)
	local overlay = data.overlay
	assert(overlay ~= nil, "createTextOverlayNode: spec.overlay (a TextOverlayEdit) is required")

	local zIndex = data.zIndex or overlay.zIndex

	local function assets()
		return {}
	end

	local function render(props)
		return React.createElement(TextOverlayLayer, {
			overlay = overlay,
			getItemSize = props.getItemSize,
			getResolution = props.getResolution,
			getScaleType = props.getScaleType,
		})
	end

	return {
		id = data.id,
		kind = "text",
		assets = assets,
		download = function() end,
		usesDecoder = false,
		zIndex = zIndex,
		render = render,
		dispose = function() end,
	}
end

return {
	kind = "text",
	create = createTextOverlayNode,
}