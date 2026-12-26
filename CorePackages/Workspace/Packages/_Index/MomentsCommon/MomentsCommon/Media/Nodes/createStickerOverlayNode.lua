local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local MomentsTypes = require(parent.MomentsTypes)

local useSignalState = SignalsReact.useSignalState

local StickerOverlay = require(MomentsCommon.Components.StickerOverlay)
local OverlayDisplay = require(MomentsCommon.Components.OverlayDisplay)

local MediaTypes = require(MomentsCommon.Media.MediaTypes)
local mediaNodeRegistry = require(MomentsCommon.Media.mediaNodeRegistry)
local overlayScale = require(MomentsCommon.Media.overlayScale)

local GetFFlagMomentsStickerOverlayMediaRect = require(MomentsCommon.Flags.GetFFlagMomentsStickerOverlayMediaRect)

local signal = Signals.createSignal(Enum.ScaleType.Crop)

local function StickerOverlayLayer(props)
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

	return React.createElement(OverlayDisplay, {
		overlayComponent = StickerOverlay,
		itemResolution = itemResolution,
		itemSize = itemSize,
		scaleType = scaleType,
		overlayEdits = { props.overlay },
		draggable = false,
		editable = false,
	})
end

local function LegacyStickerOverlayLayer(props)
	local signalState = useSignalState(props.getItemSize)
	local additionalScale = overlayScale(1, signalState.X)

	return React.createElement(StickerOverlay, {
		additionalScale = additionalScale,
		draggable = false,
		editable = false,
		overlayEdit = props.overlay,
	})
end

local function createStickerOverlayNode(data, _)
	local overlay = data.overlay
	assert(overlay ~= nil, "createStickerOverlayNode: spec.overlay (a StickerOverlayEdit) is required")

	local zIndex = data.zIndex or overlay.zIndex

	local function assets()
		return {}
	end

	local function render(props)
		if not GetFFlagMomentsStickerOverlayMediaRect() then
			return React.createElement(LegacyStickerOverlayLayer, {
				overlay = overlay,
				getItemSize = props.getItemSize,
			})
		end

		return React.createElement(StickerOverlayLayer, {
			overlay = overlay,
			getItemSize = props.getItemSize,
			getResolution = props.getResolution,
			getScaleType = props.getScaleType,
		})
	end

	return {
		id = data.id,
		kind = "sticker",
		assets = assets,
		download = function() end,
		usesDecoder = false,
		zIndex = zIndex,
		render = render,
		dispose = function() end,
	}
end

return {
	kind = "sticker",
	create = createStickerOverlayNode,
}