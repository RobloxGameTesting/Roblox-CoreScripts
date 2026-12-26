local function getSelectedRobuxPackage(p) -- 6 equivalent calls inferred from this helper
	if
		not p.robuxUpsellSuggestions
		or not p.robuxUpsellSuggestions.products
		or not p.robuxUpsellSuggestions.selection
	then
		return nil
	end
	return p.robuxUpsellSuggestions.products[p.robuxUpsellSuggestions.selection]
end

local function getRobuxProductId(player)
	local selectedRobuxPackage = getSelectedRobuxPackage(player) -- inferred equivalent call
	if not selectedRobuxPackage then
		return nil
	end

	return selectedRobuxPackage.providerId
end

local function getProductId(player)
	local selectedRobuxPackage = getSelectedRobuxPackage(player) -- inferred equivalent call
	if not selectedRobuxPackage then
		return nil
	end

	return selectedRobuxPackage.productId
end

local function getProductName(player)
	local selectedRobuxPackage = getSelectedRobuxPackage(player) -- inferred equivalent call
	if not selectedRobuxPackage then
		return nil
	end

	return selectedRobuxPackage.productName
end

local function getRobuxPurchaseAmount(player)
	local selectedRobuxPackage = getSelectedRobuxPackage(player) -- inferred equivalent call
	if not selectedRobuxPackage then
		return nil
	end

	return selectedRobuxPackage.robuxAmount
end

local function getPrice(p)
	local selectedRobuxPackage = getSelectedRobuxPackage(p) -- inferred equivalent call
	if not selectedRobuxPackage then
		return nil
	end

	return selectedRobuxPackage.price
end

local function getRobuxAmountBeforeBonus(p)
	local selectedRobuxPackage = getSelectedRobuxPackage(p) -- inferred equivalent call
	if not selectedRobuxPackage then
		return nil
	end

	return selectedRobuxPackage.robuxAmountBeforeBonus
end

return {
	getRobuxProductId = getRobuxProductId,
	getProductId = getProductId,
	getProductName = getProductName,
	getRobuxPurchaseAmount = getRobuxPurchaseAmount,
	getRobuxAmountBeforeBonus = getRobuxAmountBeforeBonus,
	getPrice = getPrice,
}