local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local MarketplaceService = game:GetService("MarketplaceService")

local parent = AvatarExperienceInspectAndBuy.Parent
local tutils = require(parent.tutils)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local ReactUtils = require(parent.ReactUtils)
local useEventConnection = ReactUtils.useEventConnection
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local VerifiedBadges = require(parent.VerifiedBadges)
local Localization = require(parent.Localization)

local FFlagAXInspectAndBuyAvatarBackground = require(parent.AvatarExperienceFlags).FFlagAXInspectAndBuyAvatarBackground
local useLocalization = Localization.Hooks.useLocalization
local ItemSelectionStoreContext = require(AvatarExperienceInspectAndBuy.Contexts.ItemSelectionStoreContext)
local useItemSelectionStore = ItemSelectionStoreContext.useItemSelectionStore

local ResponsivePanelLayout = require(AvatarExperienceInspectAndBuy.Components.Common.ResponsivePanelLayout)
local AvatarItemsViewLayout = require(AvatarExperienceInspectAndBuy.Components.ItemsView.AvatarItemsViewLayout)
local ItemDetailsLayout = require(AvatarExperienceInspectAndBuy.Components.ItemDetails.ItemDetailsLayout)
local ViewportLayout = require(AvatarExperienceInspectAndBuy.Components.ItemsView.ViewportLayout)
local ViewType = require(AvatarExperienceInspectAndBuy.Enums.ViewType)
local Types = require(AvatarExperienceInspectAndBuy.Types)
local useRemoteBulkPurchaseEvent = require(AvatarExperienceInspectAndBuy.Hooks.useRemoteBulkPurchaseEvent)
local BuyActionBar = require(AvatarExperienceInspectAndBuy.Components.Common.BuyActionBar)
local getItemThumbnailUrl = require(AvatarExperienceInspectAndBuy.Utils.getItemThumbnailUrl)
local usePurchaseButtonProps = require(AvatarExperienceInspectAndBuy.Components.usePurchaseButtonProps)
local useInspectPlayer = require(AvatarExperienceInspectAndBuy.Hooks.useInspectPlayer)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local formatNumber = require(AvatarExperienceInspectAndBuy.Utils.formatNumber)

local function selectView(p)
	return p.view
end

local function selectInspectPreviewDetails(p)
	return p.avatarPreviewDetails
end

local function shouldRenderSecondPanel(view, selectedItem): boolean -- 1 equivalent call inferred from this helper
	if view == ViewType.WideLandscape then
		return true
	elseif view == ViewType.Wide or view == ViewType.Compact then
		return not selectedItem
	end
	return false
end

local panelConfigs = {
	[ViewType.WideLandscape] = {
		tag = "size-full row align-y-center align-x-center",
		layoutOrder = { first = 1, second = 2 },
		panelSizes = {
			first = UDim2.new(0.65, 0, 1, 0),
			second = UDim2.new(0.35, 0, 1, 0),
		},
		showRightBorder = true,
	},
	[ViewType.Wide] = {
		tag = "size-full col align-y-center align-x-center",
		layoutOrder = { first = 2, second = 1 },
		panelSizes = {
			first = UDim2.new(1, 0, 0.65, 0),
			second = UDim2.new(1, 0, 0.35, 0),
		},
		showRightBorder = false,
	},
	[ViewType.Compact] = {
		tag = "size-full col align-y-center align-x-center",
		layoutOrder = { first = 2, second = 1 },
		panelSizes = {
			first = UDim2.new(1, 0, 0.7, 0),
			second = UDim2.new(1, 0, 0.3, 0),
		},
		showRightBorder = false,
	},
}

local function useResponsivePanelLayoutProps(data)
	local view = useSelector(selectView, tutils.deepEqual)
	local isWideLandscape = view == ViewType.WideLandscape
	local selectedItem, setSelectedItem = React.useState(nil)
	local tryOnState, setTryOnState = React.useState({
		isTryOnEnabled = false,
		tryOnItem = {},
	})
	local result = useSelector(selectInspectPreviewDetails, tutils.deepEqual)
	local items = result.items
	local onBulkPurchase, v, v2 = useRemoteBulkPurchaseEvent(items, data.analytics)
	local inspectPlayer = useInspectPlayer()
	local formattedNumber = formatNumber(v2)
	local tokens = useTokens()

	local itemSelectionStore = useItemSelectionStore()

	local ref = React.useRef(nil)
	local ref2 = React.useRef(0)

	local localizedStrings = useLocalization({
		bulkPurchaseButtonText = "Feature.Catalog.Label.BuyItems",
		headerText = if inspectPlayer.hasVerifiedBadge
			then {
				"InGame.InspectMenu.Label.VerifiedAvatar",
				PLAYER_NAME = inspectPlayer.playerName,
				VERIFIED_BADGE = VerifiedBadges.emoji.verified,
			}
			else {
				"InGame.InspectMenu.Label.Avatar",
				PLAYER_NAME = inspectPlayer.playerName,
			},

		totalItems = if items
			then {
				"Feature.Catalog.Feature.Catalog.Label.TotalItemsParenthesis",
				itemCount = #items,
			}
			else nil,
		total = "Feature.Catalog.Label.TotalUnformatted",
	})

	local onToggleTryOn = React.useCallback(function(p)
		setTryOnState(function(p2)
			local tryOnItem = p
			local isTryOnEnabled = not p2.isTryOnEnabled

			if isTryOnEnabled then
				data.analytics.reportTryOnButtonClicked(p.itemType, p.itemId)
			end

			if not isTryOnEnabled then
				tryOnItem = {}
			end
			return { isTryOnEnabled = isTryOnEnabled, tryOnItem = tryOnItem }
		end)
	end, { data.analytics })

	local buyActionBarProps = usePurchaseButtonProps({
		purchaseButtonText = localizedStrings.bulkPurchaseButtonText,
		onBulkPurchase = onBulkPurchase,
		isDisabled = not v,
		selectedItem = selectedItem,
		localizedStrings = localizedStrings,
		formattedTotalPrice = formattedNumber,
		onPromptPurchase = data.onPromptPurchase,
	})

	useEventConnection(MarketplaceService.PromptBulkPurchaseFinished, data.onBulkPurchaseFinished)

	React.useEffect(function()
		if ref.current then
			ref.current.CanvasPosition = Vector2.new(0, ref2.current)
		end
	end, { selectedItem })

	React.useEffect(function()
		if selectedItem then
			data.onItemDetailsOpened(selectedItem)
		end
	end, { selectedItem, data.onItemDetailsOpened })

	local onInspectMenuClosed = React.useCallback(function()
		itemSelectionStore.clearAll()
		data.onInspectMenuClosed()
	end, { itemSelectionStore, data.onInspectMenuClosed })

	local function renderFirstPanel()
		if selectedItem then
			return (React.createElement(ItemDetailsLayout, {
				itemDetailsViewProps = {
					view = view,
					item = selectedItem,
					onItemDetailsClosed = function()
						setSelectedItem(nil)
						setTryOnState({
							isTryOnEnabled = false,
							tryOnItem = {},
						})
					end,
					onToggleFavorite = data.onToggleFavorite,
					openAttributionOverlay = data.openAttributionOverlay,
					purchaseButtonProps = if view == ViewType.Wide then buyActionBarProps.purchaseButtonProps else nil,
					onToggleTryOn = onToggleTryOn,
					renderTryOnViewport = data.renderTryOnViewport,
					tryOnState = tryOnState,
					localPlayerModel = data.localPlayerModel,
					formatNumber = formatNumber,
				},
				buyActionBarProps = buyActionBarProps,
				view = view,
			}))
		end
		return (React.createElement(AvatarItemsViewLayout, {
			view = view,
			items = items,
			headerText = localizedStrings.headerText,
			onInspectMenuClosed = onInspectMenuClosed,
			onItemCardActivated = function(p)
				if ref.current then
					ref2.current = ref.current.CanvasPosition.Y
				end
				setSelectedItem(p)
			end,
			subheaderText = {
				leftSlotLabel = localizedStrings.totalItems or "",
				rightSlotPrice = formattedNumber,
			},
			buyActionBarProps = buyActionBarProps,
			ref = ref,
		}))
	end

	local avatarBackgroundImageUrl =
		if FFlagAXInspectAndBuyAvatarBackground and not selectedItem then data.avatarBackgroundImageUrl else nil

	local function fn()
		return React.createElement(ViewportLayout, {
			view = view,
			thumbnailUrl = if selectedItem
				then getItemThumbnailUrl(selectedItem) or ""
				else "rbxthumb://type=Avatar&id=" .. tostring(inspectPlayer.playerId) .. "&w=420&h=420",
			backButtonProps = {
				onBackButtonClick = if selectedItem
					then function()
						setSelectedItem(nil)
					end
					else data.onInspectMenuClosed,
			},
			viewportProps = {
				ScaleType = Enum.ScaleType.Crop,
				Size = if isWideLandscape then UDim2.new(1, 0, 0, 0) else UDim2.new(1, 0, 1, 0),
				AspectRatio = 1,
			},
			buyActionBarProps = buyActionBarProps,
			Size = UDim2.new(1, 0, 1, 0),
			renderTryOnViewport = data.renderTryOnViewport,
			tryOnState = tryOnState,
			backgroundImageUrl = avatarBackgroundImageUrl,
			thumbnailPadding = if selectedItem then {
					left = UDim.new(0, tokens.Padding.XXLarge),
					right = UDim.new(0, tokens.Padding.XXLarge),
					top = UDim.new(0, tokens.Padding.XXLarge),
					bottom = UDim.new(0, tokens.Padding.XXLarge),
				}
				elseif avatarBackgroundImageUrl then { top = UDim.new(0, tokens.Padding.Medium) }
				else nil,
		})
	end

	return {
		view = view,
		renderFirstPanel = renderFirstPanel,
		renderSecondPanel = if shouldRenderSecondPanel(view, selectedItem) then fn else nil, -- inferred equivalent call
		panelConfig = panelConfigs[view] or panelConfigs[ViewType.Wide],
	}
end

return useResponsivePanelLayoutProps