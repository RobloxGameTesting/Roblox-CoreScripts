local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local DeveloperProduct = require(parent.DataHydration.DeveloperProduct)
local DeveloperSubscription = require(parent.DataHydration.DeveloperSubscription)
local GamePassConfig = require(parent.DataHydration.GamePassConfig)
local GamePermissions = require(parent.DataHydration.GamePermissions)
local MonetizationOptions = require(parent.DataHydration.MonetizationOptions)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local Localization = require(parent.Localization)
local Promise = require(parent.Promise)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local createManageDevProductStore = require(BuildExperience.Chat.createManageDevProductStore)
local createManageMonetizationOptionsStore = require(BuildExperience.Chat.createManageMonetizationOptionsStore)
local MonetizationPageView = require(script.Parent.MonetizationPageView)
local getProductKindCapabilities = require(script.Parent.getProductKindCapabilities)
local mapDeveloperProductsToMonetizationProducts = require(script.Parent.mapDeveloperProductsToMonetizationProducts)
local mapMonetizationCatalog = require(script.Parent.mapMonetizationCatalog)
local useMonetizationPageViewModel = require(script.Parent.useMonetizationPageViewModel)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local useGamePermissions = require(BuildExperience.useGamePermissions)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FFlagBuildExperienceManageDevProduct = require(BuildExperience.Flags.FFlagBuildExperienceManageDevProduct)
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)
local FFlagBuildExperienceMonetizationMultiKind = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationMultiKind)

local FFlagBuildExperienceMonetizationProductEditing = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationProductEditing)
local FFlagBuildExperienceMonetizationManageKinds = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationManageKinds)

local FFlagBuildExperienceMonetizationKindRegionalPricing = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationKindRegionalPricing)

local FFlagBuildExperienceDevProductModerationReadback = require(BuildExperience.Flags.FFlagBuildExperienceDevProductModerationReadback)
local v = FFlagBuildExperienceManageDevProduct or FFlagBuildExperienceMonetizationNativeUI

local function normalizeSourceStatus(kind: string, isIncomplete: boolean): string -- 3 equivalent calls inferred from this helper
	if isIncomplete or kind == "Failed" then
		return "Failed"
	elseif kind == "Ready" then
		return "Ready"
	end
	return "NotReady"
end

local signal = Signals.createSignal(nil)
local signal2 = Signals.createSignal(nil)
local signal3 = Signals.createSignal(nil)
local signal4 = Signals.createSignal(nil)
local signal5 = Signals.createSignal(nil)
local signal6 = Signals.createSignal(nil)
local signal7 = Signals.createSignal(nil)
local signal8 = Signals.createSignal("Ready")
local signal9 = Signals.createSignal("NotReady")
local computed = Signals.createComputed(function()
	return createManageDevProductStore()
end)
local computed2 = Signals.createComputed(function()
	return createManageMonetizationOptionsStore()
end)

local function combineCatalogStatus(catalogSources) -- 1 equivalent call inferred from this helper
	local text = "Ready"
	for _, catalogSource in catalogSources do
		if catalogSource.status == "Failed" then
			return "Failed"
		elseif catalogSource.status ~= "Ready" then
			text = "NotReady"
		end
	end
	return text
end

local function useMixedCatalog(props, p, developerProducts, current, data, p2)
	local signalState = SignalsReact.useSignalState(GamePassConfig.getGamePassConfigStore)
	local signalState2 = SignalsReact.useSignalState(DeveloperSubscription.getDeveloperSubscriptionStore)
	local signalState3 = SignalsReact.useSignalState(signalState.getAccountResetGeneration)
	local signalState4 = SignalsReact.useSignalState(signalState2.getAccountResetGeneration)
	local gamePasses = React.useMemo(
		function()
			if props.products ~= nil or props.universeId == nil then
				return nil
			end
			return signalState.fetchGamePasses(props.universeId)
		end,
		{
			signalState3,
			signalState,
			props.products ~= nil,
			props.universeId or 0,
		}
	)
	local subscriptions = React.useMemo(
		function()
			if props.products ~= nil or props.universeId == nil then
				return nil
			end
			return signalState2.fetchSubscriptions(props.universeId)
		end,
		{
			props.products ~= nil,
			props.universeId or 0,
			signalState4,
			signalState2,
		}
	)

	local gamePassCatalog = SignalsReact.useSignalState(if gamePasses ~= nil then gamePasses.data else signal2)
	local signalState5 = SignalsReact.useSignalState(
		if gamePasses ~= nil then gamePasses.status else signal8
	)
	local subscriptionCatalog = SignalsReact.useSignalState(
		if subscriptions ~= nil then subscriptions.data else signal3
	)
	local signalState6 = SignalsReact.useSignalState(
		if subscriptions ~= nil then subscriptions.status else signal8
	)
	local isIncomplete = developerProducts ~= nil and developerProducts.nextPageToken ~= nil
	local isIncomplete2 = gamePassCatalog ~= nil and gamePassCatalog.isIncomplete == true
	local isIncomplete3 = subscriptionCatalog ~= nil and subscriptionCatalog.isIncomplete == true
	local sourceStatus = normalizeSourceStatus(current, isIncomplete) -- inferred equivalent call
	local sourceStatus2 = normalizeSourceStatus(signalState5, isIncomplete2) -- inferred equivalent call
	local sourceStatus3 = normalizeSourceStatus(signalState6, isIncomplete3) -- inferred equivalent call
	local catalogSources = React.useMemo(
		function()
			if props.products ~= nil then
				return {}
			end
			return {
				{
					kind = "GamePass",
					label = data.gamePassSection,
					status = sourceStatus2,
					hasCachedProducts = gamePassCatalog ~= nil and #gamePassCatalog.gamePasses > 0,
					isIncomplete = isIncomplete2,
				},
				{
					kind = "DeveloperProduct",
					label = data.productSection,
					status = sourceStatus,
					hasCachedProducts = developerProducts ~= nil and #developerProducts.developerProducts > 0,
					isIncomplete = isIncomplete,
				},
				{
					kind = "Subscription",
					label = data.subscriptionSection,
					status = sourceStatus3,
					hasCachedProducts = subscriptionCatalog ~= nil and #subscriptionCatalog.developerSubscriptions > 0,
					isIncomplete = isIncomplete3,
				},
			}
		end,
		{
			sourceStatus,
			sourceStatus2,
			if developerProducts ~= nil then #developerProducts.developerProducts else 0,
			if gamePassCatalog ~= nil then #gamePassCatalog.gamePasses else 0,
			if subscriptionCatalog ~= nil then #subscriptionCatalog.developerSubscriptions else 0,
			isIncomplete,
			isIncomplete2,
			isIncomplete3,
			data.gamePassSection,
			data.productSection,
			data.subscriptionSection,
			props.products ~= nil,
			sourceStatus3,
		}
	)
	local ref = React.useRef({})
	local ref2 = React.useRef(nil)
	React.useEffect(function()
		if ref2.current ~= props.universeId then
			ref2.current = props.universeId
			table.clear(ref.current)
		end
		for _, catalogSource in catalogSources do
			if catalogSource.status == "NotReady" then
				ref.current[catalogSource.kind] = nil
			elseif ref.current[catalogSource.kind] ~= catalogSource.status then
				ref.current[catalogSource.kind] = catalogSource.status
				sendBuildExperienceEvent(
					catalogSource.status == "Ready" and "MONETIZATION_CATALOG_LOAD_SUCCESS"
						or "MONETIZATION_CATALOG_LOAD_FAILURE",
					{
						universeId = props.universeId,
						placeId = props.placeId,
						conversationId = props.sessionId,
					},
					{
						catalogKind = tostring(catalogSource.kind),
						hasCachedProducts = tostring(catalogSource.hasCachedProducts),
						isIncomplete = tostring(catalogSource.isIncomplete),
					}
				)
			end
		end
	end, { catalogSources, props.placeId, props.sessionId, props.universeId })
	local onRetryAll = React.useCallback(
		function()
			if props.products == nil and props.universeId ~= nil then
				p.fetchProducts(props.universeId)
				signalState.fetchGamePasses(props.universeId)
				signalState2.fetchSubscriptions(props.universeId)
			end
		end,
		{
			p,
			signalState,
			props.products,
			props.universeId,
			signalState2,
		}
	)
	local onRetrySource = React.useCallback(
		function(kind)
			if props.products ~= nil or props.universeId == nil then
				return
			end
			if kind == "DeveloperProduct" then
				p.fetchProducts(props.universeId)
			elseif kind == "GamePass" then
				signalState.fetchGamePasses(props.universeId)
			elseif kind == "Subscription" then
				signalState2.fetchSubscriptions(props.universeId)
			end
		end,
		{
			p,
			signalState,
			props.products,
			props.universeId,
			signalState2,
		}
	)
	local callback = React.useCallback(
		function(kind, p: string, p3)
			local universeId = props.universeId
			local productKindCapabilities = getProductKindCapabilities(kind)
			if universeId == nil or productKindCapabilities == nil then
				return Promise.reject("This product cannot be changed from here")
			end
			if kind == "GamePass" then
				local number = tonumber(p)
				if number == nil then
					return Promise.reject("This product cannot be changed from here")
				end
				if p3.isForSale ~= nil then
					if p3.isForSale then
						return (signalState.activate(universeId, number))
					end
					return (signalState.deactivate(universeId, number))
				end
				local function write() -- 1 equivalent call inferred from this helper
					return signalState.update(universeId, number, {
						isManagedPricingEnabled = p3.isManagedPricingEnabled,
					})
				end
				if p3.isManagedPricingEnabled == true then
					return (p2.ensureManagedPricingAccepted(universeId)
						:andThen(write))
				end
				return (write()) -- inferred equivalent call
			elseif p3.isForSale == nil then
				return Promise.reject("This product cannot be changed from here")
			end
			if p3.isForSale then
				return (signalState2.activate(universeId, p))
			end
			return (signalState2.deactivate(universeId, p, false))
		end,
		{
			signalState,
			p2,
			props.universeId or 0,
			signalState2,
		}
	)

	local onUpdateProductDetails
	if FFlagBuildExperienceMonetizationManageKinds then
		onUpdateProductDetails = React.useCallback(
			function(kind, p: string, data)
				local universeId = props.universeId
				if universeId == nil then
					return Promise.reject("This product cannot be changed from here")
				end
				if kind == "GamePass" then
					local number = tonumber(p)
					if number == nil then
						return Promise.reject("This product cannot be changed from here")
					end
					return signalState.update(universeId, number, {
						name = data.name,
						description = data.description,
						priceInRobux = data.priceInRobux,
					}, { acceptModeratedText = true })
				elseif kind == "Subscription" then
					return signalState2.update(universeId, p, { description = data.description }, {
						acceptModeratedText = true,
					}):andThen(function(data)
						return {
							name = data.name,
							description = data.description,
							priceInformation = if data.currencyType == DeveloperSubscription.CurrencyType.Robux
								then { defaultPriceInRobux = data.priceInRobux }
								else nil,
						}
					end)
				end

				return Promise.reject("This product cannot be changed from here")
			end,
			{ signalState, props.universeId or 0, signalState2 }
		)
	end

	local onUpdateSaleStatus

	local onUpdateManagedPricing
	if FFlagBuildExperienceMonetizationManageKinds then
		onUpdateSaleStatus = React.useCallback(
			function(p, p3: string, isForSale: boolean)
				return callback(p, p3, { isForSale = isForSale })
			end,
			{ callback }
		)
	end
	if FFlagBuildExperienceMonetizationKindRegionalPricing then
		onUpdateManagedPricing = React.useCallback(
			function(p, p3: string, isManagedPricingEnabled: boolean)
				return callback(p, p3, { isManagedPricingEnabled = isManagedPricingEnabled })
			end,
			{ callback }
		)
	end
	return {
		gamePassCatalog = gamePassCatalog,
		subscriptionCatalog = subscriptionCatalog,
		catalogSources = catalogSources,
		status = combineCatalogStatus(catalogSources), -- inferred equivalent call
		onRetryAll = onRetryAll,
		onRetrySource = onRetrySource,
		onUpdateSaleStatus = onUpdateSaleStatus,
		onUpdateManagedPricing = onUpdateManagedPricing,
		onUpdateProductDetails = onUpdateProductDetails,
	}
end

local function getProductLocalizationKeys()
	return {
		priceUnavailable = LocalizationStrings.MONETIZATION_PRICE_UNAVAILABLE,
		productType = LocalizationStrings.AGENT_DEV_PRODUCT_TITLE,
		productSection = if FFlagBuildExperienceMonetizationMultiKind
			then LocalizationStrings.MONETIZATION_DEVELOPER_PRODUCTS
			else nil,

		gamePassType =
			if FFlagBuildExperienceMonetizationMultiKind then LocalizationStrings.MONETIZATION_GAME_PASS else nil,

		gamePassSection =
			if FFlagBuildExperienceMonetizationMultiKind then LocalizationStrings.MONETIZATION_PASSES else nil,

		subscriptionType =
			if FFlagBuildExperienceMonetizationMultiKind then LocalizationStrings.AGENT_SUBSCRIPTION_TITLE else nil,

		subscriptionSection =
			if FFlagBuildExperienceMonetizationMultiKind then LocalizationStrings.MONETIZATION_SUBSCRIPTIONS else nil,

		onSale = LocalizationStrings.MONETIZATION_ON_SALE,
		offSale = LocalizationStrings.MONETIZATION_OFF_SALE,
	}
end

local function useResultState(p, signal) -- 4 equivalent calls inferred from this helper
	local signalState = SignalsReact.useSignalState(if p ~= nil then p.data else signal)
	local signalState2 = SignalsReact.useSignalState(if p ~= nil then p.status else signal9)
	return signalState, signalState2
end

local function MonetizationPageContainer(props)
	local localizationRoact = React.useContext(Localization.LocalizationRoactContext)
	local localization = Localization.Hooks.useLocalization(getProductLocalizationKeys())

	local result = computed()
	local result2
	local signalState
	if FFlagBuildExperienceMonetizationNativeUI then
		result2 = computed2()

		signalState = SignalsReact.useSignalState(UniverseConfiguration.getUniverseConfigurationStore)
	end

	local v2 = if FFlagBuildExperienceMonetizationNativeUI
		then React.useMemo(function()
			if signalState == nil or props.universeId == nil then
				return nil
			end
			return signalState.getAndFetchSummary(props.universeId)
		end, { props.universeId, signalState })
		else nil

	local resultState
	local kind = "NotReady"
	if FFlagBuildExperienceMonetizationNativeUI then
		resultState, kind = useResultState(v2, signal4) -- inferred equivalent call
	end

	local v3 = if FFlagBuildExperienceMonetizationNativeUI
		then React.useMemo(function()
			if props.universeId == nil then
				return nil
			end
			if FFlagBuildCheckGamePermissions then
				local fetchUniversePermissions = GamePermissions.getGamePermissionsStore().getAndFetchUniversePermissions(props.universeId)
				return {
					data = Signals.createComputed(function(p)
						local data = fetchUniversePermissions.data(p)
						return if data ~= nil then { canMonetize = data.canMonetize } else nil
					end),
					status = fetchUniversePermissions.status,
				}
			end
			if result2 == nil or resultState == nil then
				return nil
			end
			return result2.getAndFetchPermission(
				props.universeId,
				resultState.creatorType,
				resultState.creatorTargetId
			)
		end, { result2, props.universeId, resultState })
		else nil

	local resultState2
	local permissionLoadStatus = "NotReady"
	if FFlagBuildExperienceMonetizationNativeUI then
		resultState2, permissionLoadStatus = useResultState(v3, signal5) -- inferred equivalent call
		if not FFlagBuildCheckGamePermissions and kind == "Failed" then
			permissionLoadStatus = "Failed"
		end
	end

	local v4 = if FFlagBuildExperienceMonetizationNativeUI
		then React.useMemo(function()
			if result2 == nil or props.universeId == nil then
				return nil
			end
			return result2.getAndFetchManagedPricing(props.universeId)
		end, { result2, props.universeId })
		else nil

	local v5 = if FFlagBuildExperienceMonetizationNativeUI
		then React.useMemo(function()
			if result2 == nil or props.universeId == nil then
				return nil
			end
			return result2.getAndFetchShops(props.universeId)
		end, { result2, props.universeId })
		else nil

	local resultState3
	local resultState4
	local managedPricingLoadStatus = "NotReady"
	local shopsLoadStatus = "NotReady"
	if FFlagBuildExperienceMonetizationNativeUI then
		resultState3, managedPricingLoadStatus = useResultState(v4, signal6) -- inferred equivalent call

		resultState4, shopsLoadStatus = useResultState(v5, signal7) -- inferred equivalent call
	end
	if FFlagBuildExperienceMonetizationNativeUI then
		local ref = React.useRef({})

		local ref2 = React.useRef(nil)

		React.useEffect(
			function()
				if props.universeId == nil then
					return
				end
				if ref2.current ~= props.universeId then
					ref2.current = props.universeId
					table.clear(ref.current)
				end
				local function reportStatus(resource: string, loadStatus)
					if loadStatus ~= "NotReady" and ref.current[resource] ~= loadStatus then
						ref.current[resource] = loadStatus
						sendBuildExperienceEvent(
							loadStatus == "Ready" and "MONETIZATION_OPTIONS_LOAD_SUCCESS"
								or "MONETIZATION_OPTIONS_LOAD_FAILURE",
							{
								universeId = props.universeId,
								placeId = props.placeId,
								conversationId = props.sessionId,
							},
							{ resource = resource }
						)
					end
				end
				reportStatus("permission", permissionLoadStatus)
				reportStatus("managed_pricing", managedPricingLoadStatus)
				reportStatus("shops", shopsLoadStatus)
			end,
			{
				managedPricingLoadStatus,
				permissionLoadStatus,
				props.placeId,
				props.sessionId,
				props.universeId,
				shopsLoadStatus,
			}
		)
	end

	local v6
	if FFlagBuildExperienceMonetizationMultiKind then
		v6 = permissionLoadStatus == "Ready" and resultState2 ~= nil and resultState2.canMonetize == true
	else
		v6 = not FFlagBuildExperienceMonetizationNativeUI
			or permissionLoadStatus ~= "Ready"
			or resultState2 == nil
			or resultState2.canMonetize == true
	end
	local signalState2 = 0
	if FFlagBuildExperienceMonetizationMultiKind then
		signalState2 = SignalsReact.useSignalState(result.getAccountResetGeneration)
	end

	local v7
	if FFlagBuildExperienceMonetizationMultiKind then
		v7 = {
			signalState2,
			result,
			props.products ~= nil,
			props.universeId or 0,
		}
	else
		v7 = { result, props.products ~= nil, props.universeId or 0 }
	end

	local result3 = React.useMemo(function()
		if props.products ~= nil or props.universeId == nil then
			return nil
		end

		if v then
			return (result.fetchProducts(props.universeId))
		end
		return (result.getAndFetchProducts(props.universeId))
	end, v7)
	local developerProducts = SignalsReact.useSignalState(if result3 ~= nil then result3.data else signal)

	local current = SignalsReact.useSignalState(if result3 ~= nil then result3.status else signal8)
	local mixedCatalog
	if FFlagBuildExperienceMonetizationMultiKind then
		mixedCatalog = useMixedCatalog(props, result, developerProducts, current, {
			productSection = localization.productSection,
			gamePassSection = localization.gamePassSection,
			subscriptionSection = localization.subscriptionSection,
		}, result2)
	end
	local gamePassCatalog = if mixedCatalog ~= nil then mixedCatalog.gamePassCatalog else nil
	local subscriptionCatalog = if mixedCatalog ~= nil then mixedCatalog.subscriptionCatalog else nil
	local products = React.useMemo(
		function()
			if props.products ~= nil then
				return props.products
			end
			local function formatDefaultProductName(p: number)
				return localizationRoact:Format(LocalizationStrings.MONETIZATION_DEFAULT_PRODUCT_NAME, {
					PRODUCT_ID = p,
				})
			end
			if FFlagBuildExperienceMonetizationMultiKind then
				return mapMonetizationCatalog({
					developerProducts = developerProducts,
					gamePasses = gamePassCatalog,
					subscriptions = subscriptionCatalog,
				}, {
					formatDefaultProductName = formatDefaultProductName,
					priceUnavailable = localization.priceUnavailable,
					developerProductType = localization.productType,
					gamePassType = localization.gamePassType,
					subscriptionType = localization.subscriptionType,
					onSale = localization.onSale,
					offSale = localization.offSale,
				})
			end
			return mapDeveloperProductsToMonetizationProducts(developerProducts, {
				formatDefaultProductName = formatDefaultProductName,
				priceUnavailable = localization.priceUnavailable,
				productType = localization.productType,
				onSale = localization.onSale,
				offSale = localization.offSale,
			})
		end,
		{
			developerProducts,
			localization,
			localizationRoact,
			props.products,
			gamePassCatalog,
			subscriptionCatalog,
		}
	)
	local ref = React.useRef(nil)
	React.useEffect(
		function()
			if FFlagBuildExperienceMonetizationMultiKind or result3 == nil then
				return
			end
			if current == "NotReady" then
				ref.current = nil
				return
			end
			if ref.current == current then
				return
			end
			ref.current = current
			sendBuildExperienceEvent(
				current == "Ready" and "MONETIZATION_CATALOG_LOAD_SUCCESS" or "MONETIZATION_CATALOG_LOAD_FAILURE",
				{
					universeId = props.universeId,
					placeId = props.placeId,
					conversationId = props.sessionId,
				}
			)
		end,
		{
			result3,
			current,
			props.placeId,
			props.sessionId,
			props.universeId,
		}
	)
	local callback = React.useCallback(function()
		if props.products == nil and props.universeId ~= nil then
			result.fetchProducts(props.universeId)
		end
	end, { result, props.products, props.universeId })
	local onRetryCatalog = if mixedCatalog ~= nil then mixedCatalog.onRetryAll else callback
	local onRetrySource = if mixedCatalog ~= nil then mixedCatalog.onRetrySource else nil
	local callback2 = React.useCallback(function(p: number, isManagedPricingEnabled: boolean)
		local function fn()
			return result.update(props.universeId, p, {
				isManagedPricingEnabled = isManagedPricingEnabled,
			})
		end
		if FFlagBuildExperienceMonetizationNativeUI and isManagedPricingEnabled then
			return result2.ensureManagedPricingAccepted(props.universeId)
				:andThen(fn)
		end
		return fn()
	end, { result, result2, props.universeId })
	local onUpdateProductSaleStatus = React.useCallback(function(p: number, isForSale: boolean)
		return result.update(props.universeId, p, { isForSale = isForSale })
	end, { result, props.universeId })
	local onUpdateProduct = React.useCallback(
		function(p: number, p2)
			return result.update(
				props.universeId,
				p,
				p2,
				FFlagBuildExperienceDevProductModerationReadback
			)
		end,
		{ result, props.universeId }
	)
	local onAcceptManagedPricing
	local onUpdateManagedPricing
	local onSetShopButton
	local onRetryOptions
	if FFlagBuildExperienceMonetizationNativeUI then
		onAcceptManagedPricing = React.useCallback(function()
			return result2.acceptManagedPricing(props.universeId)
		end, { result2, props.universeId })

		onUpdateManagedPricing = React.useCallback(function(p, flag: boolean)
			local function refreshProducts() -- 2 equivalent calls inferred from this helper
				return result.list(props.universeId):catch(function()
					return nil
				end)
			end

			return result2.updateDeveloperProductsManagedPricing(props.universeId, p, flag)
				:andThen(function(p)
					return refreshProducts():andThen(function() -- inferred equivalent call
						return p
					end)
				end, function(err)
					return refreshProducts():andThen(function() -- inferred equivalent call
						return Promise.reject(err)
					end)
				end)
		end, { result, result2, props.universeId })

		onSetShopButton = React.useCallback(function(flag: boolean)
			return result2.setShopGlobalIcon(props.universeId, flag)
		end, { result2, props.universeId })

		onRetryOptions = React.useCallback(
			function()
				local v = result2
				v.fetchManagedPricing(props.universeId)
				v.fetchShops(props.universeId)
				if FFlagBuildCheckGamePermissions then
					GamePermissions.getGamePermissionsStore().fetchUniversePermissions(props.universeId)
				elseif resultState ~= nil and kind ~= "Failed" then
					v.fetchPermission(props.universeId, resultState.creatorType, resultState.creatorTargetId)
				else
					signalState.fetchSummary(props.universeId)
				end
			end,
			{
				result2,
				props.universeId,
				resultState,
				kind,
				signalState,
			}
		)
	end
	local clone = table.clone(props)
	clone.products = products
	if FFlagBuildCheckGamePermissions then
		clone.canEditOnBuild = useGamePermissions({ universeId = props.universeId }).canEditOnBuild
	end
	clone.showOptions = FFlagBuildExperienceMonetizationNativeUI
		and (props.showOptions == true or props.universeId ~= nil)
	if FFlagBuildExperienceMonetizationNativeUI and props.universeId ~= nil then
		clone.managedPricingStatus = if resultState3 ~= nil then resultState3.status else nil
		clone.shops = if resultState4 ~= nil then resultState4.shops else nil
		clone.permissionCanMonetize = if resultState2 ~= nil then resultState2.canMonetize else nil
		clone.managedPricingLoadStatus = managedPricingLoadStatus
		clone.shopsLoadStatus = shopsLoadStatus
		clone.permissionLoadStatus = permissionLoadStatus
		clone.onAcceptManagedPricing = onAcceptManagedPricing
		clone.onUpdateManagedPricing = onUpdateManagedPricing
		clone.onSetShopButton = onSetShopButton
		clone.onRetryOptions = onRetryOptions
	end
	if FFlagBuildExperienceMonetizationMultiKind then
		clone.catalogSources = if props.products == nil then mixedCatalog.catalogSources else nil
		clone.onRetryCatalogSource = onRetrySource
		clone.catalogStatus = mixedCatalog.status
	elseif current == "Ready" then
		clone.catalogStatus = "Ready"
	elseif current == "Failed" then
		clone.catalogStatus = "Failed"
	else
		clone.catalogStatus = "NotReady"
	end
	clone.onRetryCatalog = onRetryCatalog
	clone.onUpdateProductManagedPricing = if props.universeId ~= nil and v6 then callback2 else nil

	if FFlagBuildExperienceMonetizationProductEditing and props.universeId ~= nil and v6 then
		clone.onUpdateProductSaleStatus = onUpdateProductSaleStatus
		clone.onUpdateProduct = onUpdateProduct
		if FFlagBuildExperienceMonetizationManageKinds then
			clone.onUpdateProductKindSaleStatus = mixedCatalog.onUpdateSaleStatus
			clone.onUpdateProductKind = mixedCatalog.onUpdateProductDetails
		end
		if FFlagBuildExperienceMonetizationKindRegionalPricing then
			clone.onUpdateProductKindManagedPricing = mixedCatalog.onUpdateManagedPricing
		end
	end
	local monetizationPageViewModel = useMonetizationPageViewModel(clone)
	return React.createElement(MonetizationPageView, monetizationPageViewModel)
end

return MonetizationPageContainer