local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Localization = require(parent.Localization)
local SharedFlags = require(parent.SharedFlags)
local SignalsReact = require(parent.SignalsReact)

local LocalizationService = game:GetService("LocalizationService")

local useLocalization = Localization.Hooks.useLocalization
local useSignalState = SignalsReact.useSignalState

local createAppActiveDurationTimer = require(Moments.Analytics.createAppActiveDurationTimer)
local useAvatarLook = require(Moments.Hooks.useAvatarLook)
local FeedContext = require(Moments.Components.Feed.FeedContext)
local MomentContext = require(script.Parent.Parent.MomentContext)
local SignalActionType = require(Moments.Enums.SignalActionType)
local useMomentsHost = require(Moments.MomentsHostContext).useMomentsHost

local AvatarActionBar = require(script.Parent.AvatarActionBar)

local FFlagAXEnableUnifiedLoggingAvatarMoment = SharedFlags.FFlagAXEnableUnifiedLoggingAvatarMoment
local FFlagMomentsAvatarRecommendationActions = SharedFlags.FFlagMomentsAvatarRecommendationActions
local FFlagMomentsRenderAvatarPostsInFeed = SharedFlags.FFlagMomentsRenderAvatarPostsInFeed
local FFlagMomentsHideUnavailableAvatarActionBar = require(Moments.Flags.FFlagMomentsHideUnavailableAvatarActionBar)
local FFlagMomentsAvatarActionBarOutfitThumbnail = require(Moments.Flags.FFlagMomentsAvatarActionBarOutfitThumbnail)

local function getLookThumbnail(lookId: string): string -- 1 equivalent call inferred from this helper
	return `rbxthumb://type=Look&id={lookId}&w={150}&h={150}`
end

local function getOutfitThumbnail(id: number): string -- 1 equivalent call inferred from this helper
	return `rbxthumb://type=Outfit&id={id}&w={150}&h={150}&includeBackground=true`
end

local function useAvatarActionBarViewModel(guiObject)
	local store = MomentContext.useMoment().store
	local data = store.getData(false)
	local outfit = if FFlagMomentsRenderAvatarPostsInFeed and data.kind == "avatar" then data.outfit else nil
	local id = if data.kind == "experience"
		then data.outfitId
		elseif outfit ~= nil and outfit.source.type == "outfit" then outfit.source.id
		else nil

	local openAvatarLookTryOn = useMomentsHost().openAvatarLookTryOn
	local feedOptional = if FFlagMomentsAvatarRecommendationActions then FeedContext.useFeedOptional() else nil
	local avatarLook = useAvatarLook(id)
	local isShopDisabled = useSignalState(store.getIsModerated)

	local v
	if outfit ~= nil and outfit.source.type == "look" then
		v = {
			lookId = outfit.source.id,
			totalPrice = outfit.price,
			itemCount = outfit.itemCount,
		}
	end

	local v2 = v or avatarLook.look
	local localization = useLocalization({
		shop = "Feature.Avatar.Action.Shop",
		itemCount = {
			"Feature.Catalog.Label.TotalItemsParenthesis",
			itemCount = if v2 ~= nil then v2.itemCount else 0,
		},
	})

	local lookId = if v2 ~= nil then v2.lookId else nil
	return {
		LayoutOrder = guiObject.LayoutOrder,
		hasLookError = FFlagMomentsHideUnavailableAvatarActionBar
			and data.kind == "avatar"
			and v == nil
			and avatarLook.status == "Unavailable",
		isLoading = v == nil and avatarLook.status ~= "Ready",
		thumbnailImage = if FFlagMomentsAvatarActionBarOutfitThumbnail and id ~= nil then getOutfitThumbnail(id) -- inferred equivalent call
			elseif lookId ~= nil then getLookThumbnail(lookId) -- inferred equivalent call
			else nil,

		priceText = if v2 ~= nil and v2.totalPrice ~= nil
			then Localization.NumberLocalization.localize(v2.totalPrice, LocalizationService.RobloxLocaleId)
			else nil,

		itemCountText = localization.itemCount,
		shopText = localization.shop,
		showShopButton = openAvatarLookTryOn ~= nil,
		isShopDisabled = isShopDisabled,
		onShop = function()
			if openAvatarLookTryOn ~= nil and lookId ~= nil then
				if FFlagMomentsAvatarRecommendationActions then
					local function logAvatarAction(a, b)
						local feedItemId = data.feedItemId
						if feedOptional == nil or feedItemId == nil or feedItemId == "" then
							return
						end
						local success, result = pcall(function()
							feedOptional.logAction(a, {
								itemId = feedItemId,
								tracingId = data.feedSessionId,
								contentType = data.contentType,
							}, b)
						end)
						if not success then
							warn("Failed to log avatar recommendation action event", result)
						end
					end

					openAvatarLookTryOn(lookId, {
						feedItemId = if FFlagAXEnableUnifiedLoggingAvatarMoment then data.feedItemId else nil,
						feedSessionId = if FFlagAXEnableUnifiedLoggingAvatarMoment then data.feedSessionId else nil,
						outfitId = if FFlagAXEnableUnifiedLoggingAvatarMoment then id else nil,
						startDurationTimer = createAppActiveDurationTimer,
						onAvatarOutfitTryOn = function(avatarOutfitTryOnDurationSeconds: number)
							logAvatarAction(SignalActionType.AvatarOutfitTryOn, {
								avatarOutfitTryOnDurationSeconds = avatarOutfitTryOnDurationSeconds,
							})
						end,
						onAvatarOutfitBuyScreenOpen = function(avatarOutfitBuyScreenOpenDurationSeconds: number)
							logAvatarAction(SignalActionType.AvatarOutfitBuyScreenOpen, {
								avatarOutfitBuyScreenOpenDurationSeconds = avatarOutfitBuyScreenOpenDurationSeconds,
							})
						end,
						onPurchase = function(robuxSpent: number?)
							logAvatarAction(
								SignalActionType.Purchase,
								if robuxSpent ~= nil then { robuxSpent = robuxSpent } else {}
							)
						end,
					})
				elseif FFlagAXEnableUnifiedLoggingAvatarMoment then
					openAvatarLookTryOn(lookId, {
						feedItemId = data.feedItemId,
						feedSessionId = data.feedSessionId,
						outfitId = id,
					})
				else
					openAvatarLookTryOn(lookId)
				end
			end
		end,
	}
end

return useAvatarActionBarViewModel