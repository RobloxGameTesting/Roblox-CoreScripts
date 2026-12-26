local Package = script.Parent.Parent.Parent

local parent = Package.Parent
local Url = require(parent.Http).Url
local IXPServiceWrapper = require(parent.IXPServiceWrapper).IXPServiceWrapper

local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")

local logger = require(Package.Utility.logger)
local GetUpsellSuggestionsTypes = require(Package.Api.PaymentsGateway.GetUpsellSuggestionsTypes)
local FStringIXPLayerMobileUpsell = require(Package.Flags.FStringIXPLayerMobileUpsell)

local FFlagEnableRobuxUpsellPlusButtonExperiment = require(Package.Flags.FFlagEnableRobuxUpsellPlusButtonExperiment)

local url = Url.APIS_URL .. "payments-gateway/v1/products/get-upsell-suggestions"

local defineFastFlag = game:DefineFastFlag("EnableUpsellVirtualItemBadge", false)

return function(
	upsell_platform,
	user_robux_balance: number,
	attempt_robux_amount: number,
	max_packages: number,
	item_product_id: number?,
	item_name: string?,
	universe_id: number?,
	analytic_id: string?,
	flag: boolean?
)
	local badgingV2Variant
	if defineFastFlag then
		logger.debug({ message = "Virtual item flag is on" })
		local layerData = IXPServiceWrapper:GetLayerData(FStringIXPLayerMobileUpsell)
		logger.debug({
			message = "Layer data",
			layerData = layerData,
		})
		if layerData and layerData.badgingV2Variant then
			badgingV2Variant = layerData.badgingV2Variant
			IXPServiceWrapper:LogUserLayerExposure(FStringIXPLayerMobileUpsell)
		end
	end

	local value = {
		upsell_platform = upsell_platform,
		user_robux_balance = user_robux_balance,
		attempt_robux_amount = attempt_robux_amount,
		max_packages = max_packages,
		virtual_item_badge_variant = badgingV2Variant,
	}
	if FFlagEnableRobuxUpsellPlusButtonExperiment then
		value.is_eligible_for_experiment = flag == true
	end
	if item_product_id ~= nil then
		value.item_product_id = item_product_id
	end
	if item_name ~= nil then
		value.item_name = item_name
	end
	if universe_id ~= nil then
		value.universe_id = universe_id
	end
	if analytic_id ~= nil then
		value.analytic_id = analytic_id
	end

	logger.debug({
		message = "Making GetUpsellSuggestions API Call",
		url = url,
		data = value,
	})

	local success, result = pcall(function()
		return HttpRbxApiService:PostAsyncFullUrl(url, HttpService:JSONEncode(value))
	end)

	logger.debug({
		message = "GetUpsellSuggestions API Response",
		response = result,
		success = success,
	})

	if not success then
		return false, nil
	end

	local decoded = HttpService:JSONDecode(result)
	local v = {
		products = {},
		virtualItemBadgeType = decoded.virtual_item_badge_type,
		experimentVariant = if FFlagEnableRobuxUpsellPlusButtonExperiment
			then GetUpsellSuggestionsTypes.normalizeExperimentVariant(decoded.experiment_variant)
			else nil,
	}

	for i, product in ipairs(decoded.products) do
		v.products[i] = {
			productId = product.roblox_product_id,
			providerId = product.provider_product_id,
			productName = product.roblox_product_name,
			robuxAmount = product.robux_amount,
			robuxAmountBeforeBonus = product.robux_amount_before_bonus,
			price = product.price,
			badgeType = product.badge_type,
		}
	end

	return true, v
end