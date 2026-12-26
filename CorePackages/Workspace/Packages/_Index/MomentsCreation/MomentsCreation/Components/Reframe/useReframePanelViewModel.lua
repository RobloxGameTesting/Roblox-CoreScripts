local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local DialogType = require(MomentsCreation.Enums.DialogType)
local ReframePanelView = require(MomentsCreation.Components.Reframe.ReframePanelView)
local createReframeSession = require(MomentsCreation.Reframe.createReframeSession)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local reframeModes = require(MomentsCreation.Reframe.reframeModes)
local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)

local useCallback = React.useCallback
local useMemo = React.useMemo
local useSignalState = SignalsReact.useSignalState

local byId = {
	original = "ReframeModeOriginal",
	follow = "ReframeModeFollow",
	front = "ReframeModeFront",
	above = "ReframeModeAbove",
	orbit = "ReframeModeOrbit",
	drone = "ReframeModeDrone",
	action = "ReframeModeAction",
}

local function useReframePanelViewModel(data)
	local creationFlowStrings = useCreationFlowStrings()
	local playback = data.preview.playback

	local computed = useMemo(function()
		return Signals.createComputed(function(p)
			local activeSession = data.getActiveSession(p)
			return if activeSession ~= nil then activeSession.getDraft(p) else nil
		end)
	end, { data })
	local signalState = useSignalState(computed) or reframeModes.DEFAULT_DRAFT

	local signalState2 = useSignalState(playback.getDuration)
	local signalState3 = if signalState2 > 0 then signalState2 else nil

	local callback = useCallback(function(callback)
		local activeSession = data.getActiveSession(false)
		if activeSession == nil then
			return
		end
		activeSession.update(callback(activeSession.getDraft(false) or reframeModes.DEFAULT_DRAFT))
	end, { data })

	local onCropSelected = useCallback(function(crop: string)
		if table.find(reframeModes.CROPS, crop) == nil then
			return
		end
		callback(function(data)
			return {
				crop = crop,
				mode = data.mode,
				distance = data.distance,
				reverse = data.reverse,
			}
		end)
	end, { callback })

	local onModeSelected = useCallback(function(p: string)
		callback(function(p2)
			return reframeModes.withMode(p2, p)
		end)
	end, { callback })

	local onDistanceChanged = useCallback(function(distance: number)
		callback(function(data)
			return {
				crop = data.crop,
				mode = data.mode,
				distance = math.clamp(distance, 0, 1),
				reverse = data.reverse,
			}
		end)
	end, { callback })

	local onReverseChanged = useCallback(function(reverse: boolean)
		callback(function(data)
			return {
				crop = data.crop,
				mode = data.mode,
				distance = data.distance,
				reverse = reverse,
			}
		end)
	end, { callback })

	local onReset = useCallback(function()
		callback(reframeModes.withReset)
	end, { callback })

	local onBack = useCallback(function()
		local activeSession = data.getActiveSession(false)

		if
			activeSession == nil
			or reframeModes.framesTheSame(activeSession.getDraft(false), activeSession.getBaseline())
		then
			data.discardActiveTool()
			return
		end
		data.showModal({
			modalType = DialogType.ReframeDiscard,
			modalProps = {
				onConfirm = function()
					data.dismissModal()
					data.discardActiveTool()
				end,
				onCancel = data.dismissModal,
			},
		})
	end, { data })

	local onSave = useCallback(function()
		local activeSession = data.getActiveSession(false)
		if activeSession ~= nil and activeSession.getDraft(false) == nil then
			activeSession.update(reframeModes.DEFAULT_DRAFT)
		end
		data.commitActiveTool()
	end, { data })

	local crops = {}
	for _, crop in reframeModes.CROPS do
		table.insert(crops, { id = crop, label = crop })
	end

	local modes = {}
	for _, mode in reframeModes.MODES do
		local mode2 = {
			id = mode.id,
			label = creationFlowStrings[byId[mode.id]],
			icon = mode.icon,
			isDisabled = if reframeModes.isModeEnabled(mode.id, signalState3) then nil else true,
		}
		table.insert(modes, mode2)
	end

	local adjustments = reframeModes.hasAdjustments(signalState.mode)

	return {
		status = "ready",
		strings = {
			title = creationFlowStrings.ReframeTitle,
			save = creationFlowStrings.GeneralCtaSave,
			cropHeading = creationFlowStrings.ReframeCropHeading,
			cameraHeading = creationFlowStrings.ReframeCameraHeading,
			adjustHeading = creationFlowStrings.ReframeAdjustHeading,
			reset = creationFlowStrings.ReframeReset,
			distance = creationFlowStrings.ReframeDistance,
			distanceClose = creationFlowStrings.ReframeDistanceClose,
			distanceFar = creationFlowStrings.ReframeDistanceFar,
			reverseDirection = creationFlowStrings.ReframeReverseDirection,
		},
		crops = crops,
		selectedCrop = signalState.crop,
		onCropSelected = onCropSelected,
		modes = modes,
		selectedMode = signalState.mode,
		onModeSelected = onModeSelected,
		showAdjustments = adjustments,
		showDistance = adjustments,
		distance = signalState.distance,
		onDistanceChanged = onDistanceChanged,
		showReverse = reframeModes.isReversible(signalState.mode),
		isReversed = signalState.reverse,
		onReverseChanged = onReverseChanged,
		showReset = adjustments and reframeModes.isAdjusted(signalState),
		onReset = onReset,
		onBack = onBack,
		onSave = onSave,
	}
end

return useReframePanelViewModel