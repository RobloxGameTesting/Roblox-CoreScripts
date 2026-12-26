local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local tutils = require(parent.tutils)
local RoactUtils = require(parent.RoactUtils)
local CollectionViews = require(parent.CollectionViews)

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local SduiConfigReducer = require(ServerDrivenUi.Rodux.SduiConfigReducer)
local useSduiContext = require(ServerDrivenUi.System.useSduiContext)
local getSduiFeedStore = require(ServerDrivenUi.DataStore.getSduiFeedStore)
local processCollectionConfig = require(ServerDrivenUi.System.processCollectionConfig)
local getItemCollectionKey = require(ServerDrivenUi.DataStore.getItemCollectionKey)

local SduiCoreSystem = require(parent.SduiCoreSystem)

local FFlagLuaAppLayoutParamsInContext = require(parent.SharedFlags).FFlagLuaAppLayoutParamsInContext

local FFlagLuaAppUseEffectInSignalPreprocessing = require(parent.SharedFlags).FFlagLuaAppUseEffectInSignalPreprocessing

local function useSduiContextFromRoduxAndProcessConfigs(appPage: string, p, p2: string?)
	local v = p2 or appPage

	local result = useSelector(function(p)
		local v2 = {}
		local entry = p.Personalization[SduiConfigReducer.key][v]
		if entry then
			v2.templates = entry.rootConfig and entry.rootConfig.templates or nil
			v2.dataUpdatedTimestamp = entry.dataUpdatedTimestamp
			v2.itemCollections = entry.itemCollections
		end
		return v2
	end, tutils.shallowEqual)

	local sduiContext = useSduiContext({
		appPage = appPage,
		templates = result.templates,
		dataUpdatedTimestamp = result.dataUpdatedTimestamp,
		pageLayoutConfig = if FFlagLuaAppLayoutParamsInContext then p else nil,
	})

	local effect
	if FFlagLuaAppUseEffectInSignalPreprocessing then
		effect = React.useEffect
	else
		effect = React.useLayoutEffect
	end
	effect(
		function()
			local sduiFeedStore = getSduiFeedStore(v)
			local itemCollections = {}
			if result.itemCollections then
				for _, itemCollection in result.itemCollections do
					local itemCollectionKey = getItemCollectionKey(itemCollection.topicId, itemCollection.sortIndex)
					itemCollections[itemCollectionKey] = {
						sduiConfig = processCollectionConfig(
							itemCollection.sduiConfig,
							itemCollection.topicId,
							sduiContext
						),

						dataUpdatedTimestamp = itemCollection.dataUpdatedTimestamp,
					}
				end
				sduiFeedStore.updateData({
					templates = result.templates,
					itemCollections = itemCollections,
					dataUpdatedTimestamp = result.dataUpdatedTimestamp,
				})
			end
			return function() end
		end,
		{
			sduiContext,
			result.itemCollections,
			result.templates,
			result.dataUpdatedTimestamp,
			v,
		}
	)
	return sduiContext
end
return useSduiContextFromRoduxAndProcessConfigs