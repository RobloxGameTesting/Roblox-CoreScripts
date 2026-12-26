local SocialExperienceJoin = script:FindFirstAncestor("SocialExperienceJoin")
local parent = SocialExperienceJoin.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local Navigation = require(parent.Navigation)
local RobloxAppNavigation = require(parent.RobloxAppNavigation)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local Promise = require(parent.Promise)

local PurchaseExperienceModal = require(script.Parent.PurchaseExperienceModal)
local PurchaseProductById = require(SocialExperienceJoin.Networking.PurchaseProductById)
local Constants = require(SocialExperienceJoin.Common.Constants)

local initializeSocialExperienceJoinAnalytics = require(SocialExperienceJoin.Analytics.initializeSocialExperienceJoinAnalytics)
local EventNames = require(SocialExperienceJoin.Analytics.EventNames)

local RODUX_KEY = Constants.RODUX_KEY
local useNavigation = Navigation.useNavigation

local useNavigationProps = RobloxAppNavigation.useNavigationProps
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useScreenSize = RobloxAppHooks.useScreenSize

local PurchaseExperienceStatus = require(SocialExperienceJoin.Analytics.PurchaseExperienceStatus)

local function PurchaseExperienceModalContainer()
	local navigation = useNavigation()
	local dispatch = useDispatch()
	local navigationProps = useNavigationProps(function(universeId: string, data)
		return {
			universeId = universeId,
			userId = data.userId,
			openGameDetailsPeekView = data.openGameDetailsPeekView,
			analyticProps = data.analyticProps,
		}
	end)
	local screenSize = useScreenSize()

	local result = React.useMemo(function()
		return initializeSocialExperienceJoinAnalytics(navigationProps.analyticProps)
	end, { navigationProps.analyticProps })

	local result2 = useSelector(function(p)
		return p[RODUX_KEY].Games.productInfoByGameId[navigationProps.universeId]
	end)
	local result3 = useSelector(function(p)
		return p[RODUX_KEY].Games.byGameId[navigationProps.universeId]
	end)

	local function fn() -- 1 equivalent call inferred from this helper
		result.fireAnalyticsEvent(EventNames.PurchaseExperienceAttempt, {
			status = PurchaseExperienceStatus.Success,
			universeId = navigationProps.universeId,
			profileUserId = navigationProps.userId,
		})
	end

	local function fn2(_) -- 1 equivalent call inferred from this helper
		result.fireAnalyticsEvent(EventNames.PurchaseExperienceAttempt, {
			status = PurchaseExperienceStatus.PurchaseError,
			universeId = navigationProps.universeId,
			profileUserId = navigationProps.userId,
		})
	end

	local function fn3(_) -- 1 equivalent call inferred from this helper
		result.fireAnalyticsEvent(EventNames.PurchaseExperienceAttempt, {
			status = PurchaseExperienceStatus.NetworkError,
			universeId = navigationProps.universeId,
			profileUserId = navigationProps.userId,
		})
	end

	local callback = React.useCallback(function()
		navigation.pop()
	end, { navigation })

	local cancelPurchase = React.useCallback(function()
		result.fireAnalyticsEvent(EventNames.CancelPurchaseExperience, {
			universeId = navigationProps.universeId,
			profileUserId = navigationProps.userId,
		})

		callback()
	end, { callback, result, navigationProps.universeId })

	local purchaseExperience = React.useCallback(function()
		result.fireAnalyticsEvent(EventNames.PurchaseExperience, {
			universeId = navigationProps.universeId,
			profileUserId = navigationProps.userId,
		})

		local function fn4() -- 1 equivalent call inferred from this helper
			return dispatch(PurchaseProductById.API(result2.productId, {
				expectedCurrency = Constants.RobuxCurrency,
				expectedPrice = result2.price,
				expectedSellerId = result2.sellerId,
			}))
		end

		fn4():andThen(function(p) -- inferred equivalent call
			local responseBody = p.responseBody
			return type(responseBody) == "table" and responseBody or Promise.reject()
		end)
			:andThen(function(p)
				callback()

				if p.purchased then
					fn() -- inferred equivalent call
				else
					fn2() -- inferred equivalent call
				end
			end)
			:catch(function(_)
				callback()
				fn3() -- inferred equivalent call
			end)
	end, { dispatch, result2.productId, result2.price, result2.sellerId, callback })

	return React.createElement(PurchaseExperienceModal, {
		cancelPurchase = cancelPurchase,
		experienceName = result3.name,
		price = result2.price,
		purchaseExperience = purchaseExperience,
		screenSize = screenSize,
	})
end

return PurchaseExperienceModalContainer