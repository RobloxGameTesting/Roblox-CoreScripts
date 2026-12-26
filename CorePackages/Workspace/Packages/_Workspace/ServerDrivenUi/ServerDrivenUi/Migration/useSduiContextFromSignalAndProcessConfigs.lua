local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local useSduiContext = require(ServerDrivenUi.System.useSduiContext)
local getSduiFeedStore = require(ServerDrivenUi.DataStore.getSduiFeedStore)
local processCollectionConfig = require(ServerDrivenUi.System.processCollectionConfig)
local getItemCollectionKey = require(ServerDrivenUi.DataStore.getItemCollectionKey)

local SduiCoreSystem = require(parent.SduiCoreSystem)

local function useSduiContextFromSignalAndProcessConfigs(p: string, appPage: string, flag: boolean?)
	local result = React.useMemo(function()
		return function(p2)
			if not flag then
				return {}
			end

			local sduiFeedStore = getSduiFeedStore(p)
			local templates = sduiFeedStore.getTemplates(p2)
			local dataUpdatedTimestamp = sduiFeedStore.getDataUpdatedTimestamp(p2)
			local itemCollectionKeys
			if sduiFeedStore.getItemCollectionKeys then
				itemCollectionKeys = sduiFeedStore.getItemCollectionKeys(p2)
			else
				itemCollectionKeys = {}
			end
			local unprocessedItemCollections = {}
			for _, itemCollectionKey in itemCollectionKeys do
				local itemCollection = sduiFeedStore.getItemCollection(itemCollectionKey)
				if itemCollection then
					unprocessedItemCollections[itemCollectionKey] = itemCollection(p2)
				end
			end

			return {
				templates = templates,
				dataUpdatedTimestamp = dataUpdatedTimestamp,
				unprocessedItemCollections = unprocessedItemCollections,
			}
		end
	end, { p, flag })

	local signalState = SignalsReact.useSignalState(result)

	local sduiContext = useSduiContext({
		appPage = appPage,
		templates = signalState.templates,
		dataUpdatedTimestamp = signalState.dataUpdatedTimestamp,
	})

	React.useEffect(
		function()
			if not flag then
				return
			end

			local sduiFeedStore = getSduiFeedStore(appPage)
			local itemCollections = {}
			if signalState.unprocessedItemCollections then
				for _, unprocessedItemCollection in signalState.unprocessedItemCollections do
					local itemCollectionKey = getItemCollectionKey(
						unprocessedItemCollection.topicId,
						unprocessedItemCollection.sortIndex
					)

					itemCollections[itemCollectionKey] = {
						sduiConfig = processCollectionConfig(
							unprocessedItemCollection.componentConfig,
							unprocessedItemCollection.topicId,
							sduiContext
						),

						dataUpdatedTimestamp = signalState.dataUpdatedTimestamp,
					}
				end
				sduiFeedStore.updateData({
					templates = signalState.templates,
					itemCollections = itemCollections,
					dataUpdatedTimestamp = signalState.dataUpdatedTimestamp,
				})
			end
		end,
		{
			sduiContext,
			signalState.unprocessedItemCollections,
			signalState.templates,
			signalState.dataUpdatedTimestamp,
			appPage,
			flag,
		}
	)
	return sduiContext
end
return useSduiContextFromSignalAndProcessConfigs