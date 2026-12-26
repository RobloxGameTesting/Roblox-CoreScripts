local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Promise = require(parent.Promise)
local React = require(parent.React)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local useLocalization = require(parent.Localization).Hooks.useLocalization
local ChatComposer = require(BuildExperience.Components.Chat.ChatComposer)
local ChatActions = require(BuildExperience.Components.Chat.ChatActions)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local limitComposerText = require(BuildExperience.Chat.limitComposerText)
local useOnScreenKeyboardHeight = require(BuildExperience.utils.useOnScreenKeyboardHeight)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local GetBuildPromptDraftStore = require(BuildExperience.Stores.GetBuildPromptDraftStore)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local formatError = require(BuildExperience.utils.formatError)
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)
local FFlagBuildExperienceMonetizationMultiKind = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationMultiKind)
local FFlagBuildExperienceDeveloperProductContext = require(BuildExperience.Flags.FFlagBuildExperienceDeveloperProductContext)
local FFlagBuildExperienceSingleLineComposer = require(BuildExperience.Flags.FFlagBuildExperienceSingleLineComposer)
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)
local useDictationTelemetryGranularity = require(BuildExperience.Components.Chat.useDictationTelemetryGranularity)
local FFlagBuildChatLimitAndroidComposerText = require(BuildExperience.Flags.FFlagBuildChatLimitAndroidComposerText)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)

local FFlagBuildExperienceMonetizationProductEditing = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationProductEditing)
local FFlagBuildExperienceMonetizationManageKinds = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationManageKinds)

local FFlagBuildExperienceMonetizationKindRegionalPricing = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationKindRegionalPricing)
local FFlagBuildExperienceMonetizationPageFixes = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationPageFixes)
local v = FFlagBuildExperienceMonetizationPageFixes and FFlagBuildExperienceDeveloperProductContext

local FFlagBuildExperienceRemoveDevProductPriceCap = require(parent.SharedFlags).FFlagBuildExperienceRemoveDevProductPriceCap

local MonetizationPageView = require(script.Parent.MonetizationPageView)
local getProductKindCapabilities = require(script.Parent.getProductKindCapabilities)

local v2 = {}

local urlBuilder = if FFlagBuildExperienceDeveloperProductContext
	then UrlBuilder.fromString(
		"apis:developer-products/v2/universes/{universeId}/developer-products/{productId}/creator"
	)
	else nil

local urlBuilder2 = if v
	then UrlBuilder.fromString("apis:game-passes/v1/universes/{universeId}/game-passes/{productId}/creator")
	else nil

local urlBuilder3 = if v
	then UrlBuilder.fromString(
		"apis:experience-subscriptions/v1/experiences/{universeId}/experience-subscriptions/{productId}"
	)
	else nil

local FFlagBuildExperienceDevProductModerationReadback = require(BuildExperience.Flags.FFlagBuildExperienceDevProductModerationReadback)
local wasDeveloperProductTextModerated = require(BuildExperience.utils.wasDeveloperProductTextModerated)

local function logProductMutationFailure(p: string, selectedProduct, p2) -- 3 equivalent calls inferred from this helper
	if not FFlagBuildExperienceMonetizationNativeUI then
		return
	end
	local text = string.gsub(formatError(p2), "[\r\n]+", " ")
	local productKind = selectedProduct.productKind or "DeveloperProduct"
	warn(`[{productKind}] action={p} productId={selectedProduct.id} failed={string.sub(text, 1, 200)}`)
end

local function formatLogError(message): string -- 2 equivalent calls inferred from this helper
	local text = string.gsub(formatError(message), "[\r\n]+", " ")
	return string.sub(text, 1, 200)
end

local function sendMonetizationEvent(p, p2, p3) -- 23 equivalent calls inferred from this helper
	if p3 == nil then
		sendBuildExperienceEvent(p, p2)
	else
		sendBuildExperienceEvent(p, p2, p3)
	end
end

local function noop(_) end

local v3 = {
	selectedProductIdRef = { current = nil },
	isProductSaleStatusPending = false,
	setIsProductSaleStatusPending = noop,
	productSaleStatusError = false,
	setProductSaleStatusError = noop,
	isProductEditPending = false,
	setIsProductEditPending = noop,
	productEditError = nil,
	setProductEditError = noop,
	editName = "",
	setEditName = noop,
	editDescription = "",
	setEditDescription = noop,
	editPrice = "",
	setEditPrice = noop,
}

local v4 = {
	loadStatus = "NotReady",
	canMonetize = false,
	canChangeManagedPricing = false,
	managedPricingState = "Unavailable",
	managedPricingSupportingText = nil,
	shopButtonEnabled = false,
	isManagedPricingPending = false,
	isShopButtonPending = false,
	managedPricingError = nil,
	shopButtonError = nil,
	showAcknowledgement = false,
	onManagedPricingChanged = noop,
	onShopButtonChanged = noop,
	onConfirmManagedPricing = function() end,
	onCancelManagedPricing = function() end,
	onRetry = function() end,
	labels = {
		options = LocalizationStrings.MONETIZATION_OPTIONS,
		pricingOptions = LocalizationStrings.MONETIZATION_PRICING_OPTIONS,
		pricingOptionsDescription = LocalizationStrings.MONETIZATION_PRICING_OPTIONS_DESCRIPTION,
		managedPricing = LocalizationStrings.MONETIZATION_MANAGED_PRICING,
		managedPricingDescription = LocalizationStrings.MONETIZATION_MANAGED_PRICING_DESCRIPTION,
		shopUI = LocalizationStrings.MONETIZATION_SHOP_UI,
		shopButton = LocalizationStrings.MONETIZATION_SHOP_BUTTON,
		shopButtonDescription = LocalizationStrings.MONETIZATION_SHOP_BUTTON_DESCRIPTION,
		optionsLoadError = LocalizationStrings.MONETIZATION_OPTIONS_LOAD_ERROR,
		permissionDenied = LocalizationStrings.MONETIZATION_PERMISSION_DENIED,
		mixed = LocalizationStrings.MONETIZATION_MANAGED_PRICING_MIXED,
		unavailable = LocalizationStrings.MONETIZATION_MANAGED_PRICING_UNAVAILABLE,
		noEligibleProducts = LocalizationStrings.MONETIZATION_NO_ELIGIBLE_PRODUCTS,
		optionsUpdateError = LocalizationStrings.MONETIZATION_OPTIONS_UPDATE_ERROR,
		partialUpdateError = LocalizationStrings.MONETIZATION_MANAGED_PRICING_PARTIAL_ERROR,
		acknowledgementTitle = LocalizationStrings.MONETIZATION_MANAGED_PRICING_ACK_TITLE,
		acknowledgementDescription = LocalizationStrings.MONETIZATION_MANAGED_PRICING_ACK_DESCRIPTION,
		agree = LocalizationStrings.MONETIZATION_AGREE,
	},
}

local function trim(text: string) -- 2 equivalent calls inferred from this helper
	return string.match(text, "^%s*(.-)%s*$") or ""
end

local function textLength(value: string) -- 2 equivalent calls inferred from this helper
	return utf8.len(value) or #value
end

local function productIdentity(player) -- 13 equivalent calls inferred from this helper
	return player.identity or player.id
end

local function canManageProduct(player): boolean -- 7 equivalent calls inferred from this helper
	return player ~= nil
		and (player.productKind == nil or player.productKind == "DeveloperProduct")
		and player.canManage ~= false
end

local function canDescribeKindProduct(selectedProduct) -- 2 equivalent calls inferred from this helper
	return v
		and selectedProduct ~= nil
		and (selectedProduct.productKind == "GamePass" or selectedProduct.productKind == "Subscription")
end

local function hasProductComposer(selectedProduct) -- 1 equivalent call inferred from this helper
	return canManageProduct(selectedProduct) or canDescribeKindProduct(selectedProduct) -- inferred equivalent call
end

local function productResourceUrl(universeId: number, selectedProduct)
	local v = { universeId = universeId, productId = selectedProduct.id }
	if canDescribeKindProduct(selectedProduct) then -- inferred equivalent call
		return if selectedProduct.productKind == "GamePass" then urlBuilder2(v) else urlBuilder3(v)
	end
	return urlBuilder(v)
end

local function getKindSaleCapabilities(p) -- 8 equivalent calls inferred from this helper
	if not FFlagBuildExperienceMonetizationManageKinds then
		return nil
	end
	return getProductKindCapabilities(if p ~= nil then p.productKind else nil)
end

local function getKindRegionalPricingCapabilities(selectedProduct) -- 2 equivalent calls inferred from this helper
	local kindSaleCapabilities = getKindSaleCapabilities(selectedProduct) -- inferred equivalent call
	if
		FFlagBuildExperienceMonetizationKindRegionalPricing
		and kindSaleCapabilities ~= nil
		and kindSaleCapabilities.regionalPricing
	then
		return kindSaleCapabilities
	end
	return nil
end

local function canEditKindProduct(player) -- 5 equivalent calls inferred from this helper
	return FFlagBuildExperienceMonetizationProductEditing and getKindSaleCapabilities(player) ~= nil -- inferred equivalent call
end
local function canEditProduct(selectedProduct) -- 2 equivalent calls inferred from this helper
	return canManageProduct(selectedProduct) or canEditKindProduct(selectedProduct) -- inferred equivalent call
end

local function canOpenProductEdit(data, selectedProduct) -- 1 equivalent call inferred from this helper
	return canEditProduct(selectedProduct) -- inferred equivalent call
		and (data.onUpdateProductKind ~= nil or not canEditKindProduct(selectedProduct)) -- inferred equivalent call
end
local function canEditProductName(selectedProduct) -- 2 equivalent calls inferred from this helper
	local kindSaleCapabilities = getKindSaleCapabilities(selectedProduct) -- inferred equivalent call
	return kindSaleCapabilities == nil or kindSaleCapabilities.editableName
end

local function getEditedProductName(selectedProduct, editName: string) -- 1 equivalent call inferred from this helper
	if canEditProductName(selectedProduct) then -- inferred equivalent call
		return trim(editName) -- inferred equivalent call
	end
	return nil
end

local function canEditProductPrice(selectedProduct) -- 2 equivalent calls inferred from this helper
	local kindSaleCapabilities = getKindSaleCapabilities(selectedProduct) -- inferred equivalent call
	return kindSaleCapabilities == nil or kindSaleCapabilities.editablePrice
end

local function getEditTelemetryParameters(selectedProduct) -- 2 equivalent calls inferred from this helper
	local editTelemetryParameters = { productId = selectedProduct.id }
	if canEditKindProduct(selectedProduct) and selectedProduct.productKind ~= nil then -- inferred equivalent call
		editTelemetryParameters.productKind = selectedProduct.productKind
	end
	return editTelemetryParameters
end

local function findProduct(products, p: string?) -- 3 equivalent calls inferred from this helper
	if p == nil then
		return nil
	end
	for _, product in products do
		if productIdentity(product) == p then -- inferred equivalent call
			return product
		end
	end
	return nil
end

local dict = {
	managedPricing = { "isManagedPricingEnabled" },
	saleStatus = { "isForSale" },
	details = { "name", "description", "priceInRobux", "price" },
}

local function withOverride(p, key: string) -- 3 equivalent calls inferred from this helper
	return function(dict)
		local key2 = productIdentity(p) -- inferred equivalent call
		local clone = table.clone(dict[key2] or {})
		clone[key] = p
		local clone2 = table.clone(dict)
		clone2[key2] = clone
		return clone2
	end
end

local function withoutOverride(key: string, key2: string) -- 4 equivalent calls inferred from this helper
	return function(dict)
		if (dict[key] or {})[key2] == nil then
			return dict
		end
		local clone = table.clone(dict[key])
		clone[key2] = nil
		local clone2 = table.clone(dict)
		clone2[key] = clone
		if next(clone) == nil then
			clone2[key] = nil
		end
		return clone2
	end
end

local function applyProductOverrides(product, items)
	if items == nil then
		return product
	end
	local clone = table.clone(product)
	for k, item in items do
		for _, key in dict[k] do
			clone[key] = item[key]
		end
	end
	return clone
end

local function clearReadBackOverrides(products, state, callback)
	for k, item in state do
		local product = findProduct(products, k) -- inferred equivalent call
		local details = item.details
		if
			product ~= nil
			and details ~= nil
			and product.name == details.name
			and product.description == details.description
			and product.priceInRobux == details.priceInRobux
		then
			callback(withoutOverride(k, "details")) -- inferred equivalent call
		end

		local function clearReadBackToggle(key: string, key2: string) -- 2 equivalent calls inferred from this helper
			local entry = item[key]
			if product == nil or entry == nil then
				return
			end
			if (product[key2] == true) == (entry[key2] == true) then
				callback(withoutOverride(k, key)) -- inferred equivalent call
			end
		end

		clearReadBackToggle("managedPricing", "isManagedPricingEnabled") -- inferred equivalent call
		clearReadBackToggle("saleStatus", "isForSale") -- inferred equivalent call
	end
end

local function useManageProductState(data)
	local ref = React.useRef(if data ~= nil then productIdentity(data) else nil) -- inferred equivalent call
	local isProductSaleStatusPending, setIsProductSaleStatusPending = React.useState(false)
	local productSaleStatusError, setProductSaleStatusError = React.useState(false)
	local isProductEditPending, setIsProductEditPending = React.useState(false)
	local productEditError, setProductEditError = React.useState(nil)

	local editName, setEditName = React.useState(if data ~= nil then data.name else "")

	local editDescription, setEditDescription = React.useState(if data ~= nil then data.description else "")
	local editPrice, setEditPrice = React.useState(
		if data ~= nil and data.priceInRobux ~= nil then tostring(data.priceInRobux) else ""
	)

	return {
		selectedProductIdRef = ref,
		isProductSaleStatusPending = isProductSaleStatusPending,
		setIsProductSaleStatusPending = setIsProductSaleStatusPending,
		productSaleStatusError = productSaleStatusError,
		setProductSaleStatusError = setProductSaleStatusError,
		isProductEditPending = isProductEditPending,
		setIsProductEditPending = setIsProductEditPending,
		productEditError = productEditError,
		setProductEditError = setProductEditError,
		editName = editName,
		setEditName = setEditName,
		editDescription = editDescription,
		setEditDescription = setEditDescription,
		editPrice = editPrice,
		setEditPrice = setEditPrice,
	}
end

local function getEligibleProducts(products)
	local eligibleProducts = {}
	for _, product in products do
		if
			canManageProduct(product) -- inferred equivalent call
			and product.isForSale == true
			and product.isArchived ~= true
			and product.isImmutable ~= true
			and product.isInActivePriceOptimizationExperiment ~= true
			and product.priceInRobux ~= nil
			and product.priceInRobux > 0
		then
			table.insert(eligibleProducts, product)
		end
	end
	return eligibleProducts
end

local function isProductMutationDisabled(selectedProduct): boolean -- 4 equivalent calls inferred from this helper
	return selectedProduct ~= nil
		and (
			selectedProduct.isArchived == true
			or selectedProduct.isImmutable == true
			or selectedProduct.isInActivePriceOptimizationExperiment == true
		)
end

local function validateProductEdit(
	selectedProduct,
	editedProductName: string?,
	editDescription: string,
	editPrice: string,
	monetizationLocalization
)
	if editedProductName ~= nil then
		if editedProductName == "" then
			return monetizationLocalization.nameRequiredError
		end
		if textLength(editedProductName) > 50 then -- inferred equivalent call
			return monetizationLocalization.nameLengthError
		end
	end
	if textLength(editDescription) > 1000 then -- inferred equivalent call
		return monetizationLocalization.descriptionLengthError
	elseif not canEditProductPrice(selectedProduct) then -- inferred equivalent call
		return nil, nil
	end
	local number = tonumber(editPrice)
	local isForSale = selectedProduct.isForSale == true
	if
		editPrice == "" and isForSale
		or editPrice ~= "" and number == nil
		or number ~= nil and number % 1 ~= 0
		or number ~= nil and number < 1
		or not FFlagBuildExperienceRemoveDevProductPriceCap and number ~= nil and number > 1_000_000_000
	then
		return monetizationLocalization.priceError
	end
	return nil, number
end

local function resolveProductEditSubmit(data, selectedProduct)
	if canEditKindProduct(selectedProduct) then -- inferred equivalent call
		local onUpdateProductKind = data.onUpdateProductKind
		if onUpdateProductKind == nil then
			return nil
		end
		return function(p)
			return onUpdateProductKind(selectedProduct.productKind, selectedProduct.id, p)
		end
	end
	local onUpdateProduct = data.onUpdateProduct
	local id = tonumber(selectedProduct.id)
	if onUpdateProduct == nil or id == nil then
		return nil
	end
	return function(data)
		local name = data.name
		if name == nil then
			return Promise.reject("A name is required to update a developer product.")
		end
		return onUpdateProduct(id, {
			name = name,
			description = data.description,
			priceInRobux = data.priceInRobux,
		})
	end
end

local function applyProductEditResult(
	selectedProduct,
	data,
	editedProductName: string?,
	editDescription: string,
	priceInRobux: number?
)
	local clone = table.clone(selectedProduct)
	if editedProductName == nil then
		clone.name = data.name or selectedProduct.name
	else
		if FFlagBuildExperienceDevProductModerationReadback then
			clone.name = data.name or ""
		else
			clone.name = data.name or editedProductName
		end
	end
	if FFlagBuildExperienceDevProductModerationReadback then
		clone.description = data.description or ""
	elseif data.description ~= nil then
		clone.description = data.description
	else
		clone.description = editDescription
	end

	local defaultPriceInRobux = if data.priceInformation ~= nil then data.priceInformation.defaultPriceInRobux else nil
	local priceInRobux2 = defaultPriceInRobux or priceInRobux or selectedProduct.priceInRobux
	clone.priceInRobux = priceInRobux2
	clone.price = if priceInRobux2 ~= nil then tostring(priceInRobux2) else selectedProduct.price

	local v
	if FFlagBuildExperienceDevProductModerationReadback then
		v = wasDeveloperProductTextModerated(editedProductName, data.name) or wasDeveloperProductTextModerated(
			editDescription,
			data.description
		)
	else
		v = editedProductName ~= nil and data.name ~= nil and data.name ~= editedProductName
			or data.description ~= nil and data.description ~= editDescription
	end
	return clone, v
end

local function getKindEditState(selectedProduct, flag: boolean, data)
	if
		selectedProduct == nil
		or not canEditKindProduct(selectedProduct) -- inferred equivalent call
		or not flag
		or data.onUpdateProductKind == nil
	then
		return {}
	end
	return {
		canEdit = true,
		canEditName = canEditProductName(selectedProduct), -- inferred equivalent call
		canEditPrice = canEditProductPrice(selectedProduct), -- inferred equivalent call
	}
end

local function getManagedPricingState(managedPricingStatus: string?, eligibleProducts): string -- 1 equivalent call inferred from this helper
	if managedPricingStatus == nil or managedPricingStatus == "Disabled" then
		return "Unavailable"
	end

	local count = 0
	for _, eligibleProduct in eligibleProducts do
		if eligibleProduct.isManagedPricingEnabled == true then
			count += 1
		end
	end
	if count == 0 then
		return "AllOff"
	end
	if count == #eligibleProducts then
		return "AllOn"
	end
	return "Mixed"
end

local function getShopButtonEnabled(shops): boolean
	local shop = if shops ~= nil then shops[1] else nil
	local entryPoints = if shop ~= nil and shop.entryPoints ~= nil then shop.entryPoints else {}
	for _, entryPoint in entryPoints do
		if entryPoint.name == "InExperienceGlobalIconEnabled" then
			return entryPoint.isEnabled == true
		end
	end
	return false
end

local function combineLoadStatus(items): string -- 1 equivalent call inferred from this helper
	for _, item in items do
		if item == "Failed" then
			return "Failed"
		end
	end
	for _, item in items do
		if item ~= "Ready" then
			return "NotReady"
		end
	end
	return "Ready"
end

local function getDisplayedManagedPricingState(state: boolean?, managedPricingState) -- 1 equivalent call inferred from this helper
	if state == nil then
		return managedPricingState
	end
	if state then
		return "AllOn"
	end
	return "AllOff"
end

local function useOptionsState(data, products, p, ref, current)
	local labels = useLocalization({
		options = LocalizationStrings.MONETIZATION_OPTIONS,
		pricingOptions = LocalizationStrings.MONETIZATION_PRICING_OPTIONS,
		pricingOptionsDescription = LocalizationStrings.MONETIZATION_PRICING_OPTIONS_DESCRIPTION,
		managedPricing = LocalizationStrings.MONETIZATION_MANAGED_PRICING,
		managedPricingDescription = LocalizationStrings.MONETIZATION_MANAGED_PRICING_DESCRIPTION,
		shopUI = LocalizationStrings.MONETIZATION_SHOP_UI,
		shopButton = LocalizationStrings.MONETIZATION_SHOP_BUTTON,
		shopButtonDescription = LocalizationStrings.MONETIZATION_SHOP_BUTTON_DESCRIPTION,
		optionsLoadError = LocalizationStrings.MONETIZATION_OPTIONS_LOAD_ERROR,
		permissionDenied = LocalizationStrings.MONETIZATION_PERMISSION_DENIED,
		mixed = LocalizationStrings.MONETIZATION_MANAGED_PRICING_MIXED,
		unavailable = LocalizationStrings.MONETIZATION_MANAGED_PRICING_UNAVAILABLE,
		noEligibleProducts = LocalizationStrings.MONETIZATION_NO_ELIGIBLE_PRODUCTS,
		optionsUpdateError = LocalizationStrings.MONETIZATION_OPTIONS_UPDATE_ERROR,
		partialUpdateError = LocalizationStrings.MONETIZATION_MANAGED_PRICING_PARTIAL_ERROR,
		acknowledgementTitle = LocalizationStrings.MONETIZATION_MANAGED_PRICING_ACK_TITLE,
		acknowledgementDescription = LocalizationStrings.MONETIZATION_MANAGED_PRICING_ACK_DESCRIPTION,
		agree = LocalizationStrings.MONETIZATION_AGREE,
	})
	local eligibleProducts = getEligibleProducts(products)

	local managedPricingState = getManagedPricingState(data.managedPricingStatus, eligibleProducts) -- inferred equivalent call
	local shopButtonEnabled = getShopButtonEnabled(data.shops)
	local loadStatus = combineLoadStatus({ -- inferred equivalent call
		data.managedPricingLoadStatus or "NotReady",
		data.shopsLoadStatus or "NotReady",
		data.permissionLoadStatus or "NotReady",
	})
	local permissionCanMonetize = loadStatus == "Ready" and data.permissionCanMonetize == true
	local isManagedPricingPending, setIsManagedPricingPending = React.useState(false)
	local isShopButtonPending, setIsShopButtonPending = React.useState(false)

	local state, setState = React.useState(nil)
	local shopButtonEnabled2, setShopButtonEnabled = React.useState(nil)
	local managedPricingError, setManagedPricingError = React.useState(nil)
	local shopButtonError, setShopButtonError = React.useState(nil)
	local showAcknowledgement, setShowAcknowledgement = React.useState(false)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)

	React.useLayoutEffect(function()
		ref2.current = nil
		ref3.current = nil
		setIsManagedPricingPending(false)
		setIsShopButtonPending(false)
		setState(nil)
		setShopButtonEnabled(nil)
		setManagedPricingError(nil)
		setShopButtonError(nil)
		setShowAcknowledgement(false)
	end, { data.universeId or 0 })

	React.useEffect(function()
		if
			state ~= nil
			and (state and managedPricingState == "AllOn" or not state and managedPricingState == "AllOff")
		then
			setState(nil)
		end
	end, { managedPricingState, state })

	React.useEffect(function()
		if shopButtonEnabled2 ~= nil and shopButtonEnabled2 == shopButtonEnabled then
			setShopButtonEnabled(nil)
		end
	end, { shopButtonEnabled2, shopButtonEnabled })

	local callback = React.useCallback(
		function(flag: boolean, flag2: boolean)
			local onUpdateManagedPricing = data.onUpdateManagedPricing

			if
				ref.current ~= current
				or ref2.current ~= nil
				or isManagedPricingPending
				or not permissionCanMonetize
				or onUpdateManagedPricing == nil
				or data.managedPricingStatus == nil
				or data.managedPricingStatus == "Disabled"
				or #eligibleProducts == 0
			then
				return
			end
			local list = {}
			for _, eligibleProduct in eligibleProducts do
				local id = tonumber(eligibleProduct.id)
				if id ~= nil then
					table.insert(list, id)
				end
			end
			if #list == 0 then
				setShowAcknowledgement(false)
				return
			end
			local current2 = {}
			ref2.current = current2

			setManagedPricingError(nil)
			setState(flag)
			setIsManagedPricingPending(true)
			local v = if flag2 and data.onAcceptManagedPricing ~= nil
				then data.onAcceptManagedPricing():andThen(function()
					if ref.current ~= current or ref2.current ~= current2 then
						return nil
					end
					return onUpdateManagedPricing(list, flag)
				end)
				else onUpdateManagedPricing(list, flag)

			v:andThen(function(p2)
				if ref.current ~= current or ref2.current ~= current2 then
					return
				end
				setShowAcknowledgement(false)
				if type(p2) == "table" and type(p2.errors) == "table" and #p2.errors > 0 then
					warn(
						`[MonetizationOptions] Managed Pricing update partially failed (universeId={tostring(p.universeId)})`
					)
					sendMonetizationEvent("MONETIZATION_OPTIONS_UPDATE_FAILURE", p, { -- inferred equivalent call
						action = "managed_pricing",
						failureType = "partial",
					})
					setState(nil)
					setManagedPricingError(labels.partialUpdateError)
				else
					sendMonetizationEvent("MONETIZATION_OPTIONS_UPDATE_SUCCESS", p, { -- inferred equivalent call
						action = "managed_pricing",
					})
				end
			end)
				:catch(function(err)
					if ref.current ~= current or ref2.current ~= current2 then
						return
					end
					warn(
						`[MonetizationOptions] Managed Pricing update failed (universeId={tostring(p.universeId)}): {formatLogError(err)}` -- inferred equivalent call
					)
					sendMonetizationEvent("MONETIZATION_OPTIONS_UPDATE_FAILURE", p, { -- inferred equivalent call
						action = "managed_pricing",
						failureType = "request",
					})
					setShowAcknowledgement(false)
					setState(nil)
					setManagedPricingError(labels.optionsUpdateError)
				end)
				:finally(function()
					if ref.current == current and ref2.current == current2 then
						ref2.current = nil
						setIsManagedPricingPending(false)
					end
				end)
		end,
		{
			permissionCanMonetize,
			eligibleProducts,
			isManagedPricingPending,
			labels.optionsUpdateError,
			labels.partialUpdateError,
			data.managedPricingStatus,
			data.onAcceptManagedPricing,
			data.onUpdateManagedPricing,
			p,
			current,
		}
	)

	local onManagedPricingChanged = React.useCallback(
		function(flag: boolean)
			if
				ref.current ~= current
				or not permissionCanMonetize
				or data.onUpdateManagedPricing == nil
				or data.managedPricingStatus == nil
				or data.managedPricingStatus == "Disabled"
				or #eligibleProducts == 0
			then
				return
			end
			if data.managedPricingStatus == "Pending" and flag then
				setShowAcknowledgement(true)
				return
			end
			callback(flag, false)
		end,
		{
			permissionCanMonetize,
			eligibleProducts,
			data.managedPricingStatus,
			data.onUpdateManagedPricing,
			callback,
		}
	)

	local onShopButtonChanged = React.useCallback(
		function(flag: boolean)
			local onSetShopButton = data.onSetShopButton

			if
				ref.current ~= current
				or ref3.current ~= nil
				or isShopButtonPending
				or not permissionCanMonetize
				or onSetShopButton == nil
			then
				return
			end

			local current2 = {}
			ref3.current = current2
			setShopButtonError(nil)
			setShopButtonEnabled(flag)
			setIsShopButtonPending(true)
			onSetShopButton(flag)
				:andThen(function()
					if ref.current ~= current or ref3.current ~= current2 then
						return
					end
					sendMonetizationEvent("MONETIZATION_OPTIONS_UPDATE_SUCCESS", p, { -- inferred equivalent call
						action = "shop_button",
					})
				end)
				:catch(function(err)
					if ref.current ~= current or ref3.current ~= current2 then
						return
					end
					warn(
						`[MonetizationOptions] Shop button update failed (universeId={tostring(p.universeId)}): {formatLogError(err)}` -- inferred equivalent call
					)
					sendMonetizationEvent("MONETIZATION_OPTIONS_UPDATE_FAILURE", p, { -- inferred equivalent call
						action = "shop_button",
						failureType = "request",
					})
					setShopButtonEnabled(nil)
					setShopButtonError(labels.optionsUpdateError)
				end)
				:finally(function()
					if ref.current == current and ref3.current == current2 then
						ref3.current = nil
						setIsShopButtonPending(false)
					end
				end)
		end,
		{
			permissionCanMonetize,
			isShopButtonPending,
			labels.optionsUpdateError,
			data.onSetShopButton,
			p,
			current,
		}
	)

	local displayedManagedPricingState = getDisplayedManagedPricingState(state, managedPricingState) -- inferred equivalent call

	return {
		loadStatus = loadStatus,
		canMonetize = permissionCanMonetize,
		canChangeManagedPricing = permissionCanMonetize
			and data.onUpdateManagedPricing ~= nil
			and #eligibleProducts > 0
			and displayedManagedPricingState ~= "Unavailable",
		managedPricingState = displayedManagedPricingState,
		managedPricingSupportingText = if #eligibleProducts == 0 and displayedManagedPricingState ~= "Unavailable"
			then labels.noEligibleProducts
			else nil,

		shopButtonEnabled = if shopButtonEnabled2 ~= nil then shopButtonEnabled2 else shopButtonEnabled,
		isManagedPricingPending = isManagedPricingPending,
		isShopButtonPending = isShopButtonPending,
		managedPricingError = managedPricingError,
		shopButtonError = shopButtonError,
		showAcknowledgement = showAcknowledgement,
		onManagedPricingChanged = onManagedPricingChanged,
		onShopButtonChanged = onShopButtonChanged,
		onConfirmManagedPricing = function()
			callback(true, true)
		end,
		onCancelManagedPricing = function()
			if not isManagedPricingPending then
				setShowAcknowledgement(false)
			end
		end,
		onRetry = data.onRetryOptions or function() end,
		labels = labels,
	}
end

local function getRegionalPricingViewState(
	data,
	selectedProduct,
	flag: boolean,
	productManagedPricingError: boolean,
	monetizationLocalization
)
	local kindRegionalPricingCapabilities = getKindRegionalPricingCapabilities(selectedProduct) -- inferred equivalent call
	local priceInRobux = if selectedProduct ~= nil then selectedProduct.priceInRobux else nil
	return {
		canUpdate = if kindRegionalPricingCapabilities ~= nil
			then data.onUpdateProductKindManagedPricing ~= nil
			else data.onUpdateProductManagedPricing ~= nil,
		canChangeKind = if FFlagBuildExperienceMonetizationKindRegionalPricing
			then flag and kindRegionalPricingCapabilities ~= nil and data.onUpdateProductKindManagedPricing ~= nil
			else nil,

		errorLabel = if kindRegionalPricingCapabilities ~= nil and productManagedPricingError
			then (if priceInRobux == nil then monetizationLocalization.kindPriceRequiredForRegionalPricing else monetizationLocalization.updateError)
			else nil,
	}
end

local function getInitialSelection(data, products) -- 1 equivalent call inferred from this helper
	local initialMode
	if FFlagBuildExperienceMonetizationNativeUI or data.initialMode ~= "options" then
		initialMode = data.initialMode
	end

	if initialMode == "detail" or FFlagBuildExperienceMonetizationProductEditing and initialMode == "edit" then
		return initialMode, products[1]
	end
	return initialMode, nil
end

local function useMonetizationLocalization()
	return useLocalization({
		composerPlaceholder =
			if FFlagBuildExperienceDeveloperProductContext then LocalizationStrings.CHAT_COMPOSER_PLACEHOLDER else nil,

		title = LocalizationStrings.MONETIZATION_TITLE,
		emptyTitle = LocalizationStrings.MONETIZATION_EMPTY_TITLE,
		emptyDescription = LocalizationStrings.MONETIZATION_EMPTY_DESCRIPTION,
		emptyCreateProduct = LocalizationStrings.MONETIZATION_EMPTY_CREATE_PRODUCT,
		createProductPrompt = LocalizationStrings.MONETIZATION_CREATE_PRODUCT_PROMPT,
		pricing = LocalizationStrings.MONETIZATION_PRICING,
		regionalPricing = LocalizationStrings.MONETIZATION_REGIONAL_PRICING,
		loading = LocalizationStrings.MONETIZATION_LOADING,
		loadErrorTitle = LocalizationStrings.BUILD_ELIGIBILITY_ERROR_TITLE,
		loadErrorDescription = LocalizationStrings.CHAT_ERROR_UPSTREAM_UNAVAILABLE,
		updateError = LocalizationStrings.CHAT_DEFAULT_FAILURE,
		retry = LocalizationStrings.MONETIZATION_RETRY,
		availableForPurchase = LocalizationStrings.MONETIZATION_AVAILABLE_FOR_PURCHASE,
		edit = LocalizationStrings.MONETIZATION_EDIT,
		editProduct = LocalizationStrings.MONETIZATION_EDIT_PRODUCT,
		name = LocalizationStrings.MONETIZATION_NAME,
		description = LocalizationStrings.MONETIZATION_DESCRIPTION,
		price = LocalizationStrings.MONETIZATION_PRICE,
		cancel = LocalizationStrings.MONETIZATION_CANCEL,
		save = LocalizationStrings.MONETIZATION_SAVE,
		nameRequiredError = LocalizationStrings.MONETIZATION_NAME_REQUIRED_ERROR,
		nameLengthError = LocalizationStrings.MONETIZATION_NAME_LENGTH_ERROR,
		descriptionLengthError = LocalizationStrings.MONETIZATION_DESCRIPTION_LENGTH_ERROR,
		priceError = LocalizationStrings.MONETIZATION_PRICE_ERROR,
		priceRequiredForSale = LocalizationStrings.MONETIZATION_PRICE_REQUIRED_FOR_SALE,
		moderationError = LocalizationStrings.MONETIZATION_MODERATION_ERROR,
		kindPriceRequiredForSale = if FFlagBuildExperienceMonetizationManageKinds
			then LocalizationStrings.MONETIZATION_PRICE_REQUIRED_FOR_KIND_SALE
			else nil,

		kindPriceRequiredForRegionalPricing = if FFlagBuildExperienceMonetizationKindRegionalPricing
			then LocalizationStrings.MONETIZATION_PRICE_REQUIRED_FOR_REGIONAL_PRICING
			else nil,
	})
end

local function useMonetizationPageViewModel(data)
	local monetizationLocalization = useMonetizationLocalization()
	local products = data.products or v2
	local initialSelection, data2 = getInitialSelection(data, products) -- inferred equivalent call
	local result = React.useMemo(function()
		return {
			universeId = data.universeId,
			placeId = data.placeId,
			conversationId = data.sessionId,
			messageId = nil,
			turnId = nil,
			chatOpenId = nil,
		}
	end, { data.placeId or 0, data.sessionId or "", data.universeId or 0 })
	local current = React.useMemo(function()
		return {}
	end, { data.universeId or 0 })
	local ref = React.useRef(nil)
	React.useLayoutEffect(function()
		ref.current = current
		return function()
			if ref.current == current then
				ref.current = nil
			end
		end
	end, { current })
	local v = v4
	if FFlagBuildExperienceMonetizationNativeUI then
		v = useOptionsState(data, products, result, ref, current)
	end
	local flag = not FFlagBuildExperienceMonetizationMultiKind
		or data.permissionLoadStatus == "Ready" and data.permissionCanMonetize == true
	local text = #products > 0 and "catalog" or "empty"
	local mode, setMode = React.useState(initialSelection or text)

	local state, setState = React.useState(data2)
	local state2
	local fn = noop
	local state3 = {}
	local fn2 = noop
	if FFlagBuildExperienceMonetizationMultiKind then
		state2, fn = React.useState(if data2 ~= nil then productIdentity(data2) else nil) -- inferred equivalent call

		state3, fn2 = React.useState({})
	end

	local product
	if FFlagBuildExperienceMonetizationMultiKind then
		product = findProduct(products, state2) -- inferred equivalent call
	end

	local selectedProduct = if FFlagBuildExperienceMonetizationMultiKind
		then (if product ~= nil then applyProductOverrides(
			product,
			if state2 ~= nil then state3[state2] else nil
		) else nil)
		else state

	local isProductManagedPricingPending, setIsProductManagedPricingPending = React.useState(false)
	local productManagedPricingError, setProductManagedPricingError = React.useState(false)
	local ref2 = React.useRef(nil)
	local v5 = v3
	if FFlagBuildExperienceMonetizationProductEditing then
		v5 = useManageProductState(data2)
	end
	local selectedProductIdRef = v5.selectedProductIdRef
	local isProductSaleStatusPending = v5.isProductSaleStatusPending
	local setIsProductSaleStatusPending = v5.setIsProductSaleStatusPending
	local productSaleStatusError = v5.productSaleStatusError
	local setProductSaleStatusError = v5.setProductSaleStatusError
	local isProductEditPending = v5.isProductEditPending
	local setIsProductEditPending = v5.setIsProductEditPending
	local productEditError = v5.productEditError
	local setProductEditError = v5.setProductEditError
	local editName = v5.editName
	local setEditName = v5.setEditName
	local editDescription = v5.editDescription
	local setEditDescription = v5.setEditDescription
	local editPrice = v5.editPrice
	local setEditPrice = v5.setEditPrice

	React.useLayoutEffect(function()
		ref2.current = nil
		setMode(initialSelection or text)
		if FFlagBuildExperienceMonetizationMultiKind then
			fn(if data2 ~= nil then productIdentity(data2) else nil) -- inferred equivalent call
			fn2({})
		else
			setState(data2)
		end
		setIsProductManagedPricingPending(false)
		setProductManagedPricingError(false)
		if FFlagBuildExperienceMonetizationProductEditing then
			selectedProductIdRef.current = if data2 ~= nil then productIdentity(data2) else nil -- inferred equivalent call

			setIsProductSaleStatusPending(false)
			setProductSaleStatusError(false)
			setIsProductEditPending(false)
			setProductEditError(nil)
			setEditName(if data2 ~= nil then data2.name else "")
			setEditDescription(if data2 ~= nil then data2.description else "")
			setEditPrice(
				if data2 ~= nil and data2.priceInRobux ~= nil then tostring(data2.priceInRobux) else ""
			)
		end
	end, { data.universeId or 0 })
	React.useEffect(function()
		sendMonetizationEvent("MONETIZATION_ENTRY_CLICK", result, { source = "monetization_page" }) -- inferred equivalent call
		sendMonetizationEvent("MONETIZATION_PAGE_IMPRESSION", result) -- inferred equivalent call
	end, { result })

	React.useEffect(function()
		if initialSelection == nil and (mode == "catalog" or mode == "empty") and mode ~= text then
			setMode(text)
		end
	end, { text, initialSelection, mode })

	if FFlagBuildExperienceMonetizationMultiKind then
		React.useEffect(function()
			if state2 ~= nil and findProduct(products, state2) == nil then -- inferred equivalent call
				selectedProductIdRef.current = nil
				fn(nil)
				setMode(text)
			end
			clearReadBackOverrides(products, state3, fn2)
		end, { text, state3, products, state2 })
	end

	local onClose = React.useCallback(
		function()
			sendMonetizationEvent("MONETIZATION_CLOSE_CLICK", result, { mode = tostring(mode) }) -- inferred equivalent call
			if FFlagBuildExperienceMonetizationProductEditing and mode == "edit" then
				if isProductEditPending or ref2.current ~= nil then
					return
				end
				setProductEditError(nil)
				setMode("detail")
			elseif mode == "detail" then
				if FFlagBuildExperienceMonetizationProductEditing then
					selectedProductIdRef.current = nil
				end
				if FFlagBuildExperienceMonetizationMultiKind then
					fn(nil)
				else
					setState(nil)
				end
				setMode(text)
			elseif FFlagBuildExperienceMonetizationNativeUI and mode == "options" and initialSelection ~= "options" then
				setMode(text)
			else
				data.onClose()
			end
		end,
		{
			text,
			if FFlagBuildExperienceMonetizationProductEditing then isProductEditPending else nil,
			mode,
			initialSelection,
			data.onClose,
			result,
			setProductEditError,
		}
	)

	local onProductActivated = React.useCallback(function(p: string)
		for _, product in products do
			if productIdentity(product) == p then -- inferred equivalent call
				local v = { productId = product.id }
				if FFlagBuildExperienceMonetizationMultiKind then
					v.productKind = product.productKind
				end
				sendMonetizationEvent("MONETIZATION_PRODUCT_CLICK", result, v) -- inferred equivalent call
				if FFlagBuildExperienceMonetizationProductEditing then
					setProductManagedPricingError(false)
					setProductSaleStatusError(false)
					setProductEditError(nil)
				end
				if FFlagBuildExperienceMonetizationProductEditing then
					selectedProductIdRef.current = productIdentity(product) -- inferred equivalent call
				end
				if FFlagBuildExperienceMonetizationMultiKind then
					fn(p)
				else
					setState(product)
				end
				setMode("detail")
				return
			end
		end
	end, { products, setProductEditError, setProductSaleStatusError, result })

	local function onOpenOptions() end
	if FFlagBuildExperienceMonetizationNativeUI then
		onOpenOptions = React.useCallback(function()
			setMode("options")
		end, {})
	end

	local onProductManagedPricingChanged = React.useCallback(
		function(flag2: boolean)
			local selectedProduct2 = selectedProduct
			local id = if selectedProduct2 ~= nil then tonumber(selectedProduct2.id) else nil
			local flag3 = false
			local onUpdateProductManagedPricing = data.onUpdateProductManagedPricing
			local kindRegionalPricingCapabilities = getKindRegionalPricingCapabilities(selectedProduct2) -- inferred equivalent call
			local onUpdateProductKindManagedPricing = data.onUpdateProductKindManagedPricing

			if
				ref.current == current
				and ref2.current == nil
				and selectedProduct2 ~= nil
				and (canManageProduct(selectedProduct2) or kindRegionalPricingCapabilities ~= nil) -- inferred equivalent call
				and flag
				and not (
					(if kindRegionalPricingCapabilities ~= nil then onUpdateProductKindManagedPricing == nil else id == nil or onUpdateProductManagedPricing == nil)
					or isProductManagedPricingPending
					or FFlagBuildExperienceMonetizationProductEditing and isProductSaleStatusPending
					or isProductMutationDisabled(selectedProduct2) -- inferred equivalent call
				)
			then
				flag3 = true
			end

			if not flag3 then
				return
			end
			if FFlagBuildExperienceMonetizationNativeUI and flag2 and selectedProduct2.priceInRobux == nil then
				setProductManagedPricingError(true)
				return
			end
			local current2 = {}
			ref2.current = current2
			local productKind = if kindRegionalPricingCapabilities ~= nil then selectedProduct2.productKind else nil
			sendMonetizationEvent("MONETIZATION_MANAGED_PRICING_CLICK", result, { -- inferred equivalent call
				isEnabled = tostring(flag2),
				productId = selectedProduct2.id,
				productKind = productKind,
			})
			local clone = table.clone(selectedProduct2)
			clone.isManagedPricingEnabled = flag2
			if FFlagBuildExperienceMonetizationMultiKind then
				fn2(withOverride(clone, "managedPricing")) -- inferred equivalent call
			else
				setState(clone)
			end
			setProductManagedPricingError(false)
			setIsProductManagedPricingPending(true)
			local v
			if kindRegionalPricingCapabilities ~= nil then
				v = onUpdateProductKindManagedPricing(
					selectedProduct2.productKind,
					selectedProduct2.id,
					flag2
				)
			else
				v = onUpdateProductManagedPricing(id, flag2)
			end

			v:andThen(function()
				if ref.current ~= current or ref2.current ~= current2 then
					return
				end
				sendMonetizationEvent("MONETIZATION_PRODUCT_UPDATE_SUCCESS", result, { -- inferred equivalent call
					action = "managed_pricing",
					productId = selectedProduct2.id,
					productKind = productKind,
				})
			end)
				:catch(function(err)
					if ref.current ~= current or ref2.current ~= current2 then
						return
					end
					logProductMutationFailure("managed_pricing", selectedProduct2, err) -- inferred equivalent call
					if FFlagBuildExperienceMonetizationMultiKind then
						fn2(withoutOverride(productIdentity(selectedProduct2), "managedPricing")) -- inferred equivalent call
					end
					sendMonetizationEvent("MONETIZATION_PRODUCT_UPDATE_FAILURE", result, { -- inferred equivalent call
						action = "managed_pricing",
						productId = selectedProduct2.id,
						productKind = productKind,
					})

					if
						not FFlagBuildExperienceMonetizationProductEditing
						or selectedProductIdRef.current == productIdentity(selectedProduct2) -- inferred equivalent call
					then
						if not FFlagBuildExperienceMonetizationMultiKind then
							setState(selectedProduct2)
						end
						setProductManagedPricingError(true)
					end
				end)
				:finally(function()
					if ref.current == current and ref2.current == current2 then
						ref2.current = nil
						setIsProductManagedPricingPending(false)
					end
				end)
		end,
		{
			flag,
			isProductManagedPricingPending,
			if FFlagBuildExperienceMonetizationProductEditing then isProductSaleStatusPending else nil,
			data.onUpdateProductManagedPricing,
			selectedProduct,
			result,
			current,
			data.onUpdateProductKindManagedPricing or false,
		}
	)

	local onProductSaleStatusChanged = React.useCallback(
		function(flag2: boolean)
			local selectedProduct2 = selectedProduct
			local id = if selectedProduct2 ~= nil then tonumber(selectedProduct2.id) else nil
			local flag3 = false
			local onUpdateProductSaleStatus = data.onUpdateProductSaleStatus
			local kindSaleCapabilities = getKindSaleCapabilities(selectedProduct2) -- inferred equivalent call
			local onUpdateProductKindSaleStatus = data.onUpdateProductKindSaleStatus

			if
				FFlagBuildExperienceMonetizationProductEditing
				and ref.current == current
				and ref2.current == nil
				and selectedProduct2 ~= nil
				and (canManageProduct(selectedProduct2) or kindSaleCapabilities ~= nil) -- inferred equivalent call
				and flag
				and not (
					(if kindSaleCapabilities ~= nil then onUpdateProductKindSaleStatus == nil else id == nil or onUpdateProductSaleStatus == nil)
					or isProductSaleStatusPending
					or isProductManagedPricingPending
					or isProductMutationDisabled(selectedProduct2) -- inferred equivalent call
				)
			then
				flag3 = true
			end

			if not flag3 then
				return
			end

			if
				FFlagBuildExperienceMonetizationNativeUI
				and flag2
				and selectedProduct2.priceInRobux == nil
				and (kindSaleCapabilities == nil or kindSaleCapabilities.priceRequiredForSale)
			then
				setProductSaleStatusError(true)
				return
			end
			local current2 = {}
			ref2.current = current2
			local productKind = if kindSaleCapabilities ~= nil then selectedProduct2.productKind else nil
			sendMonetizationEvent("MONETIZATION_SALE_STATUS_CLICK", result, { -- inferred equivalent call
				isEnabled = tostring(flag2),
				productId = selectedProduct2.id,
				productKind = productKind,
			})
			local clone = table.clone(selectedProduct2)
			clone.isForSale = flag2
			if FFlagBuildExperienceMonetizationMultiKind then
				fn2(withOverride(clone, "saleStatus")) -- inferred equivalent call
			else
				setState(clone)
			end
			setProductSaleStatusError(false)
			setIsProductSaleStatusPending(true)
			local v
			if kindSaleCapabilities ~= nil then
				v = onUpdateProductKindSaleStatus(
					selectedProduct2.productKind,
					selectedProduct2.id,
					flag2
				)
			else
				v = onUpdateProductSaleStatus(id, flag2)
			end

			v:andThen(function()
				if ref.current ~= current or ref2.current ~= current2 then
					return
				end
				sendMonetizationEvent("MONETIZATION_PRODUCT_UPDATE_SUCCESS", result, { -- inferred equivalent call
					action = "sale_status",
					productId = selectedProduct2.id,
					productKind = productKind,
				})
			end)
				:catch(function(err)
					if ref.current ~= current or ref2.current ~= current2 then
						return
					end
					logProductMutationFailure("sale_status", selectedProduct2, err) -- inferred equivalent call
					if FFlagBuildExperienceMonetizationMultiKind then
						fn2(withoutOverride(productIdentity(selectedProduct2), "saleStatus")) -- inferred equivalent call
					end
					sendMonetizationEvent("MONETIZATION_PRODUCT_UPDATE_FAILURE", result, { -- inferred equivalent call
						action = "sale_status",
						productId = selectedProduct2.id,
						productKind = productKind,
					})
					if selectedProductIdRef.current == productIdentity(selectedProduct2) then -- inferred equivalent call
						if not FFlagBuildExperienceMonetizationMultiKind then
							setState(selectedProduct2)
						end
						setProductSaleStatusError(true)
					end
				end)
				:finally(function()
					if ref.current == current and ref2.current == current2 then
						ref2.current = nil
						setIsProductSaleStatusPending(false)
					end
				end)
		end,
		{
			flag,
			isProductManagedPricingPending,
			isProductSaleStatusPending,
			data.onUpdateProductSaleStatus,
			selectedProduct,
			setIsProductSaleStatusPending,
			setProductSaleStatusError,
			result,
			current,
			data.onUpdateProductKindSaleStatus or false,
		}
	)

	local onUpdateProductKind = data.onUpdateProductKind or false
	local onOpenProductEdit = React.useCallback(
		function()
			if
				not FFlagBuildExperienceMonetizationProductEditing
				or selectedProduct == nil
				or not canOpenProductEdit(data, selectedProduct) -- inferred equivalent call
				or not flag
				or isProductMutationDisabled(selectedProduct) -- inferred equivalent call
			then
				return
			end

			sendMonetizationEvent("MONETIZATION_EDIT_CLICK", result, getEditTelemetryParameters(selectedProduct)) -- inferred equivalent call
			setEditName(selectedProduct.name)
			setEditDescription(selectedProduct.description)
			setEditPrice(if selectedProduct.priceInRobux ~= nil then tostring(selectedProduct.priceInRobux) else "")
			setProductEditError(nil)
			setMode("edit")
		end,
		{
			flag,
			onUpdateProductKind,
			selectedProduct,
			setEditDescription,
			setEditName,
			setEditPrice,
			setProductEditError,
			result,
		}
	)

	local onEditNameChanged = React.useCallback(function(editName: string)
		setEditName(editName)
		setProductEditError(nil)
	end, {})
	local onEditDescriptionChanged = React.useCallback(function(editDescription: string)
		setEditDescription(editDescription)
		setProductEditError(nil)
	end, {})
	local onEditPriceChanged = React.useCallback(function(editPrice: string)
		setEditPrice(editPrice)
		setProductEditError(nil)
	end, {})
	local onCancelProductEdit = React.useCallback(
		function()
			if isProductEditPending or ref2.current ~= nil then
				return
			end

			sendMonetizationEvent("MONETIZATION_EDIT_CANCEL_CLICK", result, if selectedProduct ~= nil then { -- inferred equivalent call
				productId = selectedProduct.id,
			} else nil)

			setProductEditError(nil)
			setMode("detail")
		end,
		{
			isProductEditPending,
			selectedProduct,
			result,
		}
	)

	local onSaveProductEdit = React.useCallback(
		function()
			local selectedProduct2 = selectedProduct
			local productEditSubmit
			if selectedProduct2 ~= nil then
				productEditSubmit = resolveProductEditSubmit(data, selectedProduct2)
			end

			if
				not FFlagBuildExperienceMonetizationProductEditing
				or ref.current ~= current
				or ref2.current ~= nil
				or selectedProduct2 == nil
				or not canEditProduct(selectedProduct2) -- inferred equivalent call
				or not flag
				or productEditSubmit == nil
				or isProductEditPending
			then
				return
			end

			local editTelemetryParameters = getEditTelemetryParameters(selectedProduct2) -- inferred equivalent call
			sendMonetizationEvent("MONETIZATION_EDIT_SAVE_CLICK", result, editTelemetryParameters) -- inferred equivalent call

			local editedProductName = getEditedProductName(selectedProduct2, editName) -- inferred equivalent call

			local productEditError, priceInRobux = validateProductEdit(
				selectedProduct2,
				editedProductName,
				editDescription,
				editPrice,
				monetizationLocalization
			)
			if productEditError ~= nil then
				setProductEditError(productEditError)
				return
			end
			local current2 = {}
			ref2.current = current2

			setProductEditError(nil)
			setIsProductEditPending(true)
			productEditSubmit({
				name = editedProductName,
				description = editDescription,
				priceInRobux = priceInRobux,
			}):andThen(function(data)
				if ref.current ~= current or ref2.current ~= current2 then
					return
				end
				local clone = table.clone(editTelemetryParameters)
				clone.action = "product_details"

				sendMonetizationEvent("MONETIZATION_PRODUCT_UPDATE_SUCCESS", result, clone) -- inferred equivalent call

				local clone2, v = applyProductEditResult(
					selectedProduct2,
					data,
					editedProductName,
					editDescription,
					priceInRobux
				)
				if FFlagBuildExperienceMonetizationMultiKind then
					fn2(withOverride(clone2, "details")) -- inferred equivalent call
				else
					setState(clone2)
				end
				setProductManagedPricingError(false)
				setProductSaleStatusError(false)
				if v then
					setProductEditError(monetizationLocalization.moderationError)
				elseif
					not FFlagBuildExperienceMonetizationMultiKind
					or selectedProductIdRef.current == productIdentity(selectedProduct2) -- inferred equivalent call
				then
					setMode("detail")
				end
			end)
				:catch(function(err)
					if ref.current ~= current or ref2.current ~= current2 then
						return
					end
					logProductMutationFailure("product_details", selectedProduct2, err) -- inferred equivalent call
					local clone = table.clone(editTelemetryParameters)
					clone.action = "product_details"

					sendMonetizationEvent("MONETIZATION_PRODUCT_UPDATE_FAILURE", result, clone) -- inferred equivalent call

					setProductEditError(monetizationLocalization.updateError)
				end)
				:finally(function()
					if ref.current == current and ref2.current == current2 then
						ref2.current = nil
						setIsProductEditPending(false)
					end
				end)
		end,
		{
			flag,
			editDescription,
			editName,
			editPrice,
			isProductEditPending,
			monetizationLocalization.descriptionLengthError,
			monetizationLocalization.moderationError,
			monetizationLocalization.nameLengthError,
			monetizationLocalization.nameRequiredError,
			monetizationLocalization.priceError,
			monetizationLocalization.updateError,
			data.onUpdateProduct,
			onUpdateProductKind,
			selectedProduct,
			setIsProductEditPending,
			setProductEditError,
			setProductSaleStatusError,
			result,
			current,
		}
	)

	local onComposerActivated = data.onComposerActivated or data.onClose
	local canEditOnBuild = data.canEditOnBuild ~= false
	local canCreateProduct = flag
	if FFlagBuildCheckGamePermissions and data.permissionLoadStatus ~= nil then
		canCreateProduct = data.permissionLoadStatus == "Ready" and data.permissionCanMonetize == true
	end
	local chatActions
	local onScreenKeyboardHeight
	if FFlagBuildExperienceDeveloperProductContext then
		local composerText, setComposerText = React.useBinding("")
		local ref3 = React.useRef(nil)
		onScreenKeyboardHeight = useOnScreenKeyboardHeight()
		React.useEffect(
			function()
				setComposerText("")
			end,
			{
				data.universeId or 0,
				data.sessionId or "",
				if selectedProduct ~= nil then selectedProduct.id else "",
				setComposerText,
			}
		)
		local onSend = React.useCallback(
			function(): boolean
				local text = trim(composerText:getValue()) -- inferred equivalent call
				if text == "" or mode ~= "detail" or selectedProduct == nil or data.universeId == nil then
					return false
				end
				GetBuildPromptDraftStore().queueDraft({
					universeId = data.universeId,
					sessionId = data.sessionId,
					text = text,
					autoSend = true,
					resourceAttachments = {
						{
							type = "resource_link",
							name = selectedProduct.name,
							uri = productResourceUrl(data.universeId, selectedProduct),
							mimeType = "application/json",
						},
					},
				})
				setComposerText("")
				if ref3.current ~= nil then
					ref3.current.releaseFocus()
				end
				onComposerActivated()
				return true
			end,
			{
				composerText,
				onComposerActivated,
				mode,
				data.sessionId,
				data.universeId,
				selectedProduct,
				setComposerText,
			}
		)

		local getDictationTelemetryGranularity
		if FFlagBuildExperienceComposerDictation then
			getDictationTelemetryGranularity = useDictationTelemetryGranularity(
				data.universeId,
				data.placeId,
				data.sessionId
			)
		end

		if
			mode == "detail"
			and selectedProduct ~= nil
			and hasProductComposer(selectedProduct) -- inferred equivalent call
			and data.universeId ~= nil
		then
			chatActions = {
				composerText = composerText,
				onComposerChanged = if FFlagBuildChatLimitAndroidComposerText
					then function(p: string)
						setComposerText(limitComposerText(p))
					end
					else setComposerText,

				placeholder = monetizationLocalization.composerPlaceholder,
				textBoxRef = ref3,
				isAssistantResponding = false,
				canSendWhileResponding = false,
				allowImageAttachments = false,
				isSingleLine = if FFlagBuildExperienceSingleLineComposer then true else nil,
				tracksExternalText = true,
				onSend = onSend,
				onStop = function() end,
				isReadOnly = not canEditOnBuild,
				dictationSurface = FFlagBuildExperienceComposerDictation and "monetization_detail" or nil,
				getDictationTelemetryGranularity = getDictationTelemetryGranularity,
				isDictationSurfaceVisible = data.isDictationSurfaceVisible,
			}
		else
			chatActions = nil
		end
	end
	local onOpenCreate = React.useCallback(
		function()
			if not canCreateProduct then
				return
			end
			sendMonetizationEvent("MONETIZATION_CREATE_CLICK", result) -- inferred equivalent call
			if data.onCreateProduct ~= nil then
				data.onCreateProduct()
				return
			end
			GetBuildPromptDraftStore().queueDraft({
				universeId = data.universeId,
				sessionId = data.sessionId,
				text = monetizationLocalization.createProductPrompt,
			})
			onComposerActivated()
		end,
		{
			onComposerActivated,
			monetizationLocalization.createProductPrompt,
			canCreateProduct,
			data.onCreateProduct,
			data.sessionId,
			data.universeId,
			result,
		}
	)
	local onRetryCatalog = React.useCallback(function()
		sendMonetizationEvent("MONETIZATION_RETRY_CLICK", result) -- inferred equivalent call
		if data.onRetryCatalog ~= nil then
			data.onRetryCatalog()
		end
	end, { data.onRetryCatalog, result })
	local onRetryCatalogSource
	if FFlagBuildExperienceMonetizationMultiKind then
		onRetryCatalogSource = React.useCallback(function(catalogKind)
			sendMonetizationEvent("MONETIZATION_RETRY_CLICK", result, { catalogKind = tostring(catalogKind) }) -- inferred equivalent call
			if data.onRetryCatalogSource ~= nil then
				data.onRetryCatalogSource(catalogKind)
			end
		end, { data.onRetryCatalogSource, result })
	end
	local kindSaleCapabilities = getKindSaleCapabilities(selectedProduct) -- inferred equivalent call
	local priceInRobux = if selectedProduct ~= nil then selectedProduct.priceInRobux else nil
	local regionalPricingViewState = getRegionalPricingViewState(
		data,
		selectedProduct,
		flag,
		productManagedPricingError,
		monetizationLocalization
	)
	local kindEditState = getKindEditState(selectedProduct, flag, data)
	return {
		mode = mode,
		keyboardHeight = if FFlagBuildExperienceDeveloperProductContext
			then (if mode == "detail" then onScreenKeyboardHeight else 0)
			else nil,

		chatActions = chatActions,
		products = products,
		catalogSources = data.catalogSources,
		showOptions = FFlagBuildExperienceMonetizationNativeUI and data.showOptions == true,
		optionsLoadStatus = v.loadStatus,
		canMonetize = v.canMonetize,
		canCreateProduct = canCreateProduct,
		canChangeManagedPricing = v.canChangeManagedPricing,
		managedPricingState = v.managedPricingState,
		managedPricingSupportingText = v.managedPricingSupportingText,
		shopButtonEnabled = v.shopButtonEnabled,
		isOptionsManagedPricingPending = v.isManagedPricingPending,
		isShopButtonPending = v.isShopButtonPending,
		managedPricingError = v.managedPricingError,
		shopButtonError = v.shopButtonError,
		showManagedPricingAcknowledgement = v.showAcknowledgement,
		disableDialogPortal = data.disableDialogPortal,
		selectedProduct = selectedProduct,
		isProductDisabled = data.isProductDisabled == true
			or (canManageProduct(selectedProduct) or getKindSaleCapabilities(selectedProduct) ~= nil) -- inferred equivalent call
				and isProductMutationDisabled(selectedProduct), -- inferred equivalent call

		isProductManagedPricingPending = isProductManagedPricingPending,
		isProductSaleStatusPending = isProductSaleStatusPending,
		isProductEditPending = isProductEditPending,
		canUpdateProductManagedPricing = regionalPricingViewState.canUpdate,
		canManageProduct = FFlagBuildExperienceMonetizationProductEditing
			and canManageProduct(selectedProduct) -- inferred equivalent call
			and flag
			and data.onUpdateProductSaleStatus ~= nil
			and data.onUpdateProduct ~= nil,
		canChangeKindManagedPricing = regionalPricingViewState.canChangeKind,
		canEditKindProduct = kindEditState.canEdit,
		canEditName = kindEditState.canEditName,
		canEditPrice = kindEditState.canEditPrice,
		canChangeSaleStatus = if FFlagBuildExperienceMonetizationManageKinds
			then flag and getKindSaleCapabilities(selectedProduct) ~= nil and data.onUpdateProductKindSaleStatus ~= nil -- inferred equivalent call
			else nil,

		productManagedPricingError = productManagedPricingError,
		productManagedPricingErrorLabel = regionalPricingViewState.errorLabel,
		productSaleStatusError = productSaleStatusError ~= false,
		productSaleStatusErrorLabel = if FFlagBuildExperienceMonetizationManageKinds and productSaleStatusError and kindSaleCapabilities ~= nil
			then (if kindSaleCapabilities.priceRequiredForSale and priceInRobux == nil then monetizationLocalization.kindPriceRequiredForSale else monetizationLocalization.updateError)
			else nil,

		productEditError = productEditError,
		editName = editName,
		editDescription = editDescription,
		editPrice = editPrice,
		catalogStatus = data.catalogStatus or "Ready",
		emptyTitle = monetizationLocalization.emptyTitle,
		emptyDescription = monetizationLocalization.emptyDescription,
		onClose = onClose,
		onOpenCreate = onOpenCreate,
		onOpenOptions = onOpenOptions,
		onManagedPricingChanged = v.onManagedPricingChanged,
		onShopButtonChanged = v.onShopButtonChanged,
		onConfirmManagedPricing = v.onConfirmManagedPricing,
		onCancelManagedPricing = v.onCancelManagedPricing,
		onRetryOptions = v.onRetry,
		onProductActivated = onProductActivated,
		onProductManagedPricingChanged = onProductManagedPricingChanged,
		onProductSaleStatusChanged = onProductSaleStatusChanged,
		onOpenProductEdit = onOpenProductEdit,
		onEditNameChanged = onEditNameChanged,
		onEditDescriptionChanged = onEditDescriptionChanged,
		onEditPriceChanged = onEditPriceChanged,
		onCancelProductEdit = onCancelProductEdit,
		onSaveProductEdit = onSaveProductEdit,
		onRetryCatalog = onRetryCatalog,
		onRetryCatalogSource = onRetryCatalogSource,
		labels = {
			title = monetizationLocalization.title,
			options = v.labels.options,
			pricingOptions = v.labels.pricingOptions,
			pricingOptionsDescription = v.labels.pricingOptionsDescription,
			managedPricing = v.labels.managedPricing,
			managedPricingDescription = v.labels.managedPricingDescription,
			shopUI = v.labels.shopUI,
			shopButton = v.labels.shopButton,
			shopButtonDescription = v.labels.shopButtonDescription,
			optionsLoadError = v.labels.optionsLoadError,
			permissionDenied = v.labels.permissionDenied,
			mixed = v.labels.mixed,
			unavailable = v.labels.unavailable,
			noEligibleProducts = v.labels.noEligibleProducts,
			optionsUpdateError = v.labels.optionsUpdateError,
			partialUpdateError = v.labels.partialUpdateError,
			acknowledgementTitle = v.labels.acknowledgementTitle,
			acknowledgementDescription = v.labels.acknowledgementDescription,
			agree = v.labels.agree,
			emptyCreateProduct = monetizationLocalization.emptyCreateProduct,
			pricing = monetizationLocalization.pricing,
			regionalPricing = monetizationLocalization.regionalPricing,
			loading = monetizationLocalization.loading,
			loadErrorTitle = monetizationLocalization.loadErrorTitle,
			loadErrorDescription = monetizationLocalization.loadErrorDescription,
			retry = monetizationLocalization.retry,
			updateError = monetizationLocalization.updateError,
			availableForPurchase = monetizationLocalization.availableForPurchase,
			edit = monetizationLocalization.edit,
			editProduct = monetizationLocalization.editProduct,
			name = monetizationLocalization.name,
			description = monetizationLocalization.description,
			price = monetizationLocalization.price,
			priceError = monetizationLocalization.priceError,
			priceRequiredForSale = monetizationLocalization.priceRequiredForSale,
			cancel = monetizationLocalization.cancel,
			save = monetizationLocalization.save,
		},
	}
end

return useMonetizationPageViewModel