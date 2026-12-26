local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local LocalizationService = game:GetService("LocalizationService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local MouseIconOverrideService = require(CorePackages.Workspace.Packages.CoreScriptsCommon).MouseIconOverrideService
local Roact = require(CorePackages.Packages.Roact)
local Rodux = require(CorePackages.Packages.Rodux)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local Symbol = require(CorePackages.Workspace.Packages.AppCommonLib).Symbol
local renderWithCoreScriptsStyleProvider = require(CoreGui.RobloxGui.Modules.Common.renderWithCoreScriptsStyleProvider)
local UIBlox = require(CorePackages.Packages.UIBlox)
local SelectionCursorProvider = UIBlox.App.SelectionImage.SelectionCursorProvider
local IxpUtils = require(CorePackages.Workspace.Packages.IxpUtils)
local defineFastString = game:DefineFastString("AXInspectAndBuyLayerName", "Experience.Menu")
local defineFastFlag = game:DefineFastFlag("AXEnableInspectAndBuyExposureLogging", false)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local FocusNavigationUtils = require(CorePackages.Workspace.Packages.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusRoot = FocusNavigationUtils.FocusRoot
local CoreScriptsRootProvider = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon).CoreScriptsRootProvider

local Chrome = RobloxGui.Modules.Chrome
local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled
local Service = if Enabled() then require(Chrome.Service) else nil

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls

local Package = script.Parent.Parent
local SetDetailsInformation = require(Package.Actions.SetDetailsInformation)
local SetTryingOnInfo = require(Package.Actions.SetTryingOnInfo)
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local Analytics = require(Package.Services.Analytics)
local InspectAndBuyReducer = require(Package.Reducers.InspectAndBuyReducer)
local Container = require(Package.Components.Container)
local InspectAndBuyBaseContainer = require(Package.Components.InspectAndBuyBaseContainer)
local Constants = require(Package.Constants)
local CompactView = require(Package.CompactView)
local WideView = require(Package.WideView)
local WideLandscapeView = require(Package.WideLandscapeView)
local SetGamepadEnabled = require(Package.Actions.SetGamepadEnabled)
local SetView = require(Package.Actions.SetView)
local SetPlayerId = require(Package.Actions.SetPlayerId)
local SetPlayerName = require(Package.Actions.SetPlayerName)
local SetLocale = require(Package.Actions.SetLocale)
local SetItemBeingPurchased = require(Package.Actions.SetItemBeingPurchased)
local SetIsSubjectToChinaPolicies = require(Package.Actions.SetIsSubjectToChinaPolicies)
local UpdateStoreId = require(Package.Actions.UpdateStoreId)
local FFlagAXEnableFetchAvatarPreview = require(Package.Flags.FFlagAXEnableFetchAvatarPreview)

local fn = if FFlagAXEnableFetchAvatarPreview
	then require(Package.Thunks.GetAssetsFromHumanoidDescriptionV2)
	else require(Package.Thunks.GetAssetsFromHumanoidDescription)
local UpdateOwnedStatus = require(Package.Thunks.UpdateOwnedStatus)
local ReportPurchaseSuccessUnifiedEvent = require(Package.Thunks.ReportPurchaseSuccessUnifiedEvent)
local FFlagAXIaBSinglePurchaseUnifiedEvents = require(Package.Flags.FFlagAXIaBSinglePurchaseUnifiedEvents)
local GetCharacterModelFromUserId = require(Package.Thunks.GetCharacterModelFromUserId)
local GetPlayerName = require(Package.Thunks.GetPlayerName)
local InspectAndBuyContext = require(Package.Components.InspectAndBuyContext)
local CloseOverlay = require(Package.Actions.CloseOverlay)
local AvatarExperienceInspectAndBuy = require(CorePackages.Workspace.Packages.AvatarExperienceInspectAndBuy)
local getViewType = AvatarExperienceInspectAndBuy.Utils.getViewType
local InspectAndBuyVersion = AvatarExperienceInspectAndBuy.Enums.InspectAndBuyVersion
local AvatarExperienceFlags = require(CorePackages.Workspace.Packages.AvatarExperienceFlags)

local FFlagEnableInspectAndBuyV2RootFlag = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableInspectAndBuyV2RootFlag
local FFlagAXEnableInspectAndBuyFocusNavigation = AvatarExperienceFlags.FFlagAXEnableInspectAndBuyFocusNavigation
local FFlagAXInspectAndBuyAvatarBackground = AvatarExperienceFlags.FFlagAXInspectAndBuyAvatarBackground

local CachedPolicyService = require(CorePackages.Workspace.Packages.CachedPolicyService)

local FFlagAXEnableNewInspectAndBuyContainer = require(Package.Flags.FFlagAXEnableNewInspectAndBuyContainer)

local OverrideCursorInspectMenu = Symbol.named("OverrideCursorInspectMenu")

local InspectAndBuy = Roact.PureComponent:extend("InspectAndBuy")

function InspectAndBuy:pushMouseIconOverride()
	local lastInputType = UserInputService:GetLastInputType()
	local result = lastInputType.Name:find("Gamepad")

	if result then
		MouseIconOverrideService.push(OverrideCursorInspectMenu, Enum.OverrideMouseIconBehavior.ForceHide)
	else
		MouseIconOverrideService.push(OverrideCursorInspectMenu, Enum.OverrideMouseIconBehavior.ForceShow)
	end
end

function InspectAndBuy:popMouseIconOverride()
	MouseIconOverrideService.pop(OverrideCursorInspectMenu)
end

function InspectAndBuy:configureInputType(input)
	local result = (input or UserInputService:GetLastInputType()).Name:find("Gamepad")

	if result then
		self.state.store:dispatch(SetGamepadEnabled(true))
	else
		self.state.store:dispatch(SetGamepadEnabled(false))
	end
end

function InspectAndBuy:updateView()
	local viewportSize = workspace.CurrentCamera.ViewportSize

	if FFlagAXEnableNewInspectAndBuyContainer then
		self.state.store:dispatch(SetView(getViewType(viewportSize)))
	else
		local v = Constants.View.Wide

		if viewportSize.X < 600 then
			v = Constants.View.Compact
		elseif viewportSize.X > viewportSize.Y and viewportSize.X < 800 then
			v = Constants.View.WideLandscape
		end

		self.state.store:dispatch(SetView(v))
	end
end

function InspectAndBuy:init()
	local playerId = self.props.playerId
	local playerName = self.props.playerName
	local ctx = self.props.ctx
	self.connections = {}
	self.network = self.props.network or Network.new()

	self.analytics = Analytics.new(
		playerId,
		ctx,
		if FFlagEnableInspectAndBuyV2RootFlag then InspectAndBuyVersion.Version2 else InspectAndBuyVersion.Version1
	)

	self.humanoidDescription = self.props.humanoidDescription

	self.analytics.reportOpenInspectMenu()

	self.state = {
		store = Rodux.Store.new(InspectAndBuyReducer, {}, {
			Thunk.middleware({
				[Network] = self.network,
				[Analytics] = self.analytics,
			}),
		}),
		views = {
			[Constants.View.Compact] = CompactView,
			[Constants.View.Wide] = WideView,
			[Constants.View.WideLandscape] = WideLandscapeView,
		},
	}

	self.state.store:dispatch(UpdateStoreId())

	self.state.store:dispatch(SetPlayerName(playerName))
	self.state.store:dispatch(SetLocale(LocalizationService.RobloxLocaleId))

	if playerId then
		self.state.store:dispatch(SetPlayerId(playerId))
	end

	if self.humanoidDescription then
		self.state.store:dispatch(fn(self.humanoidDescription, false))
	end

	function self.onPromptPurchaseFinished(_, player, flag)
		local itemBeingPurchased = self.state.store:getState().itemBeingPurchased

		self.analytics.sendCounter(Constants.Counters.PurchaseFinished)
		if flag and tostring(player) == itemBeingPurchased.itemId then
			if FFlagAXIaBSinglePurchaseUnifiedEvents then
				self.state.store:dispatch(
					ReportPurchaseSuccessUnifiedEvent(
						itemBeingPurchased.itemId,
						itemBeingPurchased.itemType,
						itemBeingPurchased.resalePrice
					)
				)
			else
				self.analytics.reportPurchaseSuccess(itemBeingPurchased.itemType, itemBeingPurchased.itemId)
			end
			self.state.store:dispatch(UpdateOwnedStatus(itemBeingPurchased.itemId, itemBeingPurchased.itemType))

			if itemBeingPurchased.itemType == Constants.ItemType.Asset then
				self.analytics.sendCounter(Constants.Counters.PurchaseSucceededAsset)
			elseif itemBeingPurchased.itemType == Constants.ItemType.Bundle then
				self.analytics.sendCounter(Constants.Counters.PurchaseSucceededBundle)
			else
				self.analytics.sendCounter(Constants.Counters.PurchaseSucceededOther)
			end
		end
		self.state.store:dispatch(SetItemBeingPurchased(nil, nil))
	end
end

function InspectAndBuy:didMount()
	local playerId = self.props.playerId
	self.isMounted = true
	self:updateView()
	self:bindButtonB()
	self:configureInputType()
	self:pushMouseIconOverride()

	if defineFastFlag then
		IxpUtils.logLayerExposure(defineFastString)
	end

	if FFlagEnableConsoleExpControls and Enabled() then
		Service:setHideShortcutBar("InspectAndBuy", true)
	end

	local lastInputTypeChangedConnection = UserInputService.LastInputTypeChanged:Connect(function(lastInputType)
		self:configureInputType(lastInputType)
	end)

	local viewportSizeChangedConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize")
		:Connect(function()
			self:updateView()
		end)

	local robloxLocaleIdChangedConnection = LocalizationService:GetPropertyChangedSignal("RobloxLocaleId")
		:Connect(function()
			self.state.store:dispatch(SetLocale(LocalizationService.RobloxLocaleId))
		end)

	local menuOpenedConnection = GuiService.MenuOpened:Connect(function()
		self:popMouseIconOverride()
		GuiService.SelectedCoreObject = nil
	end)

	local menuClosedConnection = GuiService.MenuClosed:Connect(function()
		self:pushMouseIconOverride()
	end)

	coroutine.wrap(function()
		local isSubjectToChinaPolicies = CachedPolicyService:IsSubjectToChinaPolicies()
		self.state.store:dispatch(SetIsSubjectToChinaPolicies(isSubjectToChinaPolicies))
	end)()

	local promptPurchaseFinishedConnection = MarketplaceService.PromptPurchaseFinished:Connect(self.onPromptPurchaseFinished)

	local promptBundlePurchaseFinishedConnection = MarketplaceService.PromptBundlePurchaseFinished:Connect(self.onPromptPurchaseFinished)

	local changedConnection = self.state.store.changed:connect(function(a, b)
		self:update(a, b)
	end)

	table.insert(self.connections, viewportSizeChangedConnection)
	table.insert(self.connections, robloxLocaleIdChangedConnection)
	table.insert(self.connections, menuOpenedConnection)
	table.insert(self.connections, menuClosedConnection)
	table.insert(self.connections, lastInputTypeChangedConnection)
	table.insert(self.connections, promptPurchaseFinishedConnection)
	table.insert(self.connections, promptBundlePurchaseFinishedConnection)
	table.insert(self.connections, changedConnection)

	local userId = Players.LocalPlayer.UserId
	self.state.store:dispatch(GetCharacterModelFromUserId(userId, true, function(localPlayerModel)
		if self and self.isMounted then
			self.localPlayerModel = localPlayerModel
			local humanoidDescription = localPlayerModel.Humanoid.HumanoidDescription

			if humanoidDescription then
				self.state.store:dispatch(fn(humanoidDescription, true))
			end

			self:setState({ obtainedLocalPlayerModel = true })
		end
	end))

	if playerId then
		self.state.store:dispatch(GetCharacterModelFromUserId(playerId, false, function(playerModel)
			if self and self.isMounted then
				self.playerModel = playerModel
				local humanoidDescription = self.playerModel.Humanoid.HumanoidDescription

				if humanoidDescription then
					local fn2 = if FFlagAXInspectAndBuyAvatarBackground
						then function()
							return self.isMounted
						end
						else nil

					self.state.store:dispatch(fn(humanoidDescription, false, fn2))
				end

				self:setState({ obtainedPlayerModel = true })
			end
		end))

		self.state.store:dispatch(GetPlayerName(playerId))
	end
end

function InspectAndBuy:update(p, p2)
	if not p.visible and p2.visible then
		ContextActionService:UnbindCoreAction("BackButtonInspectMenu")
	elseif p.visible and not p2.visible then
		self:bindButtonB()
	end
end

function InspectAndBuy:willUnmount()
	self.isMounted = false
	for _, connection in pairs(self.connections) do
		connection:disconnect()
	end

	ContextActionService:UnbindCoreAction("BackButtonInspectMenu")
	self:popMouseIconOverride()

	if FFlagEnableConsoleExpControls and Enabled() then
		Service:setHideShortcutBar("InspectAndBuy", false)
	end
end

function InspectAndBuy:render()
	local localPlayerModel = self.localPlayerModel

	if FFlagAXEnableNewInspectAndBuyContainer then
		local createElement = Roact.createElement
		local inspectAndBuyApp = { Name = "InspectAndBuyApp" }
		local roactCreateElement = Roact.createElement

		local props = {}
		local children

		if FFlagAXEnableInspectAndBuyFocusNavigation then
			children = {
				StoreProvider = Roact.createElement(RoactRodux.StoreProvider, {
					store = self.state.store,
				}, {
					Container = Roact.createElement(InspectAndBuyBaseContainer, {
						localPlayerModel = localPlayerModel,
						analytics = self.analytics,
						playerId = if FFlagAXInspectAndBuyAvatarBackground then self.props.playerId else nil,
					}),
				}),
			}
		else
			children = {
				FocusNavigationWrapper = Roact.createElement(
					FocusRoot,
					{ surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay },
					{
						StoreProvider = Roact.createElement(RoactRodux.StoreProvider, {
							store = self.state.store,
						}, {
							Container = Roact.createElement(InspectAndBuyBaseContainer, {
								localPlayerModel = localPlayerModel,
								analytics = self.analytics,
								playerId = if FFlagAXInspectAndBuyAvatarBackground then self.props.playerId else nil,
							}),
						}),
					}
				),
			}
		end

		local children2 = {
			CoreScriptsRootProvider = roactCreateElement(
				CoreScriptsRootProvider,
				props,
				children
			),
		}
		return createElement("Folder", inspectAndBuyApp, children2)
	end

	return Roact.createElement(InspectAndBuyContext.Provider, { value = self.state.views }, {
		StoreProvider = Roact.createElement(RoactRodux.StoreProvider, { store = self.state.store }, {
			ThemeProvider = renderWithCoreScriptsStyleProvider({
				CursorProvider = Roact.createElement(SelectionCursorProvider, {}, {
					Container = Roact.createElement(Container, {
						localPlayerModel = localPlayerModel,
					}),
				}),
			}),
		}),
	})
end

function InspectAndBuy:bindButtonB()
	ContextActionService:BindCoreAction(
		"BackButtonInspectMenu",
		function(_, userInputState, input)
			if userInputState == Enum.UserInputState.End and input.KeyCode == Enum.KeyCode.ButtonB then
				local state = self.state.store:getState()
				local viewingDetails = state.detailsInformation.viewingDetails

				if state.overlay and state.overlay.overlay ~= nil then
					self.state.store:dispatch(CloseOverlay())
				elseif viewingDetails then
					self.state.store:dispatch(SetDetailsInformation(false, nil))
					self.state.store:dispatch(SetTryingOnInfo(false, nil))
				else
					GuiService:CloseInspectMenu()
				end
			elseif
				userInputState == Enum.UserInputState.Begin and input.KeyCode == Enum.KeyCode.Escape
				or input.KeyCode == Enum.KeyCode.ButtonStart
			then
				GuiService:CloseInspectMenu()
				return Enum.ContextActionResult.Pass
			end

			return Enum.ContextActionResult.Sink
		end,
		false,
		Enum.KeyCode.ButtonB,
		Enum.KeyCode.Escape,
		Enum.KeyCode.ButtonStart
	)
end

return InspectAndBuy