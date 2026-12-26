local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local React = require(parent.React)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local GetPlayButtonStore = require(BuildExperience.Stores.GetPlayButtonStore)

local ModelPickerTypes = require(BuildExperience.Components.ModelPicker.ModelPickerTypes)
local PromptQueueUiTypes = require(BuildExperience.PromptQueue.PromptQueueUiTypes)
local createComposerDictationTelemetry = require(BuildExperience.Components.Chat.createComposerDictationTelemetry)

local function createLibraryStore()
	local signal, setIsOpen = Signals.createSignal(false)
	local signal2, setWorldViewportRect = Signals.createSignal(nil)
	local signal3, setWorldChatTop = Signals.createSignal(nil)
	local signal4, setWorldChatLeft = Signals.createSignal(nil)
	local signal5, setWorldCutoutTransitioning = Signals.createSignal(false)
	local signal6, setWorldCameraSettling = Signals.createSignal(false)
	local currentWorldItemResolver

	local signal7, fn = Signals.createSignal(nil)

	local signal8, fn2 = Signals.createSignal(nil)

	local signal9, setChatComposerState = Signals.createSignal(nil)

	local signal10, fn3 = Signals.createSignal(nil)

	local signal11, fn4 = Signals.createSignal(nil)
	local token = 0

	local function useIsOpen()
		return SignalsReact.useSignalState(signal)
	end

	local function requestFocus(position: Vector3, radius: number, model)
		token += 1
		fn({
			token = token,
			position = position,
			radius = radius,
			model = model,
			isInWorld = if signal(false) then nil else true,
		})
	end

	local function requestAddAllToChat(resources, replacePaths, focusComposer: boolean?) -- 1 equivalent call inferred from this helper
		if #resources == 0 then
			return
		end
		token += 1
		local v = {
			token = token,
			action = "Add",
			resources = resources,
			replacePaths = replacePaths,
			focusComposer = focusComposer,
		}
		fn2(v)
	end

	local function requestRemoveAllFromChat(resources)
		if #resources == 0 then
			return
		end
		token += 1
		local v = {
			token = token,
			action = "Remove",
			resources = resources,
			replacePaths = {},
		}
		fn2(v)
	end

	local function requestAddToChat(p, p2: string?, focusComposer: boolean?)
		requestAddAllToChat({ p }, if p2 ~= nil then { p2 } else {}, focusComposer) -- inferred equivalent call
	end

	local function requestRemoveFromChat(p)
		requestRemoveAllFromChat({ p })
	end

	return {
		getIsOpen = signal,
		getIsChatOpen = GetPlayButtonStore(false).getIsActive,
		useIsOpen = useIsOpen,
		setIsOpen = setIsOpen,
		getFocusRequest = signal7,
		requestFocus = requestFocus,
		clearFocus = function()
			fn(nil)
		end,
		getWorldViewportRect = signal2,
		setWorldViewportRect = setWorldViewportRect,
		getWorldChatTop = signal3,
		setWorldChatTop = setWorldChatTop,
		getWorldChatLeft = signal4,
		setWorldChatLeft = setWorldChatLeft,
		getWorldCutoutTransitioning = signal5,
		setWorldCutoutTransitioning = setWorldCutoutTransitioning,
		getWorldCameraSettling = signal6,
		setWorldCameraSettling = setWorldCameraSettling,
		isWorldItem = function(world)
			return currentWorldItemResolver ~= nil and currentWorldItemResolver(world)
		end,
		setWorldItemResolver = function(worldItemResolver)
			currentWorldItemResolver = worldItemResolver
		end,
		getChatResourceRequest = signal8,
		consumeChatResourceRequest = function(token)
			local result = signal8(false)
			if result ~= nil and result.token == token then
				fn2(nil)
			end
		end,
		requestAddToChat = requestAddToChat,
		requestRemoveFromChat = requestRemoveFromChat,
		requestAddAllToChat = requestAddAllToChat,
		requestRemoveAllFromChat = requestRemoveAllFromChat,
		getChatComposerState = signal9,
		setChatComposerState = setChatComposerState,
		getPromptFailure = signal10,
		reportPromptFailure = function(errorCode: number?)
			token += 1
			fn3({ token = token, errorCode = errorCode })
		end,
		getChipEvent = signal11,
		reportChipEvent = function(kind: string, uris)
			token += 1
			fn4({ token = token, kind = kind, uris = uris })
		end,
	}
end

return createLibraryStore