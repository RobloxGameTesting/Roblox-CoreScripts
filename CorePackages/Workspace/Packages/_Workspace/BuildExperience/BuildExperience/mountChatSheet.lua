local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagBuildExperienceInGameShell = SharedFlags.FFlagBuildExperienceInGameShell
local FFlagBuildExperienceInstanceSelection = SharedFlags.FFlagBuildExperienceInstanceSelection
local v = FFlagBuildExperienceInstanceSelection and FFlagBuildExperienceInGameShell
local isImageAttachmentSupported
if SharedFlags.FFlagBuildExperienceInGameCaptureToChat then
	isImageAttachmentSupported = require(BuildExperience.utils.isImageAttachmentSupported)
end

local imageAttachmentSupported = SharedFlags.FFlagBuildExperienceInGameCaptureToChat and isImageAttachmentSupported()
local FFlagBuildExperienceInGameShellComposer = SharedFlags.FFlagBuildExperienceInGameShellComposer
local FFlagBuildExperienceLibraryAppTheme = SharedFlags.FFlagBuildExperienceLibraryAppTheme
local Display = if FFlagBuildExperienceInGameShell then require(parent.Display) else nil
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local RoactUtils = require(parent.RoactUtils)
local SignalsReact = if FFlagBuildExperienceInGameShell then require(parent.SignalsReact) else nil

local BuildExperienceCompositionStyleSheet = require(BuildExperience.Components.BuildExperienceCompositionStyleSheet)
local BuildPillMenuPortal = require(BuildExperience.Components.BuildPillMenu.BuildPillMenuPortal)
local BuildModeLaunch = require(parent.BuildExperiencePlaytestLaunch.BuildModeLaunch)
local ChatSheet = require(BuildExperience.Components.ChatSheet.ChatSheet)

local InGameBuildShell =
	if FFlagBuildExperienceInGameShell then require(BuildExperience.Components.ChatSheet.InGameBuildShell) else nil

local InstanceSelectionProtocol =
	if v then require(BuildExperience.Components.ChatSheet.InstanceSelectionProtocol) else nil

local LibraryTypes = if v then require(BuildExperience.Components.Library.LibraryTypes) else nil

local clientDataModelCollector = if v then require(BuildExperience.Chat.clientDataModelCollector) else nil

local useCaptureToChat = require(BuildExperience.Components.ChatSheet.useCaptureToChat)

local GetAssistantBuildStore =
	if FFlagBuildExperienceInGameShell then require(BuildExperience.Stores.GetAssistantBuildStore) else nil

local GetPlayButtonStore = require(BuildExperience.Stores.GetPlayButtonStore)
local LibraryThemeProvider = require(BuildExperience.Components.Library.LibraryThemeProvider)
local teamCreateUtils = require(parent.BuildExperiencePlaytestLaunch.teamCreateUtils)
local trackBuildOpenSafetyService = require(BuildExperience.utils.trackBuildOpenSafetyService)
local FFlagReportBuildUIVisibility = require(BuildExperience.Flags.FFlagReportBuildUIVisibility)
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)
local isDictationSupported = require(BuildExperience.utils.isDictationSupported)
local FFlagBuildExperiencePlaytestAppTheme = require(BuildExperience.Flags.FFlagBuildExperiencePlaytestAppTheme)
local clientLogsCollector = require(BuildExperience.Chat.clientLogsCollector)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local PromptQueueUiTypes = require(BuildExperience.PromptQueue.PromptQueueUiTypes)
local LocalizationProvider = Localization.LocalizationProvider

local AppInteractionFeedbackProvider = require(parent.RobloxAppInteractionFeedbackConfig).AppInteractionFeedbackProvider

local function createAppLocalization(robloxLocaleId: string) -- 1 equivalent call inferred from this helper
	return require(parent.InExperienceLocales).Localization.new(robloxLocaleId)
end

local defineFastInt = game:DefineFastInt("FIntInGameBuildChatSheetSnapPoint", 50)

local list = { defineFastInt / 100 }

local list2 = { defineFastInt / 100, 1 }

local function beginInstanceSelection(flag: boolean?, flag2: boolean?) -- 2 equivalent calls inferred from this helper
	return InstanceSelectionProtocol.beginSelection(function(data)
		if data.status ~= "selected" or data.path == nil or data.className == nil then
			if flag2 == true then
				GetPlayButtonStore().setIsActive(true)
			end
			return
		end

		local instancePath = clientDataModelCollector.resolveInstancePath(data.path, data.className)
		if instancePath == nil then
			if flag2 == true then
				GetPlayButtonStore().setIsActive(true)
			end
			return
		end
		local playButtonStore = GetPlayButtonStore()
		playButtonStore.setPendingResourceAttachment(LibraryTypes.toResourceAttachment({
			path = instancePath,
			displayName = data.displayName or instancePath,
			className = data.className,
		}))
		if flag ~= false then
			playButtonStore.setIsActive(true)
		end
	end)
end

local function ComposerPreviewShell(data)
	local playButtonStore = GetPlayButtonStore()
	local draftText = SignalsReact.useSignalState(playButtonStore.getComposerDraftText)
	local signalState = SignalsReact.useSignalState(playButtonStore.getComposerAttachmentCount)
	local signalState2 = SignalsReact.useSignalState(playButtonStore.getPromptQueue)
	local onEditQueued = data.onEditQueued
	local clone = React.useMemo(function()
		if signalState2 == nil then
			return nil
		end
		local clone = table.clone(signalState2)
		local onEdit = signalState2.onEdit
		if onEdit ~= nil and onEditQueued ~= nil then
			function clone.onEdit(p: string)
				onEdit(p)
				onEditQueued()
			end
		end
		return clone
	end, { signalState2, onEditQueued })
	local localization = Localization.Hooks.useLocalization({
		attachmentCount = if signalState == 1
			then LocalizationStrings.CHAT_COMPOSER_ATTACHMENT_COUNT_SINGULAR
			else { LocalizationStrings.CHAT_COMPOSER_ATTACHMENT_COUNT, count = signalState },
		placeholder = LocalizationStrings.CHAT_COMPOSER_PLACEHOLDER,
	})
	return data.renderShell(if data.isLibraryMode then nil else {
		draftText = draftText,
		attachmentCount = signalState,
		attachmentCountText = localization.attachmentCount,
		placeholder = localization.placeholder,
		promptQueue = clone,
	})
end

local function ConnectedChatSheet(props)
	local playButtonStore = GetPlayButtonStore()
	local isOpen = playButtonStore.useIsActive()
	local captureToChat
	if imageAttachmentSupported then
		captureToChat = useCaptureToChat(function()
			playButtonStore.setIsActive(true)
		end, props.takeCapture)
	end
	local viewer = teamCreateUtils.isViewer()
	local v2 = {
		universeId = game.GameId,
		placeId = game.PlaceId,
		isNewGameTarget = false,
	}
	local resumeTarget = playButtonStore.useResumeTarget()
	local sessionId = if resumeTarget then resumeTarget.sessionId else nil
	if viewer and resumeTarget == nil then
		sessionId = BuildModeLaunch:getChatSessionId(game.PlaceId)
	end

	if FFlagReportBuildUIVisibility then
		trackBuildOpenSafetyService(isOpen)
	end

	local onClose = React.useCallback(function()
		playButtonStore.setIsActive(false)
		if FFlagBuildExperienceComposerDictation then
			playButtonStore.setIsDictationRequested(false)
		end
	end, { playButtonStore })

	local v3 = false
	local fn
	local onComposerSelectionActivated
	local onComposerSelectionActivated2
	if FFlagBuildExperienceInGameShellComposer then
		local state, setState = React.useState(false)
		React.useEffect(function()
			if not isOpen then
				setState(false)
			end
		end, { isOpen })
		v3 = state
		fn = function()
			setState(true)
			playButtonStore.setIsActive(true)
		end
		if v and not viewer then
			onComposerSelectionActivated = function()
				playButtonStore.setIsActive(false)
				if not beginInstanceSelection(true, true) then -- inferred equivalent call
					playButtonStore.setIsActive(true)
				end
			end
			onComposerSelectionActivated2 = function()
				beginInstanceSelection(false, false) -- inferred equivalent call
			end
		end
	end

	local onComposerDictationActivated
	if
		FFlagBuildExperienceComposerDictation
		and FFlagBuildExperienceInGameShellComposer
		and not viewer
		and isDictationSupported()
	then
		onComposerDictationActivated = function()
			playButtonStore.setIsDictationRequested(true)
			playButtonStore.setIsActive(true)
		end
	end

	local chatSheet = React.createElement(
		if viewer then require(BuildExperience.Components.Library.LibraryChatSheet) else ChatSheet,
		{
			isOpen = isOpen,
			onClose = onClose,
			snapPoints = if viewer then list else list2,
			defaultSnapPointIndex = 1,
			topBarPillMenuTarget = if isOpen and not viewer then v2 else nil,
			universeId = if resumeTarget then resumeTarget.universeId else nil,
			placeId = if resumeTarget then resumeTarget.placeId else nil,
			sessionId = sessionId,
			captureToAttach = if captureToChat ~= nil then captureToChat.captureToAttach else nil,
			onCaptureAttached = if captureToChat ~= nil then captureToChat.onCaptureAttached else nil,
			onComposerTextChanged =
				if FFlagBuildExperienceInGameShellComposer then playButtonStore.setComposerDraftText else nil,
			onComposerAttachmentCountChanged =
				if FFlagBuildExperienceInGameShellComposer then playButtonStore.setComposerAttachmentCount else nil,

			onPromptQueueChanged =
				if FFlagBuildExperienceInGameShellComposer then playButtonStore.setPromptQueue else nil,
			autoFocusComposer = if FFlagBuildExperienceInGameShellComposer then v3 else nil,
			onComposerSelectionActivated = onComposerSelectionActivated,
			onComposerCaptureActivated = if FFlagBuildExperienceInGameShellComposer and captureToChat ~= nil and not viewer
				then captureToChat.onAutoAttachCaptureActivated
				else nil,
		}
	)

	if not FFlagBuildExperienceInGameShell then
		return chatSheet
	end

	local assistantBuildStore = GetAssistantBuildStore()
	local displayStore = Display.GetDisplayStore(false)
	local isVisible = SignalsReact.useSignalState(assistantBuildStore.getIsOverlayVisible)
	local onInsetsChanged = React.useCallback(function(left: number, right: number, bottom: number)
		displayStore.setGuiInset(function(p)
			return {
				left = left,
				top = p.top,
				right = right,
				bottom = bottom,
			}
		end)
	end, { displayStore })

	local function renderShell(composer)
		return React.createElement(InGameBuildShell, {
			composer = composer,
			isVisible = isVisible,
			isLibraryMode = viewer,
			keepToolbarDark = if FFlagBuildExperienceLibraryAppTheme and viewer or FFlagBuildExperiencePlaytestAppTheme and not viewer
				then true
				else nil,

			onActivated = function()
				playButtonStore.setIsActive(true)
			end,
			onComposerActivated = fn,
			onComposerCaptureActivated = if FFlagBuildExperienceInGameShellComposer and captureToChat ~= nil
				then captureToChat.onAutoAttachCaptureActivated
				else nil,

			onComposerSelectionActivated = onComposerSelectionActivated2,
			onComposerDictationActivated = onComposerDictationActivated,
			onCaptureActivated = if captureToChat ~= nil then captureToChat.onCaptureActivated else nil,
			onInsetsChanged = onInsetsChanged,
			onSelectionActivated = if v and not viewer then beginInstanceSelection else nil,
		})
	end

	return React.createElement(React.Fragment, nil, {
		ChatSheet = chatSheet,
		Shell = if FFlagBuildExperienceInGameShellComposer
			then React.createElement(ComposerPreviewShell, {
				isLibraryMode = viewer,
				onEditQueued = fn,
				renderShell = renderShell,
			})
			else renderShell(nil),
	})
end

local lazyComponent = RoactUtils.Components.createLazyComponent(function()
	return ConnectedChatSheet
end)

local function mountChatSheet(props)
	clientLogsCollector.startServerLogCollection()

	local buildExperienceChatSheet = Instance.new("ScreenGui")
	buildExperienceChatSheet.Name = "BuildExperienceChatSheet"
	buildExperienceChatSheet.IgnoreGuiInset = true
	buildExperienceChatSheet.ResetOnSpawn = false
	if FFlagBuildExperienceInGameShell then
		buildExperienceChatSheet.ClipToDeviceSafeArea = false
		buildExperienceChatSheet.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
		buildExperienceChatSheet.ScreenInsets = Enum.ScreenInsets.None
	end
	buildExperienceChatSheet.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	buildExperienceChatSheet.Parent = CoreGui
	buildExperienceChatSheet.DisplayOrder = 9

	local root = ReactRoblox.createRoot(buildExperienceChatSheet)
	local appLocalization = createAppLocalization(LocalizationService.RobloxLocaleId) -- inferred equivalent call
	local children = {
		CompositionStyleSheet = React.createElement(BuildExperienceCompositionStyleSheet),
		Sheet = React.createElement(lazyComponent, props),
	}

	local foundationProvider
	if teamCreateUtils.isViewer() or FFlagBuildExperiencePlaytestAppTheme then
		foundationProvider = React.createElement(LibraryThemeProvider, { displayOrder = 9 }, children)
	else
		foundationProvider = React.createElement(Foundation.FoundationProvider, {
			colorMode = Foundation.Enums.ColorMode.Dark,
			overlayGui = { DisplayOrder = 9 },
		}, children)
	end
	local chatSheet = React.createElement(AppInteractionFeedbackProvider, nil, {
		FoundationProvider = foundationProvider,
	})

	root:render(React.createElement(LocalizationProvider, { localization = appLocalization }, {
		ChatSheet = chatSheet,
	}))

	return root
end

return mountChatSheet