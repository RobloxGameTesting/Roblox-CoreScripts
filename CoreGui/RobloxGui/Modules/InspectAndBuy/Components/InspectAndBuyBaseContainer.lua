local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local CoreGui = game:GetService("CoreGui")
local Package = script.Parent.Parent
local React = require(CorePackages.Packages.React)
local AvatarExperienceFlags = require(CorePackages.Workspace.Packages.AvatarExperienceFlags)
local AvatarViewport = require(Package.Components.AvatarViewport)
local AvatarExperienceInspectAndBuy = require(CorePackages.Workspace.Packages.AvatarExperienceInspectAndBuy)
local AvatarExperienceTimedOptions = require(CorePackages.Workspace.Packages.AvatarExperienceTimedOptions)
local PopoverFocusRestorationContext = AvatarExperienceTimedOptions.PopoverFocusRestorationContext
local useViewBreakpoints = AvatarExperienceInspectAndBuy.Hooks.useViewBreakpoints
local ResponsivePanelLayout = AvatarExperienceInspectAndBuy.Components.ResponsivePanelLayout
local useResponsivePanelLayoutProps = AvatarExperienceInspectAndBuy.Hooks.useResponsivePanelLayoutProps
local applyTryOnItemToHumanoidDescription = AvatarExperienceInspectAndBuy.Utils.applyTryOnItemToHumanoidDescription
local useInspectAndBuyFocusNavigation = AvatarExperienceInspectAndBuy.Hooks.useInspectAndBuyFocusNavigation
local buildBulkPurchaseAnalyticsPayload = AvatarExperienceInspectAndBuy.Utils.buildBulkPurchaseAnalyticsPayload

local UpdateBulkPuchaseResults = require(Package.Actions.UpdateBulkPuchaseResults)
local GetProductInfo = require(Package.Thunks.GetProductInfo)
local GetFavoriteForAsset = require(Package.Thunks.GetFavoriteForAsset)
local GetFavoriteForBundle = require(Package.Thunks.GetFavoriteForBundle)
local CreateFavoriteForAsset = require(Package.Thunks.CreateFavoriteForAsset)
local DeleteFavoriteForAsset = require(Package.Thunks.DeleteFavoriteForAsset)
local CreateFavoriteForBundle = require(Package.Thunks.CreateFavoriteForBundle)
local DeleteFavoriteForBundle = require(Package.Thunks.DeleteFavoriteForBundle)
local PromptPurchase = require(Package.Thunks.PromptPurchase)
local GetItemDetails = require(Package.Thunks.GetItemDetails)
local GetPlusExclusiveItemDetails = require(Package.Thunks.GetPlusExclusiveItemDetails)
local RoactUtils = require(CorePackages.Workspace.Packages.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local AvatarExperienceModel = require(CorePackages.Workspace.Packages.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

local OpenOverlay = require(Package.Actions.OpenOverlay)
local Overlay = require(Package.Enums.Overlay)
local ComponentsOverlay = require(Package.Components.Overlay)

local useUnifiedEventListenerInExperience = require(CorePackages.Workspace.Packages.AvatarExperienceAnalytics).useUnifiedEventListener.useUnifiedEventListenerInExperience

local Signals = require(CorePackages.Packages.Signals)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local useSignalState = SignalsReact.useSignalState
local AvatarBackground = require(CorePackages.Workspace.Packages.DataHydration.AvatarBackground)

local Foundation = require(CorePackages.Packages.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Modules = CoreGui.RobloxGui.Modules
local Theme = require(Modules.Settings.Theme)
local Constants = require(Modules.TopBar.Constants)
local tutils = require(CorePackages.Packages.tutils)

local defineFastFlag = game:DefineFastFlag("EnableAvatarViewportAutoRotation", false)

local cameraFieldOfView = game:DefineFastInt("AXViewportCameraFieldOfView", 68)
local FFlagAXEnableBatchItemDetailsFetchV2 = AvatarExperienceFlags.FFlagAXEnableBatchItemDetailsFetchV2
local FFlagAXEnableInspectAndBuyFocusNavigation = AvatarExperienceFlags.FFlagAXEnableInspectAndBuyFocusNavigation
local FFlagAXInspectAndBuyAvatarBackground = AvatarExperienceFlags.FFlagAXInspectAndBuyAvatarBackground
local FFlagAXIaBPlusExclusiveUpsell = AvatarExperienceFlags.FFlagAXIaBPlusExclusiveUpsell
local RobloxSubscriptionPurchaseApp = require(CorePackages.Workspace.Packages.RobloxSubscriptionPurchaseApp)
local ItemSelectionStoreContext = AvatarExperienceInspectAndBuy.Contexts.ItemSelectionStoreContext
local Provider = ItemSelectionStoreContext.Provider
local useItemSelectionStore = ItemSelectionStoreContext.useItemSelectionStore

local function fn(p)
	return p.assets
end

local function fn2(p)
	return p.collectibleResellableInstances
end

local function fn3(p)
	return p.bundles
end

local function useAvatarBackgroundImageUrl(playerId: number?)
	local computed = React.useMemo(function()
		local fetchAvatarBackground = if playerId ~= nil
			then AvatarBackground.getAvatarBackgroundStore(false).getAndFetchAvatarBackground(playerId)
			else nil

		return Signals.createComputed(function(p)
			local data = fetchAvatarBackground and fetchAvatarBackground.data(p)
			local assetId = data and data.assetId
			return if assetId then AvatarBackground.getAvatarBackgroundImageUrl(assetId) else nil
		end)
	end, { playerId })
	return useSignalState(computed)
end

local function useRefetchPlusExclusiveItemsOnSubscriptionChange(assetsMap, dispatch)
	local current = useSignalState(RobloxSubscriptionPurchaseApp.RobloxSubscriptionSignals.get().getHasRobloxSubscription)

	local ref = React.useRef(current)

	React.useEffect(function()
		if ref.current == current or assetsMap == nil then
			return
		end
		local keys = {}
		for key, asset in assetsMap do
			if asset.isPlusExclusive then
				table.insert(keys, key)
			end
		end
		ref.current = current
		if #keys > 0 then
			dispatch(GetPlusExclusiveItemDetails(keys))
		end
	end, { current, assetsMap, dispatch })
end

local function InspectAndBuyBaseContainer(props)
	local viewBreakpoints = useViewBreakpoints(Constants.TopBarHeight)
	local tokens = useTokens()
	local dispatch = useDispatch()

	local itemSelectionStore = useItemSelectionStore()
	local signalState = useSignalState(itemSelectionStore.getItemDataMap)

	local assetsMap = useSelector(fn, tutils.deepEqual)
	local collectibleResellableInstances = useSelector(fn2, tutils.deepEqual)
	local bundlesMap = useSelector(fn3, tutils.deepEqual)

	local avatarBackgroundImageUrl
	if FFlagAXInspectAndBuyAvatarBackground then
		avatarBackgroundImageUrl = useAvatarBackgroundImageUrl(props.playerId)
	end

	if FFlagAXIaBPlusExclusiveUpsell then
		useRefetchPlusExclusiveItemsOnSubscriptionChange(assetsMap, dispatch)
	end

	local onInspectMenuClosed = React.useCallback(function()
		GuiService:CloseInspectMenu()
	end, {})

	local onBulkPurchaseFinished = React.useCallback(
		function(_, _, p)
			dispatch(UpdateBulkPuchaseResults(p))

			for _, item in p.Items do
				if item.status == Enum.MarketplaceItemPurchaseStatus.Success then
					local isAvatarAsset = item.type == Enum.MarketplaceProductType.AvatarAsset
					local id = item.id
					local v = if isAvatarAsset then Enum.AvatarItemType.Asset else Enum.AvatarItemType.Bundle
					local itemType = if isAvatarAsset then ItemTypeEnum.Asset else ItemTypeEnum.Bundle

					local storedData = signalState[tostring(id)]
					local bulkPurchaseAnalyticsPayload = buildBulkPurchaseAnalyticsPayload({
						itemId = tostring(id),
						itemType = itemType,
						assetsMap = assetsMap,
						bundlesMap = bundlesMap,
						collectibleResellableInstances = collectibleResellableInstances,
						storedData = storedData,
					})
					if bulkPurchaseAnalyticsPayload then
						props.analytics.reportPurchaseSuccessUnifiedEvent(itemType, id, bulkPurchaseAnalyticsPayload)
					end
					dispatch(GetItemDetails(id, v))
				end
			end
		end,
		{
			dispatch,
			assetsMap,
			bundlesMap,
			collectibleResellableInstances,
			signalState,
			props.analytics.reportPurchaseSuccessUnifiedEvent,
		}
	)

	local onItemDetailsOpened = React.useCallback(function(p)
		if p.itemType == ItemTypeEnum.Asset then
			dispatch(GetFavoriteForAsset(p.id))
			dispatch(GetProductInfo(p.id))

			if FFlagAXEnableBatchItemDetailsFetchV2 then
				dispatch(GetItemDetails(p.id, Enum.AvatarItemType.Asset))
			end
		elseif p.itemType == ItemTypeEnum.Bundle then
			dispatch(GetFavoriteForBundle(p.id))
		end
	end, { dispatch })

	local onToggleFavorite = React.useCallback(function(p, flag: boolean)
		if p.itemType == ItemTypeEnum.Asset then
			if flag then
				dispatch(DeleteFavoriteForAsset(p.id))
			else
				dispatch(CreateFavoriteForAsset(p.id))
			end
		elseif p.itemType == ItemTypeEnum.Bundle then
			if flag then
				dispatch(DeleteFavoriteForBundle(p.id))
			else
				dispatch(CreateFavoriteForBundle(p.id))
			end
		end
	end, { dispatch })

	local openAttributionOverlay = React.useCallback(function(p)
		dispatch(OpenOverlay(Overlay.AttributionTraversal, p))
	end, { dispatch })

	local function onPromptPurchase(player, p, p2, p3, p4, p5, p6)
		dispatch(
			PromptPurchase(
				player,
				p,
				p2,
				p3,
				p4,
				p5,
				p6
			)
		)
	end

	local renderTryOnViewport = React.useCallback(function(p)
		if props.localPlayerModel and props.localPlayerModel.Humanoid then
			local humanoid = props.localPlayerModel.Humanoid
			local humanoidDescriptionClone = humanoid.HumanoidDescription:Clone()
			applyTryOnItemToHumanoidDescription(p, humanoidDescriptionClone)
			return React.createElement(AvatarViewport, {
				size = UDim2.new(1, 0, 1, 0),
				position = UDim2.new(0.5, 0, 0.5, 0),
				humanoidDescription = humanoidDescriptionClone,
				model = props.localPlayerModel,
				visible = true,
				backgroundTransparency = 1,
				disableAutoRotation = not defineFastFlag,
				offsetOptions = {
					defaultCameraOffset = CFrame.new(0, 0.5, -5),
					toolOffset = CFrame.new(0, 2, -8),
				},
				cameraFieldOfView = cameraFieldOfView,
				resetCameraAndAutoRotationOnModelChange = true,
			})
		end
		return nil
	end, { props.localPlayerModel })

	local responsivePanelLayoutProps = useResponsivePanelLayoutProps({
		onInspectMenuClosed = onInspectMenuClosed,
		onBulkPurchaseFinished = onBulkPurchaseFinished,
		onItemDetailsOpened = onItemDetailsOpened,
		onToggleFavorite = onToggleFavorite,
		openAttributionOverlay = openAttributionOverlay,
		onPromptPurchase = onPromptPurchase,
		renderTryOnViewport = renderTryOnViewport,
		localPlayerModel = props.localPlayerModel,
		analytics = props.analytics,
		avatarBackgroundImageUrl = avatarBackgroundImageUrl,
	})

	useUnifiedEventListenerInExperience()

	if FFlagAXEnableInspectAndBuyFocusNavigation then
		local inspectAndBuyFocusNavigation = useInspectAndBuyFocusNavigation()

		local inspectAndBuyContent = React.createElement("Frame", {
			ref = inspectAndBuyFocusNavigation.setFocusRef,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			SelectionGroup = inspectAndBuyFocusNavigation.focusNavigationProps.SelectionGroup,
			SelectionBehaviorDown = inspectAndBuyFocusNavigation.focusNavigationProps.SelectionBehaviorDown,
			SelectionBehaviorLeft = inspectAndBuyFocusNavigation.focusNavigationProps.SelectionBehaviorLeft,
			SelectionBehaviorRight = inspectAndBuyFocusNavigation.focusNavigationProps.SelectionBehaviorRight,
			SelectionBehaviorUp = inspectAndBuyFocusNavigation.focusNavigationProps.SelectionBehaviorUp,
		}, {
			Content = React.createElement(Foundation.View, {
				Size = viewBreakpoints.OverlaySize,
				Position = viewBreakpoints.OverlayPosition,
				backgroundStyle = tokens.Color.Common.Shadow,
				stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
				onActivated = function()
					GuiService:CloseInspectMenu()
				end,
			}, {
				ContainerView = React.createElement(Foundation.View, {
					AnchorPoint = viewBreakpoints.ContainerAnchorPoint,
					ClipsDescendants = true,
					Size = viewBreakpoints.ContainerSize,
					Position = viewBreakpoints.ContainerPosition,
					backgroundStyle = {
						Color3 = Theme.color("MenuContainer"),
						Transparency = Theme.transparency("MenuContainer", 1) * GuiService.PreferredTransparency,
					},
					stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
					onActivated = function() end,
				}, {
					UICorner = React.createElement("UICorner", {
						CornerRadius = Theme.DefaultCornerRadius,
					}),
					ResponsivePanelLayout = React.createElement(ResponsivePanelLayout, responsivePanelLayoutProps),
				}),
				Overlay = React.createElement(ComponentsOverlay),
			}),
		})

		return (React.createElement(
			PopoverFocusRestorationContext.Provider,
			{ value = true },
			{ InspectAndBuyContent = inspectAndBuyContent }
		))
	end
	return (React.createElement(Foundation.View, {
		Size = viewBreakpoints.OverlaySize,
		Position = viewBreakpoints.OverlayPosition,
		backgroundStyle = tokens.Color.Common.Shadow,
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		onActivated = function()
			GuiService:CloseInspectMenu()
		end,
	}, {
		ContainerView = React.createElement(Foundation.View, {
			AnchorPoint = viewBreakpoints.ContainerAnchorPoint,
			ClipsDescendants = true,
			Size = viewBreakpoints.ContainerSize,
			Position = viewBreakpoints.ContainerPosition,
			backgroundStyle = {
				Color3 = Theme.color("MenuContainer"),
				Transparency = Theme.transparency("MenuContainer", 1) * GuiService.PreferredTransparency,
			},
			stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
			onActivated = function() end,
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = Theme.DefaultCornerRadius }),
			ResponsivePanelLayout = React.createElement(ResponsivePanelLayout, responsivePanelLayoutProps),
		}),
		Overlay = React.createElement(ComponentsOverlay),
	}))
end

local function InspectAndBuyBaseContainerWithSignalsProvider(props)
	return React.createElement(Provider, {}, {
		Inner = React.createElement(InspectAndBuyBaseContainer, props),
	})
end

return InspectAndBuyBaseContainerWithSignalsProvider