local Package = script.Parent.Parent
local parent = Package.Parent

local FFlagCapturesInExpUseMomentsCreation = require(Package.Flags.FFlagCapturesInExpUseMomentsCreation)

local AppStorageService = game:GetService("AppStorageService")
local CaptureService = game:GetService("CaptureService")
local LocalizationService = game:GetService("LocalizationService")
local NotificationService = game:GetService("NotificationService")
local Players = game:GetService("Players")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local AppCommonLib = require(parent.AppCommonLib)
local CapturesCommon = require(parent.CapturesCommon)
local Dash = require(parent.Dash)

local MomentsCreationFlow =
	if not FFlagCapturesInExpUseMomentsCreation then require(parent.MomentsCreationFlow) else nil

local React = require(parent.React)
local Roact = require(parent.Roact)
local Rodux = require(parent.Rodux)

local Signal = AppCommonLib.Signal

local AnalyticsService = require(Package.Analytics.AnalyticsService)
local CaptureManagerScreen = require(Package.Components.CaptureManager.CaptureManagerScreen)
local CaptureOverlay = require(Package.Components.CoreUI.CaptureOverlay)
local MomentsCreationFlowScreen = require(Package.Components.MomentsCreationFlow.MomentsCreationFlowScreen)
local CapturesActivated = require(Package.Actions.CapturesActivated)
local CapturesCoreGuiDisabled = require(Package.Actions.CapturesCoreGuiDisabled)
local CapturesCoreGuiEnabled = require(Package.Actions.CapturesCoreGuiEnabled)
local CapturesCoreUI = require(Package.Components.CoreUI.CapturesCoreUI)
local CapturesDeactivated = require(Package.Actions.CapturesDeactivated)
local CaptureServicePrompts = require(Package.Components.CaptureService.CaptureServicePrompts)
local CapturesPage = require(Package.Components.CoreUI.CapturesPage)
local CapturesPolicy = require(Package.App.CapturesPolicy)
local CarouselScreen = require(Package.Components.CapturesCarousel.CarouselScreen)
local Constants = require(Package.Constants)
local EventNames = require(Package.Analytics.EventNames)
local getLocalUserId = require(Package.Utils.getLocalUserId)
local GetLatestCaptureStore = require(Package.Stores.GetLatestCaptureStore)
local getUserIdsFromString = require(Package.Utils.getUserIdsFromString)
local installReducer = require(Package.installReducer)
local makeCaptureSavedHandler = require(Package.Utils.makeCaptureSavedHandler)
local makeVideoCaptureInProgressHandler = require(Package.Utils.makeVideoCaptureInProgressHandler)
local makeWrapWithProviders = require(Package.Utils.makeWrapWithProviders)
local MenuClosed = require(Package.Actions.MenuClosed)
local MenuOpened = require(Package.Actions.MenuOpened)
local MomentsCreationFlowClosed = require(Package.Actions.MomentsCreationFlowClosed)
local Networking = require(Package.App.Networking)
local onToggleActivation = require(Package.Utils.onToggleActivation)
local onViewportSizeChanged = CapturesCommon.Utils.onViewportSizeChanged
local CheckMomentsEligibility = require(Package.Thunks.CheckMomentsEligibility)
local RetrieveCaptures = require(Package.Thunks.RetrieveCaptures)
local ScreenSize = require(Package.installReducer.ScreenSize)
local ScreenSizeChanged = require(Package.Actions.ScreenSizeChanged)
local ServerType = require(Package.installReducer.ServerType)
local ServerTypeDetected = require(Package.Actions.ServerTypeDetected)
local setupFireEvent = require(Package.Analytics.setupFireEvent)
local TakeCapture = require(Package.Thunks.TakeCapture)
local Types = require(Package.Types)

local FFlagCapturesVideoCaptureTriggerHandlerEnabled = require(Package.Flags.FFlagCapturesVideoCaptureTriggerHandlerEnabled)
local FFlagCapturesControlsGalleryButton = require(Package.Flags.FFlagCapturesControlsGalleryButton)
local FFlagCreateMomentsToast = require(Package.Flags.FFlagCreateMomentsToast)

local FFlagCapturesInExpLazyMomentsEligibility = require(Package.Flags.FFlagCapturesInExpLazyMomentsEligibility)
local FFlagMomentsCaptureEndIxpEnabled = require(Package.Flags.FFlagMomentsCaptureEndIxpEnabled)

local FFlagCapturesInExpReportMomentsCreationUI = require(Package.Flags.FFlagCapturesInExpReportMomentsCreationUI)
local FIntCapturesCoreGuiEventsPerMyriad = require(Package.Flags.FIntCapturesCoreGuiEventsPerMyriad)
local ssuiMetaLua = game:GetEngineFeature("SSUIMetaLua")

local App = {}

function App.createApp(p)
	local app = {
		_momentsCreationFlowDestroyingConnection = nil,
		_momentsCreationFlowHandle = nil,
	}

	local joined = Dash.join({
		AnalyticsService = AnalyticsService,
		AppStorageService = AppStorageService,
		CaptureService = CaptureService,
		LocalizationService = LocalizationService,
		NotificationService = NotificationService,
		Players = Players,
		RbxAnalyticsService = RbxAnalyticsService,
		RobloxReplicatedStorage = RobloxReplicatedStorage,
		StarterGui = StarterGui,
	}, p)

	local fireAnalyticsEvent = setupFireEvent({
		analytics = joined.AnalyticsService,
		infoForAllEvents = {
			isUnder13 = if joined.Players.LocalPlayer then joined.Players.LocalPlayer:GetUnder13() else nil,
			pid = tostring(game.PlaceId),
			source = Constants.AnalyticsSource,
			uid = getLocalUserId(joined.Players),
			universeId = tostring(game.GameId),
		},
	})

	local byRoduxKey = {
		[Constants.RoduxKey] = installReducer(),
		NetworkStatus = Networking.RoduxNetworking.installReducer(),
		ScreenSize = ScreenSize,
		ServerType = ServerType,
		ShareLinks = Networking.ShareLinksRodux.installReducer(),
	}
	if MomentsCreationFlow then
		byRoduxKey[MomentsCreationFlow.Constants.RoduxKey] = MomentsCreationFlow.installReducer()
	end
	local combinedReducers = Rodux.combineReducers(byRoduxKey)

	app._store = Rodux.Store.new(combinedReducers, {}, { Rodux.thunkMiddleware })

	app._store:dispatch(RetrieveCaptures())

	if
		not FFlagCapturesInExpLazyMomentsEligibility
		and (FFlagCreateMomentsToast or FFlagMomentsCaptureEndIxpEnabled)
	then
		app._store:dispatch(CheckMomentsEligibility(game.GameId))
	end

	local captureSavedHandler = makeCaptureSavedHandler(app._store, joined, fireAnalyticsEvent)
	joined.CaptureService.CaptureSavedInternal:Connect(captureSavedHandler)

	if FFlagCapturesVideoCaptureTriggerHandlerEnabled then
		local videoCaptureInProgressHandler = makeVideoCaptureInProgressHandler(app._store, joined, fireAnalyticsEvent)

		joined.CaptureService.VideoCaptureInProgress:Connect(videoCaptureInProgressHandler)
	end

	joined.AppStorageService:WhenLoaded(function()
		local success, result = pcall(function()
			return joined.AppStorageService:GetItem(Constants.CapturesActiveLocalStorageKey)
		end)

		if success and result ~= "" then
			local userIds = getUserIdsFromString(result)
			if userIds[getLocalUserId(joined.Players) or ""] then
				app._store:dispatch(CapturesActivated())
			else
				app._store:dispatch(CapturesDeactivated())
			end
		end
	end)

	task.spawn(function()
		local success, result = pcall(function()
			local getServerType = joined.RobloxReplicatedStorage:WaitForChild("GetServerType", math.huge)
			return getServerType:InvokeServer()
		end)
		if success then
			app._store:dispatch(ServerTypeDetected(result))
		end
	end)

	function app.closeMenu()
		app._store:dispatch(MenuClosed())
	end

	function app.openMenu()
		app._store:dispatch(MenuOpened())

		if FFlagCapturesControlsGalleryButton then
			GetLatestCaptureStore(false).clearLatestCapture()
		end
	end

	function app.takeCapture(p)
		app._store:dispatch(TakeCapture(p))
	end

	local function maybeSendCoreGuiEvent(allTypeChanged: boolean, flag: boolean)
		if FIntCapturesCoreGuiEventsPerMyriad == 0 then
			return
		end

		local random = Random.new()
		if random:NextInteger(1, 10000) >= FIntCapturesCoreGuiEventsPerMyriad then
			return
		end

		if flag then
			fireAnalyticsEvent(EventNames.CapturesCoreGuiEnabled, { allTypeChanged = allTypeChanged })
		else
			fireAnalyticsEvent(EventNames.CapturesCoreGuiDisabled, { allTypeChanged = allTypeChanged })
		end
	end

	joined.StarterGui.CoreGuiChangedSignal:Connect(function(coreGuiType, p)
		if coreGuiType ~= Enum.CoreGuiType.All and coreGuiType ~= Enum.CoreGuiType.Captures then
			return
		end

		local isAll = coreGuiType == Enum.CoreGuiType.All
		maybeSendCoreGuiEvent(isAll, p)

		if p then
			app._store:dispatch(CapturesCoreGuiEnabled())
		else
			app._store:dispatch(CapturesCoreGuiDisabled())
		end
	end)

	local coreGuiEnabled = joined.StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Captures)
	if coreGuiEnabled then
		app._store:dispatch(CapturesCoreGuiEnabled())
	else
		app._store:dispatch(CapturesCoreGuiDisabled())
	end

	app.onIsActiveChanged = Signal.new()
	function app.getIsActive()
		return app._store:getState()[Constants.RoduxKey].IsActive or false
	end

	app._store.changed:connect(function(a, b)
		local isActive = b[Constants.RoduxKey].IsActive
		local isActive2 = a[Constants.RoduxKey].IsActive

		if isActive2 ~= isActive then
			pcall(function()
				local item = joined.AppStorageService:GetItem(Constants.CapturesActiveLocalStorageKey)
				local userIds = getUserIdsFromString(item)
				local localUserId = getLocalUserId(joined.Players) or ""
				if isActive2 then
					userIds[localUserId] = true
				else
					userIds[localUserId] = nil
				end

				local text = table.concat(Dash.keys(userIds), ",")
				joined.AppStorageService:SetItem(Constants.CapturesActiveLocalStorageKey, text)
				joined.AppStorageService:Flush()
			end)

			app.onIsActiveChanged:fire(isActive2)
		end
	end)

	if ssuiMetaLua then
		pcall(function()
			local safetyService = joined.SafetyService or game:GetService("SafetyService")
			app._store.changed:connect(function(a, b)
				local entry = a[Constants.RoduxKey]
				local entry2 = b[Constants.RoduxKey]

				local isMenuOpen = entry2.IsMenuOpen or entry2.Carousel and entry2.Carousel.IsOpen
				local isMenuOpen2 = entry.IsMenuOpen or entry.Carousel and entry.Carousel.IsOpen
				if FFlagCapturesInExpReportMomentsCreationUI then
					isMenuOpen = isMenuOpen or entry2.MomentsCreationFlow.IsOpen
					isMenuOpen2 = isMenuOpen2 or entry.MomentsCreationFlow.IsOpen
				end

				if isMenuOpen2 and not isMenuOpen then
					pcall(function()
						safetyService:ReportCapturesUIOpen()
					end)
				elseif not isMenuOpen2 and isMenuOpen then
					pcall(function()
						safetyService:ReportCapturesUIClose()
					end)
				end
			end)
		end)
	end

	onViewportSizeChanged(function(vector2: Vector2)
		app._store:dispatch(ScreenSizeChanged(vector2))
	end)

	function app.onToggleActivationFromChrome(...)
		local function fn(...)
			app._store:dispatch(...)
		end

		onToggleActivation(
			app.getIsActive(),
			nil,
			fireAnalyticsEvent,
			fn,
			EventNames.CapturesActivatedChrome,
			EventNames.CapturesDeactivatedChrome
		)
	end

	local wrapWithProviders = makeWrapWithProviders(app._store, joined)

	local result = CapturesPolicy.PolicyImplementation.read()

	local eligibleForCapturesFeature =
		if result then CapturesPolicy.Mapper(result).eligibleForCapturesFeature() else false

	local v = if result then CapturesPolicy.Mapper(result).enableCapturesBulkManagement() else false

	local v2 = { fireAnalyticsEvent = fireAnalyticsEvent }

	local function unmountMomentsCreationFlow()
		local momentsCreationFlowDestroyingConnection = app._momentsCreationFlowDestroyingConnection
		app._momentsCreationFlowDestroyingConnection = nil
		if momentsCreationFlowDestroyingConnection then
			momentsCreationFlowDestroyingConnection:Disconnect()
		end

		local momentsCreationFlowHandle = app._momentsCreationFlowHandle
		app._momentsCreationFlowHandle = nil
		if momentsCreationFlowHandle then
			Roact.unmount(momentsCreationFlowHandle)
		end

		if
			FFlagCapturesInExpUseMomentsCreation
			and app._store:getState()[Constants.RoduxKey].MomentsCreationFlow.IsOpen
		then
			local MomentsCreation = require(parent.MomentsCreation)
			MomentsCreation.resetCreationFlow(MomentsCreation.Enums.CreationFlowState.Preview)
			app._store:dispatch(MomentsCreationFlowClosed())
		end
	end

	function app.mountCaptureManager(p)
		if not v then
			return
		elseif not eligibleForCapturesFeature then
			return
		end

		app._captureManagerHandle = wrapWithProviders(p, v2, {
			CaptureManager = React.createElement(CaptureManagerScreen),
		})
	end

	function app.mountCaptureOverlay(p)
		if not eligibleForCapturesFeature then
			return
		end

		local v = {
			CaptureOverlay = React.createElement(CaptureOverlay),
		}

		app._captureOverlayHandle = wrapWithProviders(p, v2, v)
	end

	function app.mountCarousel(p)
		if not eligibleForCapturesFeature then
			return
		end

		local v = {
			CarouselScreen = React.createElement(CarouselScreen),
		}

		app._carouselHandle = wrapWithProviders(p, v2, v)
	end

	function app.mountCoreUI(p, chromeEnabled: boolean?, callback)
		if not eligibleForCapturesFeature then
			return
		end

		local v = {
			chromeEnabled = chromeEnabled,
			fireAnalyticsEvent = fireAnalyticsEvent,
			openGallery = if FFlagCapturesControlsGalleryButton then callback else nil,
		}

		app._coreUiHandle = wrapWithProviders(p, v, {
			CaptureServicePrompts = React.createElement(CaptureServicePrompts),
			CapturesCoreUI = React.createElement(CapturesCoreUI),
		}, "CapturesCoreUI")
	end

	function app.mountMenuPage(p, closeSettingsMenu, chromeEnabled: boolean?)
		if not eligibleForCapturesFeature then
			return
		end

		local v = {
			chromeEnabled = chromeEnabled,
			fireAnalyticsEvent = fireAnalyticsEvent,
		}

		app._menuPageHandle = wrapWithProviders(p, v, {
			CapturesPage = React.createElement(CapturesPage, { closeSettingsMenu = closeSettingsMenu }),
		})
	end

	function app.mountMomentsCreationFlow(instance)
		if not FFlagCreateMomentsToast then
			return
		elseif not eligibleForCapturesFeature then
			return
		end

		if FFlagCapturesInExpUseMomentsCreation and app._momentsCreationFlowHandle then
			unmountMomentsCreationFlow()
		end

		app._momentsCreationFlowHandle = wrapWithProviders(
			instance,
			v2,
			{
				MomentsCreationFlowScreen = React.createElement(MomentsCreationFlowScreen),
			},
			nil,
			{
				withFoundationProvider = not FFlagCapturesInExpUseMomentsCreation,
			}
		)
		if FFlagCapturesInExpUseMomentsCreation then
			app._momentsCreationFlowDestroyingConnection = instance.Destroying:Connect(unmountMomentsCreationFlow)
		end
	end

	return app
end

return App