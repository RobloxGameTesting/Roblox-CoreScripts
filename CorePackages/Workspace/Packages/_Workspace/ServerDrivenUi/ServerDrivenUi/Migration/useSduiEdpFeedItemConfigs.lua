local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiComponent = SduiCoreSystem.SduiComponent
local SduiErrors = SduiCoreSystem.SduiErrors
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local getSduiFeedStore = require(ServerDrivenUi.DataStore.getSduiFeedStore)

local SduiFeedStoreTypes = require(ServerDrivenUi.DataStore.SduiFeedStoreTypes)

local function getLayoutOrder(
	layoutOrder: number?,
	p: number,
	existingComponents,
	itemKey: string,
	logLayoutConflictFn
): number? -- 2 equivalent calls inferred from this helper
	if layoutOrder and existingComponents[layoutOrder] then
		logLayoutConflictFn({
			layoutOrder = layoutOrder,
			itemKey = itemKey,
			existingComponent = existingComponents[layoutOrder],
		})
		return p
	end
	if layoutOrder then
		return layoutOrder
	end
	return p
end

local function useSduiEdpFeedItemConfigs(data)
	local result = React.useMemo(function()
		return function(p)
			if not data.shouldInterleaveSdui then
				return {}
			end

			local sduiFeedStore = getSduiFeedStore(data.storeKey)
			local itemCollectionKeys
			if sduiFeedStore.getItemCollectionKeys then
				itemCollectionKeys = sduiFeedStore.getItemCollectionKeys(p)
			else
				itemCollectionKeys = {}
			end
			local result = {}

			for _, itemCollectionKey in itemCollectionKeys do
				local itemCollection = sduiFeedStore.getItemCollection(itemCollectionKey)
				if itemCollection then
					result[itemCollectionKey] = itemCollection(p)
				end
			end
			return result
		end
	end, { data.storeKey, data.shouldInterleaveSdui })
	local signalState = SignalsReact.useSignalState(result)

	local existingComponents = React.useMemo(function()
		local result = {}
		if not data.shouldInterleaveSdui then
			return result
		end
		for k, key in data.portraitLayoutConfig do
			result[key] = k
		end
		return result
	end, { data.portraitLayoutConfig, data.shouldInterleaveSdui })

	local existingComponents2 = React.useMemo(function()
		local result = {}
		if not data.shouldInterleaveSdui then
			return result
		end
		for k, key in data.landscapeLayoutConfig do
			result[key] = k
		end
		return result
	end, { data.landscapeLayoutConfig, data.shouldInterleaveSdui })

	local callback = React.useCallback(
		function(p, itemKey: string, p2: number)
			if not data.shouldInterleaveSdui then
				return {}
			end
			local layoutOrder = p.sduiConfig and p.sduiConfig.props and p.sduiConfig.props.LayoutOrder

			local sum = data.defaultLayoutOrder + p2

			local layoutOrder2 = getLayoutOrder(layoutOrder, sum, existingComponents, itemKey, data.logLayoutConflictFn) -- inferred equivalent call

			local layoutOrder3 = getLayoutOrder( -- inferred equivalent call
				layoutOrder,
				sum,
				existingComponents2,
				itemKey,
				data.logLayoutConflictFn
			)

			return {
				portrait = layoutOrder2,
				landscape = layoutOrder3,
			}
		end,
		{
			existingComponents2,
			existingComponents,
			data.defaultLayoutOrder,
			data.logLayoutConflictFn,
			data.shouldInterleaveSdui,
		}
	)

	return React.useMemo(
		function()
			if not data.shouldInterleaveSdui then
				return {}
			end

			local result = {}
			local count = 0
			for k, state in signalState do
				local result2 = callback(state, k, count)
				count += 1

				local sduiConfig = state and state.sduiConfig or nil
				local text = `SduiEdpFeedItem-{data.storeKey}-{k}`

				if sduiConfig == nil then
					data.sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.NilComponentConfig, {
						name = text,
						message = `Unable to render edp feed item for sdui. Feed store key: {data.storeKey}, Collection key: {k}`,
					}, data.sduiContext.appPage)
				else
					result[k] = {
						portraitLayoutOrder = result2.portrait,
						landscapeLayoutOrder = result2.landscape,
						renderComponent = function()
							return React.createElement(SduiComponent, {
								debugName = text,
								componentConfig = sduiConfig,
								sduiContext = data.sduiContext,
							})
						end,
					}
				end
			end
			return result
		end,
		{
			signalState,
			data.storeKey,
			data.sduiContext,
			callback,
			data.shouldInterleaveSdui,
		}
	)
end

return useSduiEdpFeedItemConfigs