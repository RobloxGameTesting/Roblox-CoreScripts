local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local createBuildLibraryStore = require(BuildExperience.Stores.BuildLibrary.createBuildLibraryStore)
local LibraryTypes = require(BuildExperience.Components.Library.LibraryTypes)
local LibraryDetailView = require(script.Parent.LibraryDetailView)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)

local function useLibraryDetailViewModel(data, p)
	local userInputService = if p ~= nil then p.userInputService else UserInputService
	local guiService = if p ~= nil then p.guiService else GuiService
	local isActive = data.isActive ~= false
	local hasChatActions = data.chatActions ~= nil
	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(0)
	React.useEffect(function()
		if not hasChatActions then
			setState(0)
			return
		end
		local function updateKeyboardTop() -- 1 equivalent call inferred from this helper
			local guiInset = guiService:GetGuiInset()
			setState(
				if userInputService.OnScreenKeyboardVisible then math.max(
					0,
					userInputService.OnScreenKeyboardPosition.Y - guiInset.Y
				) else 0
			)
		end
		updateKeyboardTop() -- inferred equivalent call

		local onScreenKeyboardVisibleChangedConnection = userInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible")
			:Connect(updateKeyboardTop)

		local onScreenKeyboardSizeChangedConnection = userInputService:GetPropertyChangedSignal("OnScreenKeyboardSize")
			:Connect(updateKeyboardTop)

		local onScreenKeyboardPositionChangedConnection = userInputService:GetPropertyChangedSignal("OnScreenKeyboardPosition")
			:Connect(updateKeyboardTop)
		return function()
			onScreenKeyboardVisibleChangedConnection:Disconnect()
			onScreenKeyboardSizeChangedConnection:Disconnect()
			onScreenKeyboardPositionChangedConnection:Disconnect()
		end
	end, { hasChatActions, userInputService, guiService })
	local onPageMetricsChanged = React.useCallback(function(guiObject)
		setState2(guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y)
	end, {})

	local keyboardOverlap
	if not hasChatActions or state <= 0 or state2 <= 0 then
		keyboardOverlap = 0
	else
		keyboardOverlap = math.max(0, state2 - state)
	end

	local localization = useLocalization({
		composerPlaceholder = LocalizationStrings.CHAT_COMPOSER_PLACEHOLDER,
		soundLabel = "Feature.Build.Label.Sounds",
	})
	local chatActions = data.chatActions
	if chatActions ~= nil and (chatActions.placeholder == nil or chatActions.placeholder == "") then
		chatActions = table.clone(chatActions)
		chatActions.placeholder = localization.composerPlaceholder
	end
	local callback = React.useCallback(function(p)
		return data.library.getItem(p, data.itemId)
	end, { data.library, data.itemId })
	local signalState = SignalsReact.useSignalState(callback)
	local signalState2 = if data.isReady then signalState else nil

	local ref = if FFlagBuildChatAttachmentTelemetry then React.useRef(nil) else nil

	React.useEffect(function()
		local resourceActions = data.resourceActions
		if signalState2 == nil or not isActive then
			if FFlagBuildChatAttachmentTelemetry then
				ref.current = nil
			end
			return
		end
		local chatResource = LibraryTypes.toChatResource(signalState2)
		local v

		if FFlagBuildChatAttachmentTelemetry then
			if ref.current == chatResource.path then
				v = resourceActions.onAddResource(chatResource, true) == true
			else
				v = resourceActions.onAddResource(chatResource) == true
			end
			ref.current = if v then chatResource.path else nil
		else
			v = resourceActions.onAddResource(chatResource) == true
		end
		return function()
			if v then
				if FFlagBuildChatAttachmentTelemetry then
					if resourceActions.onRemoveResource(chatResource) == false then
						ref.current = nil
					end
				else
					resourceActions.onRemoveResource(chatResource)
				end
			end
		end
	end, { signalState2 or false, data.resourceActions, data.library, isActive })

	React.useEffect(function()
		if signalState2 == nil or signalState2.model == nil or not isActive then
			return nil
		end
		local destroyingConnection = signalState2.model.Destroying:Connect(data.onBack)
		return function()
			destroyingConnection:Disconnect()
		end
	end, { signalState2 or false, data.onBack, isActive })

	local image = if signalState2 ~= nil and signalState2.kind == "Image" then signalState2.image else nil
	local state3, setState3 = React.useState(nil)
	local onImageLoaded = React.useCallback(function(assetFetchStatus)
		setState3(if assetFetchStatus ~= Enum.AssetFetchStatus.Success then image else nil)
	end, { image or false })

	local soundId = if signalState2 ~= nil and signalState2.kind == "Sound" then signalState2.soundId else nil

	local liveModel
	if signalState2 ~= nil and signalState2.model ~= nil then
		liveModel = {
			id = signalState2.id,
			displayName = signalState2.displayName,
			path = signalState2.path,
			className = signalState2.className,
			model = signalState2.model,
		}
	end

	local status = not data.isReady and "Loading"
		or (
			liveModel ~= nil
			or signalState2 ~= nil
				and signalState2.kind == "Image"
				and signalState2.image ~= nil
				and signalState2.image ~= ""
			or signalState2 ~= nil and signalState2.kind == "Sound" and soundId ~= nil and soundId ~= ""
		)
			and "Ready"
		or "Failed"

	return {
		isActive = isActive,
		keyboardOverlap = keyboardOverlap,
		onPageMetricsChanged = onPageMetricsChanged,
		liveModel = liveModel,
		image = image,
		imageLoadFailed = image ~= nil and state3 == image,
		onImageLoaded = onImageLoaded,
		soundId = soundId,
		modelName = if signalState2 ~= nil then signalState2.displayName else nil,
		description = if signalState2 ~= nil then signalState2.description else nil,
		status = status,
		unavailableText = data.unavailableText,
		soundLabel = localization.soundLabel,
		chatActions = chatActions,
	}
end

return useLibraryDetailViewModel