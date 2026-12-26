local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local LocalizationService = game:GetService("LocalizationService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local LinkingProtocol = require(parent.LinkingProtocol)
local DeepLinkSource = LinkingProtocol.Enums.DeepLinkSource
local default = LinkingProtocol.LinkingProtocol.default
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local ReactRoblox = require(parent.ReactRoblox)
local RoactNavigation = require(parent.RoactNavigation)
local SignalsReact = require(parent.SignalsReact)
local Signals = require(parent.Signals)
local RobloxAppLocales = require(parent.RobloxAppLocales)

local BuildExperienceCompositionStyleSheet = require(BuildExperience.Components.BuildExperienceCompositionStyleSheet)
local LibraryThemeProvider = require(BuildExperience.Components.Library.LibraryThemeProvider)
local LibraryLeavingOverlay = require(BuildExperience.Components.Library.LibraryLeavingOverlay)
local LibraryDetailContainer = require(BuildExperience.Components.Library.LibraryDetail.LibraryDetailContainer)
local LibraryExperienceView = require(BuildExperience.Components.Library.LibraryExperienceView)
local LibraryNavigator = require(BuildExperience.Components.Library.LibraryNavigator)

local useLibraryWorldCutoutViewModel = require(BuildExperience.Components.Library.LibraryWorldCutout.useLibraryWorldCutoutViewModel)
local getAndroidBackSignal = require(BuildExperience.utils.getAndroidBackSignal)
local bindLibraryBackInput = require(BuildExperience.utils.bindLibraryBackInput)
local leaveExperience = require(BuildExperience.utils.leaveExperience)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local LibraryCategories = require(BuildExperience.Components.Library.LibraryCategories)
local createBuildLibraryStore = require(BuildExperience.Stores.BuildLibrary.createBuildLibraryStore)
local useLibraryStrings = require(BuildExperience.Components.Library.useLibraryStrings)
local GetLibraryStore = require(BuildExperience.Stores.GetLibraryStore)
local createLibraryStore = require(BuildExperience.Stores.GetLibraryStore.createLibraryStore)
local GetPlayButtonStore = require(BuildExperience.Stores.GetPlayButtonStore)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local createViewerWorldPicker = require(BuildExperience.createViewerWorldPicker)
local getDefaultWorldFocus = require(BuildExperience.Components.Library.LibraryWorldCutout.getDefaultWorldFocus)
local getModelBox = require(BuildExperience.Components.Library.LibraryWorldCutout.getModelBox)
local FIntBuildExperienceLibrarySelectAllMax = require(BuildExperience.Flags.FIntBuildExperienceLibrarySelectAllMax)
local getLibraryMatches = require(BuildExperience.Components.Library.getLibraryMatches)
local LocalizationProvider = Localization.LocalizationProvider
local localization = RobloxAppLocales.Localization
local LibraryTypes = require(BuildExperience.Components.Library.LibraryTypes)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildExperienceLibrary = require(parent.SharedFlags).FFlagBuildExperienceLibrary
local FFlagBuildExperienceWorldJoystick = require(parent.SharedFlags).FFlagBuildExperienceWorldJoystick
local FFlagBuildExperienceEventContextTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceEventContextTelemetry)
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)
local FFlagBuildExperiencePromptQueue = require(BuildExperience.Flags.FFlagBuildExperiencePromptQueue)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local createComposerDictationTelemetry = require(BuildExperience.Components.Chat.createComposerDictationTelemetry)
local useDictationTelemetryGranularity = require(BuildExperience.Components.Chat.useDictationTelemetryGranularity)

local buildLibraryFocusHighlightsByPath = {}
local currentRoot

local function requestModelFocus(instance, libraryStore) -- 4 equivalent calls inferred from this helper
	local cframe, size = instance:GetBoundingBox()
	libraryStore.requestFocus(cframe.Position, size.Magnitude / 2, instance)
end

local function outlineModel(path: string, adornee)
	local buildLibraryFocusHighlight = buildLibraryFocusHighlightsByPath[path]
	if buildLibraryFocusHighlight ~= nil then
		buildLibraryFocusHighlight:Destroy()
	end
	local buildLibraryFocusHighlight2 = Instance.new("Highlight")
	buildLibraryFocusHighlight2.Name = "BuildLibraryFocusHighlight"
	buildLibraryFocusHighlight2.DepthMode = Enum.HighlightDepthMode.Occluded
	buildLibraryFocusHighlight2.OutlineColor = Color3.fromRGB(0, 200, 255)
	buildLibraryFocusHighlight2.FillColor = Color3.fromRGB(0, 170, 255)
	buildLibraryFocusHighlight2.FillTransparency = 0.75
	buildLibraryFocusHighlight2.Adornee = adornee
	buildLibraryFocusHighlight2.Parent = CoreGui
	buildLibraryFocusHighlightsByPath[path] = buildLibraryFocusHighlight2
end

local function removeOutline(path: string) -- 1 equivalent call inferred from this helper
	local buildLibraryFocusHighlight = buildLibraryFocusHighlightsByPath[path]
	if buildLibraryFocusHighlight ~= nil then
		buildLibraryFocusHighlight:Destroy()
		buildLibraryFocusHighlightsByPath[path] = nil
	end
end

local function clearOutlines() -- 4 equivalent calls inferred from this helper
	for _, buildLibraryFocusHighlight in buildLibraryFocusHighlightsByPath do
		buildLibraryFocusHighlight:Destroy()
	end
	table.clear(buildLibraryFocusHighlightsByPath)
end

local function requestModelsFocus(models, libraryStore)
	local v
	local v2
	for _, model in models do
		local modelBox = getModelBox(model)
		if modelBox ~= nil then
			v = if v == nil then modelBox.minimum else v:Min(modelBox.minimum)
			v2 = if v2 == nil then modelBox.maximum else v2:Max(modelBox.maximum)
		end
	end
	if v ~= nil and v2 ~= nil then
		libraryStore.requestFocus((v + v2) / 2, (v2 - v).Magnitude / 2)
	end
end

local function requestWorldFocus(models, libraryStore, Workspace) -- 3 equivalent calls inferred from this helper
	local defaultWorldFocus = getDefaultWorldFocus(models, Workspace)
	if defaultWorldFocus ~= nil then
		libraryStore.requestFocus(defaultWorldFocus.position, defaultWorldFocus.radius)
	end
end

local function limitSelectAll(libraryMatches, libraryStrings)
	local clamped = math.max(1, FIntBuildExperienceLibrarySelectAllMax)
	if clamped >= #libraryMatches then
		return libraryMatches, libraryStrings.selectAll
	end
	local text = string.gsub(libraryStrings.selectFirst, "{count}", tostring(clamped))
	return table.move(libraryMatches, 1, clamped, 1, {}), text
end

local function getWorkspace(dataModel) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return dataModel:GetService("Workspace")
	end)
	return if success and typeof(result) == "Instance" and result:IsA("Workspace") then result else nil
end

local function useLibraryDictationGranularity(dataModel, signalState, sessionId: string?) -- 1 equivalent call inferred from this helper
	if not FFlagBuildExperienceComposerDictation and not FFlagBuildChatAttachmentTelemetry then
		return nil
	end
	return useDictationTelemetryGranularity(
		dataModel.GameId,
		dataModel.PlaceId,
		(if signalState ~= nil then signalState.currentSessionId else nil) or sessionId
	)
end

local function addDictationOptions(state, getDictationTelemetryGranularity) -- 1 equivalent call inferred from this helper
	if FFlagBuildExperienceComposerDictation or FFlagBuildChatAttachmentTelemetry then
		state.dictationSurface = "library_detail"
		state.getDictationTelemetryGranularity = getDictationTelemetryGranularity
	end
end

local function ConnectedLibrary(props)
	local libraryStore = GetLibraryStore()
	local ref = React.useRef(os.clock())
	local ref2 = React.useRef(false)
	local callback = React.useCallback(function()
		return {
			universeId = props.dataModel.GameId,
			placeId = props.dataModel.PlaceId,
			conversationId = props.eventSessionId,
		}
	end, { props.dataModel, props.eventSessionId })

	local ref3 = React.useRef({})
	local function getSelectionPaths(path: string?)
		local paths = {}
		for _, v in ref3.current do
			if v.path ~= path then
				table.insert(paths, v.path)
			end
		end
		return paths
	end
	local function deselect(path: string)
		local current = {}
		for _, v in ref3.current do
			if v.path ~= path then
				table.insert(current, v)
			end
		end
		ref3.current = current
		removeOutline(path) -- inferred equivalent call
	end
	local libraryStrings = useLibraryStrings()
	local isOpen = libraryStore.useIsOpen()
	local signalState = SignalsReact.useSignalState(libraryStore.getChatComposerState)
	local libraryDictationGranularity = useLibraryDictationGranularity(props.dataModel, signalState, props.sessionId) -- inferred equivalent call
	local onAddResource = if signalState ~= nil then signalState.onAddResource else nil
	local onRemoveResourceByPath = if signalState ~= nil then signalState.onRemoveResourceByPath else nil
	local resourceActions = React.useMemo(
		function()
			if onAddResource ~= nil and onRemoveResourceByPath ~= nil then
				return {
					onAddResource = function(p, p2)
						local selectionPaths = getSelectionPaths(p.path)
						for _, selectionPath in selectionPaths do
							deselect(selectionPath)
							onRemoveResourceByPath(selectionPath)
						end
						if FFlagBuildChatAttachmentTelemetry then
							return (onAddResource(p, "library_detail", p2))
						end
						return (onAddResource(p))
					end,
					onRemoveResource = if FFlagBuildChatAttachmentTelemetry
						then function(p)
							return onRemoveResourceByPath(p.path)
						end
						else function(p)
							onRemoveResourceByPath(p.path)
						end,
				}
			end
			return {
				onAddResource = function(p): boolean
					libraryStore.requestAddToChat(p)
					return true
				end,
				onRemoveResource = libraryStore.requestRemoveFromChat,
			}
		end,
		{ onAddResource or false, onRemoveResourceByPath or false, libraryStore }
	)
	local state, setState = React.useState({ routeName = "Browser" })
	local itemId = if state.routeName == "Detail" then state.params.itemId else nil
	local itemKind = if itemId ~= nil then state.params.itemKind else "Model"
	local params = if state.routeName == "Category" or state.routeName == "Search" and state.params.itemKind ~= nil
		then state.params
		else nil

	local Workspace = React.useMemo(function()
		return getWorkspace(props.dataModel) -- inferred equivalent call
	end, { props.dataModel })
	local signalState2 = SignalsReact.useSignalState(props.library.getItems)

	local models = React.useMemo(function()
		local models = {}
		if Workspace == nil then
			return models
		end
		local Players = props.dataModel:GetService("Players")
		for _, state in signalState2 do
			local model = state.model
			if model ~= nil and model:IsDescendantOf(Workspace) and Players:GetPlayerFromCharacter(model) == nil then
				table.insert(models, model)
			end
		end
		return models
	end, { Workspace, signalState2, props.dataModel })
	local isAvailable = #models > 0
	local libraryWorldCutoutViewModel = useLibraryWorldCutoutViewModel({
		isAvailable = isAvailable,
		isHome = state.routeName == "Browser",
		isOpen = isOpen,
		onViewportRectChanged = libraryStore.setWorldViewportRect,
		onTransitioningChanged = libraryStore.setWorldCutoutTransitioning,
	})
	React.useEffect(
		function()
			local item = if itemId ~= nil then props.library.getItem(false, itemId) else nil
			sendBuildExperienceEvent("LIBRARY_IMPRESSION", callback(), {
				phase = "viewed",
				surface = if isOpen then state.routeName else "World",
				kind = if itemId ~= nil then itemKind elseif params ~= nil then params.itemKind else "All",

				scope = params ~= nil and params.folderId ~= nil and "Folder" or "Root",
				hasDescription = if item ~= nil then tostring(item.description ~= nil) else nil,
				location = if item ~= nil then item.rootName else nil,
			})
		end,
		{
			props.library,
			callback,
			isOpen,
			state.routeName,
			itemId or false,
			itemKind,
			params ~= nil and (params.folderId or params.itemKind),
		}
	)
	local ref4 = React.useRef(nil)
	local externalDispatchConnector = React.useCallback(function(current)
		ref4.current = current
		return function()
			ref4.current = nil
		end
	end, {})
	local onNavigationStateChange = React.useCallback(function(_, p)
		setState(p.routes[p.index])
	end, {})
	local query, setQuery = React.useState("")
	local ref5 = React.useRef(nil)
	local callback2 = React.useCallback(function(kind: string)
		setQuery(kind)
		local current = ref4.current
		if current ~= nil then
			local reducedMotion = UserSettings():GetService("UserGameSettings").ReducedMotion
			if kind ~= "" and state.routeName ~= "Search" then
				current(RoactNavigation.Actions.navigate({
					routeName = "Search",
					key = "LibrarySearch",
					params = params or {},
					immediate = reducedMotion,
				}))
			elseif kind == "" and state.routeName == "Search" then
				current(RoactNavigation.StackActions.pop({ immediate = reducedMotion }))
			end
		end
		if ref5.current ~= nil then
			task.cancel(ref5.current)
		end
		ref5.current = task.delay(0.3, function()
			ref5.current = nil
			sendBuildExperienceEvent("LIBRARY_SEARCH", callback(), {
				surface = params ~= nil and "Category" or "Browser",
				kind = if params ~= nil then params.itemKind else "All",
				scope = params ~= nil and params.folderId ~= nil and "Folder" or "Root",
				hasQuery = tostring(kind ~= ""),
			})
		end)
	end, { callback, state, params or false })
	React.useEffect(
		function()
			return function()
				if ref5.current ~= nil then
					task.cancel(ref5.current)
					ref5.current = nil
				end
			end
		end,
		{
			itemId or false,
			params ~= nil and params.itemKind,
			params ~= nil and (params.folderId or false),
		}
	)
	local callback3 = React.useCallback(function()
		callback2("")
	end, { callback2 })
	local library = props.library
	local isReady, setIsReady = React.useState(false)
	local callback4 = React.useCallback(function()
		local success, result = pcall(function()
			library.refresh()
			return nil
		end)
		if not success then
			sendBuildExperienceEvent("LIBRARY_FETCH_FAILED", callback(), {
				surface = "Library",
				phase = ref2.current and "refresh" or "initial",
				reason = "refresh_failed",
			})
			error(result, 0)
		end
	end, { library, callback })
	React.useEffect(function()
		sendBuildExperienceEvent("LIBRARY_IMPRESSION", callback(), { phase = "opened", surface = "Library" })
		local dataModel = props.dataModel
		local function ready()
			callback4()
			setIsReady(true)
			if not ref2.current then
				ref2.current = true
				local v = { Model = 0, Image = 0, Sound = 0, Folder = 0 }
				for _, item in library.getItems(false) do
					local key = item.className == "Folder" and "Folder" or item.kind
					v[key] += 1
				end
				sendBuildExperienceEvent("LIBRARY_IMPRESSION", callback(), {
					phase = "ready",
					surface = "Library",
					durationMs = tostring(math.round((os.clock() - ref.current) * 1000)),
					modelCount = tostring(v.Model),
					imageCount = tostring(v.Image),
					soundCount = tostring(v.Sound),
					folderEntryCount = tostring(v.Folder),
				})
			end
		end
		local loadedConnection = dataModel.Loaded:Connect(ready)
		local persistentLoadedConnection = dataModel:GetService("Workspace").PersistentLoaded:Connect(ready)
		if dataModel:IsLoaded() then
			ready()
		end
		return function()
			loadedConnection:Disconnect()
			persistentLoadedConnection:Disconnect()
		end
	end, { library, props.dataModel, callback4, callback })
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if itemId == nil then
				return nil
			end
			return library.getItem(p, itemId)
		end)
	end, { library, itemId or false })
	local signalState3 = SignalsReact.useSignalState(computed)

	local onBack = React.useCallback(function()
		local current = ref4.current
		if state.routeName ~= "Browser" and current ~= nil then
			if state.routeName == "Search" then
				setQuery("")
			else
				callback4()
			end
			libraryStore.setIsOpen(true)
			GetPlayButtonStore().setIsActive(false)
			current(RoactNavigation.StackActions.pop({
				immediate = state.routeName == "Search" and UserSettings():GetService("UserGameSettings").ReducedMotion,
			}))
		else
			libraryStore.setIsOpen(false)
		end
	end, { state.routeName, libraryStore, callback4 })

	local onOpenCategory = React.useCallback(
		function(p, categoryKey, title: string, folderId: string?)
			callback4()
			if folderId ~= nil then
				setQuery("")
			end
			local current = ref4.current
			if current ~= nil then
				sendBuildExperienceEvent("LIBRARY_CATEGORY_CLICK", callback(), {
					action = folderId ~= nil and "folder" or "category",
					kind = p,
					surface = state.routeName,
				})
				current(RoactNavigation.Actions.navigate({
					routeName = "Category",
					key = if folderId ~= nil then `LibraryFolder:{folderId}` else "LibraryCategory",
					params = { itemKind = p, categoryKey = categoryKey, title = title, folderId = folderId },
				}))
			end
		end,
		{ callback4, callback, state.routeName }
	)

	local onOpenItem = React.useCallback(function(itemId: string, p)
		local current = ref4.current
		if current ~= nil then
			local item = library.getItem(false, itemId)
			sendBuildExperienceEvent("LIBRARY_ASSET_CLICK", callback(), {
				action = "detail",
				kind = p,
				surface = if libraryStore.getIsOpen(false) then state.routeName else "World",
				location = if item ~= nil then item.rootName else nil,
			})
			current(RoactNavigation.Actions.navigate({
				routeName = "Detail",
				key = "LibraryDetail",
				params = { itemId = itemId, itemKind = p },
			}))
		end
	end, { callback, state.routeName, libraryStore, library })

	local ref6 = React.useRef(false)
	local ref7 = React.useRef(nil)
	React.useEffect(
		function()
			if ref6.current or Workspace == nil then
				return
			end
			if not isOpen or libraryWorldCutoutViewModel.phase ~= "Home" then
				ref6.current = true
				return
			end
			if not isReady or not libraryWorldCutoutViewModel.isMeasured then
				return
			end
			if FFlagBuildExperienceLibrary then
				if isAvailable then
					ref6.current = true
					requestWorldFocus(models, libraryStore, Workspace) -- inferred equivalent call
				end
				return
			end
			for _, state in signalState2 do
				local model = state.model

				if
					state.folderId == nil
					and state.className ~= "Folder"
					and model ~= nil
					and model:IsDescendantOf(Workspace)
				then
					ref6.current = true
					ref7.current = model
					requestModelFocus(model, libraryStore) -- inferred equivalent call
					break
				end
			end
		end,
		{
			signalState2,
			isReady,
			isOpen,
			libraryWorldCutoutViewModel.phase,
			libraryWorldCutoutViewModel.isMeasured,
			Workspace,
			libraryStore,
			isAvailable,
			models,
		}
	)

	local isBrowser = isOpen and state.routeName == "Browser"
	local ref8 = React.useRef(isBrowser)
	React.useEffect(function()
		if FFlagBuildExperienceLibrary then
			if isBrowser and not ref8.current and ref6.current and isAvailable then
				requestWorldFocus(models, libraryStore, Workspace) -- inferred equivalent call
			end
			ref8.current = isBrowser
			return
		end
		local current = ref7.current
		local focusRequest = libraryStore.getFocusRequest(false)

		if
			isBrowser
			and not ref8.current
			and current ~= nil
			and Workspace ~= nil
			and current:IsDescendantOf(Workspace)
			and (focusRequest == nil or focusRequest.model ~= current)
		then
			requestModelFocus(current, libraryStore) -- inferred equivalent call
		end
		ref8.current = isBrowser
	end, { isBrowser, Workspace, libraryStore, isAvailable, models })

	local ref9 = React.useRef("Browser")
	ref9.current = if isOpen then state.routeName else "World"
	local ref10 = React.useRef(false)
	local current = React.useCallback(function(reason: string)
		if ref10.current then
			return
		end
		ref10.current = true
		sendBuildExperienceEvent("LIBRARY_IMPRESSION", callback(), {
			phase = "closed",
			reason = reason,
			surface = ref9.current,
		})
	end, { callback })
	local ref11 = React.useRef(current)
	ref11.current = current
	React.useEffect(function()
		return function()
			ref11.current("other")
		end
	end, {})

	React.useEffect(function()
		game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()
		return function()
			props.onUnmount()
			clearOutlines() -- inferred equivalent call
		end
	end, { props.onUnmount })

	local state2, setState2 = React.useState(false)
	local ref12 = React.useRef(false)

	local state3, setState3 = React.useState(false)
	React.useEffect(function()
		local renderSteppedConnection = RunService.RenderStepped:Once(function()
			setState3(true)
		end)
		return function()
			renderSteppedConnection:Disconnect()
		end
	end, {})
	React.useEffect(function()
		if isBrowser then
			clearOutlines() -- inferred equivalent call
		end
	end, { isBrowser })

	local ref13 = React.useRef(0)
	React.useEffect(function()
		if signalState3 == nil or signalState3.model == nil then
			return
		end
		local flag = true
		local destroyingConnection = signalState3.model.Destroying:Connect(function()
			ref13.current += 1
			libraryStore.clearFocus()
			local chatResource = LibraryTypes.toChatResource(signalState3)
			deselect(chatResource.path)
			resourceActions.onRemoveResource(chatResource)
			task.defer(function()
				if flag then
					callback4()
				end
			end)
		end)
		return function()
			flag = false
			destroyingConnection:Disconnect()
		end
	end, { signalState3 or false, libraryStore, resourceActions, callback4 })
	local chatOpen = SignalsReact.useSignalState(GetPlayButtonStore().getIsActive)
	local isAssistantResponding = signalState ~= nil and signalState.isAssistantResponding == true
	local ref14 = React.useRef(false)
	local ref15 = React.useRef(nil)
	local signalState4 = SignalsReact.useSignalState(libraryStore.getPromptFailure)
	local ref16 = React.useRef(if signalState4 ~= nil then signalState4.token else 0)
	React.useEffect(function()
		if signalState4 == nil or signalState4.token <= ref16.current then
			return
		end
		ref16.current = signalState4.token
		local current = ref15.current
		if current == nil then
			return
		end
		ref15.current = nil
		local clone = table.clone(current)
		clone.phase = "failed"
		if signalState4.errorCode ~= nil then
			clone.errorCode = tostring(signalState4.errorCode)
		end
		sendBuildExperienceEvent("LIBRARY_ASSET_CLICK", callback(), clone)
	end, { signalState4, callback })
	React.useEffect(function()
		if ref14.current and not isAssistantResponding then
			ref15.current = nil
		end
		if ref14.current and not isAssistantResponding and isReady and isOpen then
			callback4()
		end
		ref14.current = isAssistantResponding
	end, { isAssistantResponding, isReady, isOpen, callback4 })
	local ref17 = React.useRef(onRemoveResourceByPath)
	ref17.current = onRemoveResourceByPath
	local function removeFromChat(items) -- 2 equivalent calls inferred from this helper
		local current = ref17.current
		if current ~= nil then
			for _, item in items do
				current(item.path)
			end
		else
			libraryStore.requestRemoveAllFromChat(items)
		end
	end

	local ref18 = React.useRef({})
	local function unwatchSelection() -- 2 equivalent calls inferred from this helper
		for _, connection in ref18.current do
			connection:Disconnect()
		end
		ref18.current = {}
	end
	local function watchSelection(items)
		unwatchSelection() -- inferred equivalent call
		local chatResources = {}
		for _, item in items do
			local model = item.model
			if model == nil then
				continue
			end
			local chatResource = LibraryTypes.toChatResource(item)
			table.insert(
				ref18.current,
				model.Destroying:Connect(function()
					if #chatResources == 0 then
						task.defer(function()
							local previousChatResources = chatResources
							chatResources = {}
							removeFromChat(previousChatResources) -- inferred equivalent call
							callback4()
						end)
					end
					table.insert(chatResources, chatResource)
					deselect(chatResource.path)
				end)
			)
		end
	end
	React.useEffect(function()
		return unwatchSelection
	end, {})
	local callback5 = React.useCallback(function(list, flag: boolean)
		clearOutlines() -- inferred equivalent call
		local models = {}
		for _, item in list do
			if item.model ~= nil then
				outlineModel(LibraryTypes.toChatResource(item).path, item.model)
				table.insert(models, item.model)
			end
		end
		if #list == 1 and #models == 1 then
			requestModelFocus(models[1], libraryStore) -- inferred equivalent call
		elseif #models > 0 then
			requestModelsFocus(models, libraryStore)
		end
		libraryStore.setIsOpen(false)
		ref13.current += 1
		local current = ref13.current
		task.defer(function()
			if ref13.current ~= current or libraryStore.getIsOpen(false) then
				return
			end
			local current2 = {}
			for _, item in list do
				table.insert(current2, LibraryTypes.toChatResource(item))
			end
			libraryStore.requestAddAllToChat(current2, getSelectionPaths(), flag)
			ref3.current = current2
			if FFlagBuildExperienceLibrary then
				watchSelection(list)
			end
			GetPlayButtonStore().setIsActive(true)
		end)
	end, { libraryStore })
	local callback6 = React.useCallback(function(p, flag: boolean)
		if p.model ~= nil and not p.model:IsDescendantOf(workspace) then
			return
		end
		callback5({ p }, flag)
	end, { callback5 })
	React.useEffect(function()
		return function()
			ref13.current += 1
		end
	end, {})

	local signalState5 = SignalsReact.useSignalState(libraryStore.getChipEvent)
	React.useEffect(function()
		if signalState5 == nil then
			return
		end
		local list = {}
		for _, v in ref3.current do
			if table.find(signalState5.uris, LibraryTypes.toResourceUri(v.path)) then
				table.insert(list, v)
			end
		end
		if #list == 0 then
			return
		end
		if signalState5.kind == "Removed" then
			for _, item in list do
				deselect(item.path)
			end
		elseif signalState5.kind == "Activated" then
			local pathSet = {}
			for _, v in ref3.current do
				pathSet[v.path] = true
			end
			for _, item in library.getItems(false) do
				if pathSet[item.path] and item.model ~= nil and item.model:IsDescendantOf(workspace) then
					outlineModel(item.path, item.model)
					if item.path == list[1].path then
						requestModelFocus(item.model, libraryStore) -- inferred equivalent call
					end
				end
			end
		else
			libraryStore.requestAddAllToChat(list, {}, false)
		end
	end, { signalState5, libraryStore, library.getItems })
	React.useEffect(
		function()
			if isOpen or not isReady or not isAvailable then
				return nil
			end
			local Workspace = props.dataModel:GetService("Workspace")
			local currentCamera = Workspace.CurrentCamera
			if currentCamera == nil then
				return nil
			end
			local flag = true
			local viewerWorldPicker = createViewerWorldPicker({
				camera = currentCamera,
				userInputService = props.dataModel:GetService("UserInputService"),
				world = Workspace,
				isBlocked = function()
					return not flag or libraryStore.getIsOpen(false)
				end,
				onPick = function(p)
					local worldItem = library.resolveWorldItem(p)
					if worldItem == nil then
						callback4()
						worldItem = library.resolveWorldItem(p)
					end
					if worldItem ~= nil then
						onOpenItem(worldItem.id, worldItem.kind)
						callback6(worldItem, not GetPlayButtonStore().getIsActive(false))
					end
				end,
				onMiss = function()
					local current = ref3.current
					if #current == 0 then
						return
					end
					ref3.current = {}
					unwatchSelection() -- inferred equivalent call
					clearOutlines() -- inferred equivalent call
					removeFromChat(current) -- inferred equivalent call
				end,
			})
			return function()
				flag = false
				viewerWorldPicker()
			end
		end,
		{
			isOpen,
			isReady,
			isAvailable,
			libraryStore,
			library,
			callback4,
			callback6,
			onOpenItem,
			resourceActions,
			props.dataModel,
		}
	)
	local function onShowLibrary()
		if isReady then
			callback4()
		end
		if not libraryStore.getIsOpen(false) then
			sendBuildExperienceEvent(
				"LIBRARY_ASSET_CLICK",
				callback(),
				if libraryWorldCutoutViewModel.exit() then {
					action = "back",
					kind = "All",
					surface = "World",
					source = "home_cutout",
				} elseif FFlagBuildExperienceLibrary and itemId == nil then {
					action = "back",
					kind = "Model",
					surface = "World",
					source = "select_all",
				} else { action = "object", kind = itemKind, surface = "World" }
			)
		end
		ref13.current += 1
		GetPlayButtonStore().setIsActive(false)
		libraryStore.setIsOpen(true)
	end
	local onWorldViewportChanged = React.useCallback(function(guiObject)
		libraryStore.setWorldViewportRect(
			if guiObject ~= nil then Rect.new(
				guiObject.AbsolutePosition,
				guiObject.AbsolutePosition + guiObject.AbsoluteSize
			) else nil
		)
	end, { libraryStore })
	local function onShowWorld(source: string?)
		if itemId ~= nil then
			local item = library.getItem(false, itemId)
			if item ~= nil then
				local isOpen = libraryStore.getIsOpen(false)
				callback6(item, source ~= "prompt")
				local v = isOpen and not libraryStore.getIsOpen(false)
				if v or isOpen and item.model ~= nil and not item.model:IsDescendantOf(workspace) then
					sendBuildExperienceEvent("LIBRARY_ASSET_CLICK", callback(), {
						action = "world",
						outcome = if v then nil else "unavailable",
						kind = item.kind,
						surface = "Detail",
						source = source or "segmented_control",
						location = item.rootName,
					})
				end
				return
			end
		end
		libraryStore.setIsOpen(false)
	end
	local function onActivated()
		if
			state.routeName ~= "Browser"
			or not libraryStore.getIsOpen(false)
			or not libraryWorldCutoutViewModel.enter()
		then
			return
		end
		sendBuildExperienceEvent("LIBRARY_ASSET_CLICK", callback(), {
			action = "world",
			kind = "All",
			surface = "Home",
			source = "home_cutout",
		})
		if FFlagBuildExperienceLibrary then
			requestWorldFocus(models, libraryStore, Workspace) -- inferred equivalent call
		end
		onShowWorld()
	end
	local function returnToAppChat(p: string?, p2: string)
		if ref12.current then
			return
		end
		ref12.current = true
		setState2(true)
		current(p2)
		local v = p or props.sessionId
		local text = `roblox://navigation/build?universeid={props.dataModel.GameId}`
		if v ~= nil then
			text ..= `&sessionid={HttpService:UrlEncode(v)}`
		end
		if default:isInternalDlicEnabled() then
			local internalDlic = default:createInternalDlic(text, DeepLinkSource.LuaInternal)
			task.spawn(leaveExperience, function()
				default:detectDeeplinkIntent(internalDlic)
			end)
		else
			task.spawn(leaveExperience, function()
				default:detectURL(text)
			end)
		end
	end
	local function onNavigateBack()
		if ref12.current then
			return
		end
		if not isOpen then
			onShowLibrary()
		elseif state.routeName == "Browser" then
			returnToAppChat(nil, "back_button")
		else
			onBack()
		end
	end
	local ref19 = React.useRef(onNavigateBack)
	ref19.current = onNavigateBack
	local ref20 = React.useRef(nil)
	React.useEffect(function()
		local function navigateBack()
			ref19.current()
		end
		local connection = getAndroidBackSignal():Connect(navigateBack)
		local current = bindLibraryBackInput(navigateBack)
		ref20.current = current
		return function()
			connection:Disconnect()
			current.unbind()
			ref20.current = nil
		end
	end, {})
	React.useEffect(function()
		if ref20.current ~= nil then
			ref20.current.setChatOpen(chatOpen)
		end
	end, { chatOpen })
	local clone = if signalState ~= nil then table.clone(signalState) else nil
	if clone ~= nil and signalState ~= nil then
		addDictationOptions(clone, libraryDictationGranularity) -- inferred equivalent call
		local onSend = signalState.onSend
		function clone.onSend()
			local current = {
				action = "prompt",
				kind = itemKind,
				surface = "Detail",
				location = if signalState3 ~= nil then signalState3.rootName else nil,
			}
			local function onPromptAccepted() -- 1 equivalent call inferred from this helper
				local clone = table.clone(current)
				clone.phase = "received"
				sendBuildExperienceEvent("LIBRARY_ASSET_CLICK", callback(), clone)
			end

			local v = if itemKind == "Image" or itemKind == "Sound"
				then onSend(function(p: string?)
					onPromptAccepted() -- inferred equivalent call
					returnToAppChat(p, "prompt_return")
				end)
				else onSend(onPromptAccepted)

			local promptQueue = signalState.promptQueue

			local wasLastSendQueued = FFlagBuildExperiencePromptQueue
				and v
				and promptQueue ~= nil
				and promptQueue.wasLastSendQueued ~= nil
				and promptQueue.wasLastSendQueued()
			if wasLastSendQueued and signalState3 ~= nil then
				resourceActions.onAddResource(LibraryTypes.toChatResource(signalState3))
			end

			if v and not wasLastSendQueued then
				ref15.current = current
			end
			if v and not wasLastSendQueued and itemKind == "Model" then
				onShowWorld("prompt")
			end
			local clone = table.clone(current)
			clone.phase = "submit"
			clone.outcome = wasLastSendQueued and "queued" or v and "accepted" or "rejected"
			sendBuildExperienceEvent("LIBRARY_ASSET_CLICK", callback(), clone)
			return v
		end
	end

	local isCategory = state.routeName == "Category" or state.routeName == "Search"
	local params2 = if isCategory then state.params or {} else {}
	local query2 = if state.routeName == "Search" then query else ""
	local libraryMatches = React.useMemo(
		function()
			local libraryMatches = {}
			if not FFlagBuildExperienceLibrary or not isCategory then
				return libraryMatches
			end
			if params2.itemKind ~= nil and params2.itemKind ~= "Model" then
				return libraryMatches
			end
			local modelSet = {}
			for _, model in models do
				modelSet[model] = true
			end
			for _, libraryMatch in getLibraryMatches(signalState2, "Model", query2, params2.folderId, true) do
				if libraryMatch.model ~= nil and modelSet[libraryMatch.model] then
					table.insert(libraryMatches, libraryMatch)
				end
			end
			return libraryMatches
		end,
		{
			isCategory,
			params2.itemKind or false,
			params2.folderId or false,
			query2,
			signalState2,
			models,
		}
	)
	local v, selectAllLabel = limitSelectAll(libraryMatches, libraryStrings)
	local function fn()
		sendBuildExperienceEvent("LIBRARY_ASSET_CLICK", callback(), {
			action = "select_all",
			kind = "Model",
			surface = state.routeName,
			scope = params2.folderId ~= nil and "Folder" or "Root",
			hasQuery = tostring(query2 ~= ""),
			selectedCount = tostring(#v),
			matchCount = tostring(#libraryMatches),
		})
		callback5(v, true)
	end

	local children = React.createElement(LibraryNavigator, {
		externalDispatchConnector = externalDispatchConnector,
		onNavigationStateChange = onNavigationStateChange,
		screenProps = {
			library = library,
			isReady = isReady,
			isOpen = isOpen,
			activeRouteKey = state.key,
			query = query,
			onBack = onBack,
			onOpenItem = onOpenItem,
			onOpenCategory = onOpenCategory,
			chatActions = clone,
			resourceActions = resourceActions,
			unavailableText = libraryStrings.modelUnavailable,

			worldCutout = if isAvailable or FFlagBuildExperienceLibrary and not isReady
				then {
					title = libraryStrings.world,
					onActivated = onActivated,
					onRectChanged = libraryWorldCutoutViewModel.onCellRectChanged,
				}
				else nil,
		},
	})

	local assetLabel
	if itemId == nil then
		assetLabel = libraryStrings.title
	elseif itemKind == "Model" then
		assetLabel = libraryStrings.object
	elseif itemKind == "Image" then
		assetLabel = libraryStrings.image
	else
		assetLabel = libraryStrings.sound
	end
	return React.createElement(FocusNavigationUtils.FocusRoot, {
		surfaceIdentifier = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = isOpen,
		isFocusable = isOpen,
		isIsolated = true,
	}, {
		Experience = React.createElement(LibraryExperienceView, {
			isOpen = isOpen,
			showModeControl = isAvailable and itemId ~= nil and itemKind == "Model",
			isWorldAvailable = if signalState3 ~= nil and signalState3.model ~= nil
				then signalState3.model:IsDescendantOf(workspace)
				else nil,

			title = if itemId ~= nil
				then (if signalState3 ~= nil then signalState3.displayName else assetLabel)
				elseif libraryWorldCutoutViewModel.phase == "Expanding" or libraryWorldCutoutViewModel.phase == "World"
				then libraryStrings.world
				elseif params ~= nil then params.title
				else libraryStrings.title,

			onBack = if FFlagBuildExperienceLibrary and not isOpen and itemId == nil then onShowLibrary
				elseif itemId ~= nil or params ~= nil or state.routeName == "Search" then onBack
				elseif not isOpen then onShowLibrary
				else nil,

			query = if itemId == nil then query else nil,
			searchPlaceholder = libraryStrings.searchPlaceholder,
			onQueryChanged = if itemId == nil then callback2 else nil,
			onSearchReset = if itemId == nil then callback3 else nil,
			selectAllLabel = selectAllLabel,
			onSelectAll = if #libraryMatches > 0 then fn else nil,
			assetLabel = assetLabel,
			worldLabel = libraryStrings.world,
			onShowLibrary = onShowLibrary,
			onShowWorld = onShowWorld,
			onWorldViewportChanged = onWorldViewportChanged,
			worldCutout = libraryWorldCutoutViewModel.view,
			onLeave = function()
				returnToAppChat(nil, "close_button")
			end,
		}, children),
		Leaving = if state2 then React.createElement(LibraryLeavingOverlay, { ZIndex = 2 }) else nil,
		FirstFrameCover = if not state3
			then React.createElement(Foundation.View, {
				ZIndex = 3,
				tag = "size-full bg-surface-0",
				testId = "Library.FirstFrameCover",
			})
			else nil,
	})
end

local function mountLibrary(dataModel, sessionId: string?)
	if currentRoot ~= nil then
		return currentRoot
	end
	GetLibraryStore().setIsOpen(true)

	local buildExperienceLibrary = Instance.new("ScreenGui")
	buildExperienceLibrary.Name = "BuildExperienceLibrary"
	buildExperienceLibrary.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	buildExperienceLibrary.ClipToDeviceSafeArea = false
	buildExperienceLibrary.ResetOnSpawn = false
	buildExperienceLibrary.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	buildExperienceLibrary.DisplayOrder = 10
	buildExperienceLibrary.Parent = CoreGui

	local buildLibraryStore = createBuildLibraryStore(dataModel or game)

	if FFlagBuildExperienceWorldJoystick then
		GetLibraryStore().setWorldItemResolver(function(p)
			return buildLibraryStore.resolveWorldItem(p) ~= nil
		end)
	end
	local root = ReactRoblox.createRoot(buildExperienceLibrary)
	currentRoot = root
	local localization2 = localization.new(LocalizationService.RobloxLocaleId)

	local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)

	ReactRoblox.flushSync(function()
		root:render(React.createElement(LocalizationProvider, { localization = localization2 }, {
			FoundationProvider = React.createElement(LibraryThemeProvider, { displayOrder = 10 }, {
				CompositionStyleSheet = React.createElement(BuildExperienceCompositionStyleSheet),
				Library = React.createElement(
					ReactFocusNavigation.FocusNavigationContext.Provider,
					{ value = focusNavigationService },
					{
						Registry = React.createElement(
							FocusNavigationUtils.FocusNavigableSurfaceRegistry.Provider,
							nil,
							{
								Content = React.createElement(ConnectedLibrary, {
									dataModel = dataModel or game,
									library = buildLibraryStore,
									sessionId = sessionId,
									eventSessionId =
										if FFlagBuildExperienceEventContextTelemetry then sessionId else nil,
									onUnmount = function()
										if FFlagBuildExperienceWorldJoystick then
											GetLibraryStore().setWorldItemResolver(nil)
										end
										focusNavigationService:teardown()
										currentRoot = nil
										buildExperienceLibrary:Destroy()
									end,
								}),
							}
						),
					}
				),
			}),
		}))
	end)

	return root
end

return mountLibrary