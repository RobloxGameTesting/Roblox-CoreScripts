local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View

local useCallback = React.useCallback
local useMemo = React.useMemo
local useSignalState = SignalsReact.useSignalState

local OverlayDisplay = MomentsCommon.Components.OverlayDisplay
local StickerOverlay = MomentsCommon.Components.StickerOverlay

local CreationFlowState = require(MomentsCreation.Enums.CreationFlowState)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local MomentsTypes = require(parent.MomentsTypes)

local function StickerOverlayLayer(props)
	local controller = props.controller

	local signalState = useSignalState(controller.getStep)
	local itemSize = useSignalState(props.ctx.getItemSize)
	local signalState2 = useSignalState(controller.getComposedEdits)
	local stickerOverlays = signalState2.stickerOverlays

	local computed = useMemo(function()
		return Signals.createComputed(function(p)
			local activeSession = controller.getActiveSession(p)
			return if activeSession ~= nil then activeSession.getDraft(p) else nil
		end)
	end, { controller })
	local signalState3 = useSignalState(computed)

	local isStickerOverlay = signalState == CreationFlowState.StickerOverlay
	local v = signalState3 and signalState3[1]

	local callback = useCallback(function()
		controller.beginTool("sticker")
	end, { controller })

	local callback2 = useCallback(function(p)
		controller.updateCommittedEdit("sticker", p)
	end, { controller })

	if isStickerOverlay then
		return React.createElement(View, {
			stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
			tag = "size-full bg-over-media-0",
			ZIndex = props.zIndex or 1,
		}, {
			ImageOverlay = if v ~= nil and v.stickerURI ~= nil
				then React.createElement(StickerOverlay, {
					overlayEdit = Dash.joinDeep(v, {
						position = UDim2.fromScale(0.5, 0.5),
						rotation = 0,
					}),
				})
				else nil,
		})
	end

	if stickerOverlays == nil or #stickerOverlays == 0 then
		return nil
	end

	local isPreview = signalState == CreationFlowState.Preview

	return React.createElement(OverlayDisplay, {
		draggable = isPreview,
		editable = false,
		itemResolution = nil,
		itemSize = itemSize,
		scaleType = Enum.ScaleType.Crop,
		onOverlayActivated = if isPreview then callback else nil,
		onOverlayDragEnd = if isPreview then callback2 else nil,
		overlayEdits = stickerOverlays,
		overlayComponent = StickerOverlay,
		zIndex = props.zIndex,
	})
end

return StickerOverlayLayer