local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local Localization = require(parent.Localization)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local ChatCaptureGalleryView = require(script.Parent.ChatCaptureGalleryView)
local ChatCaptureToolbarIllustration = require(script.Parent.ChatCaptureToolbarIllustration)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local FFlagBuildExperienceChatCaptureGalleryEmptyEducationEnabled = require(BuildExperience.Flags.FFlagBuildExperienceChatCaptureGalleryEmptyEducationEnabled)

local Display = if FFlagBuildExperienceChatCaptureGalleryEmptyEducationEnabled then require(parent.Display) else nil

local useLocalization = Localization.Hooks.useLocalization

local function cloneCaptures(initialCaptures)
	return table.clone(initialCaptures)
end

local function getToolbarLayout(signalState, signalState2: Vector2): string -- 1 equivalent call inferred from this helper
	if signalState ~= nil and signalState ~= Enum.DisplaySize.Small then
		return "floating"
	end
	return signalState2.X > signalState2.Y and "sideRail" or "bottomBar"
end

local function useChatCaptureGalleryViewModel(data)
	local signalState = SignalsReact.useSignalState(data.captureSource.getCaptures)
	local isFinished = SignalsReact.useSignalState(data.captureSource.getIsFinished)
	local captures = React.useMemo(function()
		local states = {}
		for _, state in signalState do
			if state.CaptureType == Enum.CaptureType.Screenshot then
				table.insert(states, state)
			end
		end
		return states
	end, { signalState })
	local state, setState = React.useState(function()
		return cloneCaptures(data.initialCaptures)
	end)
	local ref = React.useRef(data.isOpen)
	local localization = useLocalization({
		add = LocalizationStrings.CHAT_CAPTURE_GALLERY_ADD,
		empty = LocalizationStrings.CHAT_CAPTURE_GALLERY_EMPTY,
		selectionCount = {
			LocalizationStrings.CHAT_CAPTURE_GALLERY_SELECTION_COUNT,
			SELECTED_COUNT = #state,
			MAX_SELECTIONS = data.maxSelections,
		},
		showMore = LocalizationStrings.CHAT_CAPTURE_GALLERY_SHOW_MORE,
		title = LocalizationStrings.CHAT_CAPTURE_GALLERY_TITLE,
	})

	React.useEffect(function()
		if data.isOpen and not ref.current then
			setState(cloneCaptures(data.initialCaptures))
		end
		ref.current = data.isOpen
	end, { data.isOpen, data.initialCaptures })

	local isSelected = React.useCallback(function(p)
		return table.find(state, p) ~= nil
	end, { state })

	local onCaptureToggled = React.useCallback(function(p)
		setState(function(list)
			local index = table.find(list, p)
			if index ~= nil then
				local clone = table.clone(list)
				table.remove(clone, index)
				return clone
			end
			if #list >= data.maxSelections then
				return list
			end
			local clone = table.clone(list)
			table.insert(clone, p)
			return clone
		end)
	end, { data.maxSelections })

	local onConfirm = React.useCallback(function()
		data.onConfirm(state)
	end, { data.onConfirm, state })

	local education
	if FFlagBuildExperienceChatCaptureGalleryEmptyEducationEnabled then
		local displayStore = Display.GetDisplayStore(false)
		local signalState2 = SignalsReact.useSignalState(displayStore.getDisplaySize)
		local signalState3 = SignalsReact.useSignalState(displayStore.getViewportSize)
		local localization2 = useLocalization({
			description = LocalizationStrings.CHAT_CAPTURE_GALLERY_EMPTY_DESCRIPTION,
			dismiss = LocalizationStrings.CHAT_CAPTURE_GALLERY_EMPTY_DISMISS,
			step1 = LocalizationStrings.CHAT_CAPTURE_GALLERY_HOW_TO_STEP_1,
			step2 = LocalizationStrings.CHAT_CAPTURE_GALLERY_HOW_TO_STEP_2,
			step3 = LocalizationStrings.CHAT_CAPTURE_GALLERY_HOW_TO_STEP_3,
		})
		education = {
			descriptionText = localization2.description,
			dismissText = localization2.dismiss,
			howToSteps = { localization2.step1, localization2.step2, localization2.step3 },
			isShown = isFinished and #captures == 0,
			toolbarLayout = getToolbarLayout(signalState2, signalState3), -- inferred equivalent call
		}
	end

	return {
		addText = localization.add,
		captures = captures,
		education = education,
		emptyText = localization.empty,
		isFinished = isFinished,
		isLoading = #signalState == 0 and not isFinished,
		isOpen = data.isOpen,
		maxSelections = data.maxSelections,
		selectedCount = #state,
		selectionCountText = localization.selectionCount,
		showMoreText = localization.showMore,
		titleText = localization.title,
		isSelected = isSelected,
		onCaptureToggled = onCaptureToggled,
		onClose = data.onClose,
		onConfirm = onConfirm,
		onShowMore = data.captureSource.fetchMore,
		shouldProgressivelyLoad = data.shouldProgressivelyLoad,
	}
end

return useChatCaptureGalleryViewModel