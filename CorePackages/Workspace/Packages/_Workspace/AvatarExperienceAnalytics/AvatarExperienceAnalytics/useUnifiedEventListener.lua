local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local CollectionService = game:GetService("CollectionService")
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local sendUnifiedEventLogForInstance = require(script.Parent.sendUnifiedEventLogForInstance)
local UnifiedEventLogConstants = require(script.Parent.UnifiedEventLogConstants)
local UnifiedEventLogEnums = require(script.Parent.UnifiedEventLogEnums)
local UnifiedEventTypes = require(script.Parent.Generated.UnifiedEventTypes)
local resolveClickSurface = require(script.Parent.resolveClickSurface)
local applyClickStampFieldOverrides = require(script.Parent.applyClickStampFieldOverrides)
local UnifiedEventLoggingUtils = require(AvatarExperienceAnalytics.Utils.UnifiedEventLoggingUtils)
local getDeferredPurchaseSourceTile = require(AvatarExperienceAnalytics.Utils.getDeferredPurchaseSourceTile)
local UnifiedSelectionListStore = require(AvatarExperienceAnalytics.Store.UnifiedSelectionListStore)
local LastDeferredSingleItemStore = require(AvatarExperienceAnalytics.Store.LastDeferredSingleItemStore)
local CartIdService = require(AvatarExperienceAnalytics.Lib.CartIdService)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local useSelectorSignal = AvatarExperienceCommon.Hooks.useSelectorSignal
local selectSearchKeyword = AvatarExperienceCommon.State.Selectors.selectSearchKeyword
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local Signals = require(parent.Signals)
local UnifiedEventEnums = require(parent.UnifiedEventEnums)
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute

local AvatarScreenProperties = AvatarExperienceNavigation.AvatarRoute.AvatarScreenProperties
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMISEnableMultiShoppingUnifiedEvents = AvatarExperienceFlags.FFlagAXMISEnableMultiShoppingUnifiedEvents
local FFlagAXUnifiedImpressionsOnThumbnail = AvatarExperienceFlags.FFlagAXUnifiedImpressionsOnThumbnail
local FFlagAXFixSingleItemPurchaseWidgetLogging = AvatarExperienceFlags.FFlagAXFixSingleItemPurchaseWidgetLogging
local FFlagAXFixSearchPurchaseSurface = AvatarExperienceFlags.FFlagAXFixSearchPurchaseSurface
local FFlagAXSkipTapDetection = AvatarExperienceFlags.FFlagAXSkipTapDetection

local function markLastActivated(instance)
	local instances = CollectionService:GetTagged(UnifiedEventLogConstants.LAST_ACTIVATED_TAG_NAME)
	for _, instance2 in instances do
		CollectionService:RemoveTag(instance2, UnifiedEventLogConstants.LAST_ACTIVATED_TAG_NAME)
	end

	CollectionService:AddTag(instance, UnifiedEventLogConstants.LAST_ACTIVATED_TAG_NAME)
end

local function markSelectionListStatus(object, attribute: boolean, p)
	local attributes = object:GetAttributes()

	if FFlagAXMISEnableMultiShoppingUnifiedEvents then
		for k, attribute2 in UnifiedEventLoggingUtils.getScreenSize(object) do
			attributes[UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. k] = attribute2
		end

		for k, attribute2 in UnifiedEventLoggingUtils.getElementSizeAndPosition(object) do
			attributes[UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. k] = attribute2
		end
	end

	if FFlagAXFixSearchPurchaseSurface and not attribute then
		local text = UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "surface"
		if attributes[text] == nil then
			local clickSurface = resolveClickSurface(object, if p then p.current else nil)
			if clickSurface ~= nil then
				attributes[text] = clickSurface
			end
		end
	end

	if attribute then
		UnifiedSelectionListStore.removeFromSelectionList(attributes)
	else
		UnifiedSelectionListStore.addToSelectionList(attributes)
	end
end

local function getChildButton(button)
	if not button then
		return nil
	end

	if button:IsA("TextButton") or button:IsA("ImageButton") or button:IsA("GuiButton") then
		return button
	end
	for _, _ in button:GetDescendants() do
		if button:IsA("TextButton") or button:IsA("ImageButton") or button:IsA("GuiButton") then
			return button
		end
	end

	return nil
end

local function AnalyticsMetadataSelector(p)
	return p.AvatarExperience.AnalyticsMetadata
end

local function fn(p, p2) -- 2 equivalent calls inferred from this helper
	React.useEffect(function()
		local connections = ({})

		connections.instanceAdded = CollectionService:GetInstanceAddedSignal(UnifiedEventLogConstants.TAG_NAME)
			:Connect(function(instance)
				local childButton = getChildButton(instance)
				if childButton then
					local activatedConnection = childButton.Activated:Connect(function()
						local attributes = instance:GetAttributes()

						if
							FFlagAXSkipTapDetection
							and attributes[UnifiedEventLogConstants.SKIP_TAP_DETECTION] == true
						then
							return
						end
						if attributes[UnifiedEventLogConstants.HAS_DEFERRED_ACTION] then
							markLastActivated(instance)
						end

						if
							FFlagAXMISEnableMultiShoppingUnifiedEvents
							and attributes[UnifiedEventLogConstants.HAS_DEFERRED_ACTION]
							and attributes[UnifiedEventLogConstants.IS_SELECTED] ~= nil
						then
							markSelectionListStatus(
								instance,
								attributes[UnifiedEventLogConstants.IS_SELECTED],
								if FFlagAXFixSearchPurchaseSurface then p2 else nil
							)
						end

						if
							FFlagAXFixSingleItemPurchaseWidgetLogging
							and FFlagAXMISEnableMultiShoppingUnifiedEvents
							and attributes[UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "action"] == UnifiedEventLogEnums.MarketplaceUnifiedAction.PURCHASE_ATTEMPT
						then
							local deferredPurchaseSourceTile = getDeferredPurchaseSourceTile(
								CollectionService:GetTagged(UnifiedEventLogConstants.TAG_NAME),
								instance,
								attributes[UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "itemId"],
								attributes[UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "itemType"]
							) or instance
							local attributes2 = deferredPurchaseSourceTile:GetAttributes()

							for k, attribute in UnifiedEventLoggingUtils.getScreenSize(
								deferredPurchaseSourceTile
							) do
								attributes2[UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. k] = attribute
							end

							for k, attribute in UnifiedEventLoggingUtils.getElementSizeAndPosition(
								deferredPurchaseSourceTile
							) do
								attributes2[UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. k] = attribute
							end
							LastDeferredSingleItemStore.setSnapshot(attributes2)
						end

						local joined = {}
						if p then
							joined = Cryo.Dictionary.join(p.getAnalyticsMetadata(false), {
								keyword = p.getSearchKeyword(false),
							})
						end

						if FFlagAXUnifiedImpressionsOnThumbnail then
							local attribute = instance:GetAttribute(
								UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "surface"
							)
							local clickSurface = resolveClickSurface(
								instance,
								if p2 then p2.current else nil
							)
							if clickSurface ~= nil then
								joined.surface = clickSurface
							end
							local v = if attribute ~= nil then attribute else clickSurface
							if v ~= UnifiedLoggingSurface.SEARCH_RESULTS then
								joined.keyword = nil
							end
						elseif p2 and p2.current and p2.current.current then
							local avatarScreenProperty = AvatarScreenProperties[p2.current.opaque.name]
							if avatarScreenProperty and avatarScreenProperty.analyticsData then
								joined.surface = avatarScreenProperty.analyticsData.unifiedLoggingSurface
							end
						end

						if
							FFlagAXMISEnableMultiShoppingUnifiedEvents
							and attributes[UnifiedEventLogConstants.HAS_DEFERRED_ACTION]
						then
							joined.cartId = CartIdService.getCartId()
						end

						if FFlagAXUnifiedImpressionsOnThumbnail then
							joined = applyClickStampFieldOverrides(joined, attributes)
						end

						sendUnifiedEventLogForInstance(instance, joined, {
							includeScreenSize = true,
							includeElementSizeAndPosition = true,
						})
					end)

					connections[instance] = activatedConnection
				end
			end)

		connections.instanceRemoved = CollectionService:GetInstanceRemovedSignal(UnifiedEventLogConstants.TAG_NAME)
			:Connect(function(instance)
				local connection = connections[instance]
				if connection then
					connection:Disconnect()
				end

				connections[instance] = nil
			end)

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end

			connections = {}
		end
	end, {})
end

local function useUnifiedEventListener()
	local getAnalyticsMetadata = useSelectorSignal(AnalyticsMetadataSelector)
	local getSearchKeyword = useSelectorSignal(selectSearchKeyword)

	local current = useAvatarRoute()
	local ref = React.useRef(current)
	React.useEffect(function()
		ref.current = current
	end, { current })

	fn({ -- inferred equivalent call
		getAnalyticsMetadata = getAnalyticsMetadata,
		getSearchKeyword = getSearchKeyword,
	}, ref)
end

local function useUnifiedEventListenerInExperience()
	fn(nil) -- inferred equivalent call
end

return {
	useUnifiedEventListener = useUnifiedEventListener,
	useUnifiedEventListenerInExperience = useUnifiedEventListenerInExperience,
}