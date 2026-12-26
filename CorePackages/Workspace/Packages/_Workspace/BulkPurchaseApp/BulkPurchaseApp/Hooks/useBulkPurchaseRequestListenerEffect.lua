local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local IXPServiceWrapper = require(parent.IXPServiceWrapper).IXPServiceWrapper
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local InitiateBulkPurchaseFlow = require(BulkPurchaseApp.Store.Thunks.InitiateBulkPurchaseFlow)
local useNetwork = require(parent.EconomyCommonCoreScriptHooks).useNetwork
local Types = require(BulkPurchaseApp.Store.Types)
local PurchasableStateEnum = require(BulkPurchaseApp.Enums.PurchasableStateEnum)
local BulkPurchasePromptStateEnum = require(BulkPurchaseApp.Enums.BulkPurchasePromptStateEnum)
local selectPromptState = require(BulkPurchaseApp.Store.Selectors.selectPromptState)
local BulkPurchaseRefreshed = require(BulkPurchaseApp.Store.Actions.BulkPurchaseRefreshed)
local BulkPurchaseFailed = require(BulkPurchaseApp.Store.Actions.BulkPurchaseFailed)
local ErrorCodeEnum = require(BulkPurchaseApp.Enums.ErrorCodeEnum)
local BulkPurchaseCountersEnum = require(BulkPurchaseApp.Enums.BulkPurchaseCountersEnum)
local reportBulkPurchaseRequestCounters = require(BulkPurchaseApp.Utils.reportBulkPurchaseRequestCounters)

local FFlagBulkPurchaseEnablePurchaseOptions = require(BulkPurchaseApp.Flags.FFlagBulkPurchaseEnablePurchaseOptions)
local FFlagAXAddPlusUpsellToBulkPurchase = require(BulkPurchaseApp.Flags.FFlagAXAddPlusUpsellToBulkPurchase)
local FFlagAXAddOffersToBulkPurchase = require(BulkPurchaseApp.Flags.FFlagAXAddOffersToBulkPurchase)
local convertToDiscountInformationOrNil = require(BulkPurchaseApp.Utils.convertToDiscountInformationOrNil)
local defineFastFlag = game:DefineFastFlag("AXAddPlusUpsellToBulkPurchaseExposure", false)

local defineFastString = game:DefineFastString(
	"AXAddPlusUpsellToBulkPurchaseLayerName",
	"AvatarExperience.UA.MarketplaceView"
)

local Types2 = require(BulkPurchaseApp.Store.Types)

local function decodeLuauUnicodeEscapes(text: string): string -- 3 equivalent calls inferred from this helper
	return (text:gsub("\\u{(%x+)}", function(p: string): string
		local number = tonumber(p, 16)
		if number == nil or number < 0 or number > 1114111 then
			return ""
		end
		return utf8.char(number)
	end))
end

local function getOffersAvailableMap(availableOffers)
	local availableOffersByOfferId = {}
	if availableOffers ~= nil then
		for _, availableOffer in availableOffers do
			availableOffersByOfferId[availableOffer.offerId] = availableOffer
			if availableOffer.localizedDescription then
				availableOffer.localizedDescription = decodeLuauUnicodeEscapes(availableOffer.localizedDescription) -- inferred equivalent call
			end
		end
	end
	return availableOffersByOfferId
end

local function transformItemDataToBulkPurchaseItemData(items)
	local result = {}
	for _, item in items do
		table.insert(result, {
			id = item.id,
			name = item.name,
			description = item.description,
			priceRobux = item.priceRobux,
			type = item.type,
			ownedCount = item.ownedCount,
			quantityLimitPerUser = item.quantityLimitPerUser,
			isLimited = item.isLimited,

			purchasableState = if item.purchaseableState == "Purchaseable"
				then PurchasableStateEnum.Purchasable
				else item.purchaseableState,
			discountInformation = item.discountInformation,
			purchaseOptions = if FFlagBulkPurchaseEnablePurchaseOptions then item.purchaseOptions else nil,
		})
	end
	return result
end

local function useBulkPurchaseRequestListenerEffect()
	local dispatch = useDispatch()
	local network = useNetwork()

	local isRequest
	if FFlagAXAddPlusUpsellToBulkPurchase then
		isRequest = useSelector(selectPromptState) == BulkPurchasePromptStateEnum.Request
	end

	if FFlagAXAddOffersToBulkPurchase then
		React.useEffect(function()
			local connection
			if dispatch and network then
				local success, result = pcall(function()
					return MarketplaceService.PromptBulkPurchaseRequestedV3:Connect(
						function(player, _: string, data)
							local orderRequest = data.orderRequest
							local purchaserRobuxBalance = data.purchaserRobuxBalance
							local orderTotalRobux = data.orderTotalRobux
							local options = data.options
							local discountInformation = data.discountInformation

							if player == Players.LocalPlayer then
								if
									FFlagBulkPurchaseEnablePurchaseOptions
									and require(BulkPurchaseApp.Flags.FFlagBulkPurchaseReportsMissingPurchaseOptions)
								then
									local reportBulkPurchaseRequestIssues = require(BulkPurchaseApp.Utils.reportBulkPurchaseRequestIssues)
									reportBulkPurchaseRequestIssues(data.displayData)
								end

								if defineFastFlag then
									IXPServiceWrapper:LogFlagLinkedUserLayerExposure(
										defineFastString
									)
								end

								local v = {
									offersAvailable = getOffersAvailableMap(data.availableOffers),

									savingsSummary = if data.savingsSummary
										then decodeLuauUnicodeEscapes(data.savingsSummary) -- inferred equivalent call
										else nil,
								}

								dispatch(
									InitiateBulkPurchaseFlow(
										network,
										transformItemDataToBulkPurchaseItemData(data.displayData),
										orderRequest,
										purchaserRobuxBalance,
										orderTotalRobux,
										options,
										convertToDiscountInformationOrNil(discountInformation),
										v
									)
								)
							end
						end
					)
				end)
				if success then
					connection = result
				end
			end
			return function()
				if connection then
					connection:Disconnect()
					connection = nil
				end
			end
		end, { dispatch, network })
	else
		React.useEffect(function()
			local promptBulkPurchaseRequestedV2Connection
			if dispatch and network then
				promptBulkPurchaseRequestedV2Connection = MarketplaceService.PromptBulkPurchaseRequestedV2:Connect(
					function(player, items, p, p2: number, p3: number, p4, p5)
						if player == Players.LocalPlayer then
							if
								FFlagBulkPurchaseEnablePurchaseOptions
								and require(BulkPurchaseApp.Flags.FFlagBulkPurchaseReportsMissingPurchaseOptions)
							then
								local reportBulkPurchaseRequestIssues = require(BulkPurchaseApp.Utils.reportBulkPurchaseRequestIssues)
								reportBulkPurchaseRequestIssues(items)
							end

							if defineFastFlag then
								IXPServiceWrapper:LogFlagLinkedUserLayerExposure(defineFastString)
							end

							dispatch(
								InitiateBulkPurchaseFlow(
									network,
									transformItemDataToBulkPurchaseItemData(items),
									p,
									p2,
									p3,
									p4,
									convertToDiscountInformationOrNil(p5)
								)
							)
						end
					end
				)
			end
			return function()
				if promptBulkPurchaseRequestedV2Connection then
					promptBulkPurchaseRequestedV2Connection:Disconnect()
					promptBulkPurchaseRequestedV2Connection = nil
				end
			end
		end, { dispatch, network })
	end

	if FFlagAXAddPlusUpsellToBulkPurchase then
		React.useEffect(function()
			local connection

			if isRequest then
				local success, result = pcall(function()
					return MarketplaceService.PromptBulkPurchaseRefreshed:Connect(
						function(player, marketplaceBulkPurchasePromptStatus, data)
							local v
							if FFlagAXAddOffersToBulkPurchase then
								v = {
									offersAvailable = getOffersAvailableMap(data.availableOffers),

									savingsSummary = if data.savingsSummary
										then decodeLuauUnicodeEscapes(data.savingsSummary) -- inferred equivalent call
										else nil,
								}
							end

							if
								player == Players.LocalPlayer
								and marketplaceBulkPurchasePromptStatus == Enum.MarketplaceBulkPurchasePromptStatus.Completed
							then
								if FFlagAXAddOffersToBulkPurchase then
									dispatch(
										BulkPurchaseRefreshed(
											transformItemDataToBulkPurchaseItemData(data.displayData),
											data.orderRequest,
											data.purchaserRobuxBalance,
											data.orderTotalRobux,
											data.options,
											convertToDiscountInformationOrNil(data.discountInformation),
											v
										)
									)
								else
									dispatch(
										BulkPurchaseRefreshed(
											transformItemDataToBulkPurchaseItemData(data.displayData),
											data.orderRequest,
											data.purchaserRobuxBalance,
											data.orderTotalRobux,
											data.options,
											convertToDiscountInformationOrNil(data.discountInformation)
										)
									)
								end
							else
								reportBulkPurchaseRequestCounters(
									BulkPurchaseCountersEnum.BulkPurchaseRefreshFailedCounter
								)
								dispatch(BulkPurchaseFailed(ErrorCodeEnum.Generic))
							end
						end
					)
				end)
				if success then
					connection = result
				end
			end

			return function()
				if connection then
					connection:Disconnect()
				end
			end
		end, { dispatch, isRequest })
	end
end
return useBulkPurchaseRequestListenerEffect