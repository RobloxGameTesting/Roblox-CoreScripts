local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local tutils = require(parent.tutils)
local RoactUtils = require(parent.RoactUtils)
local CollectionViews = require(parent.CollectionViews)
local GameTile = require(parent.GameTile)
local GameTileLayoutType = GameTile.GameTileTypes.GameTileLayoutType
local TopicContentsReducer = require(parent.TopicContentsRodux).TopicContentsReducer
local DiscoveryTypes = require(parent.DiscoveryTypes)

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local getGameTileCollectionItemSize = GameTile.getGameTileCollectionItemSize
local OmniFeedTypes = DiscoveryTypes.OmniFeedTypes
local OmniFeedConstants = DiscoveryTypes.OmniFeedConstants

local getSduiFeedStore = require(ServerDrivenUi.DataStore.getSduiFeedStore)
local ApportioningPreprocessingHelpers = require(ServerDrivenUi.DataStore.ApportioningPreprocessingHelpers)

local FFlagLuaAppUseEffectInSignalPreprocessing = require(parent.SharedFlags).FFlagLuaAppUseEffectInSignalPreprocessing

local FFlagLuaAppAddRequestIdToRfySignalApportioning = require(parent.SharedFlags).FFlagLuaAppAddRequestIdToRfySignalApportioning
local FFlagLuaAppCompositionAlways = require(parent.SharedFlags).FFlagLuaAppCompositionAlways

local getMainCollectionLayoutStore = CollectionViews.getMainCollectionLayoutStore

local function useApportioningPreprocessingFromOmniRecommendations(key: string, dict, flag: boolean?)
	local v = FFlagLuaAppCompositionAlways or flag

	local result = useSelector(function(p)
		local omniRecommendation = p.OmniRecommendations[key]
		if omniRecommendation then
			return omniRecommendation.sorts
		end
		return {}
	end, tutils.shallowEqual)

	local result2
	if FFlagLuaAppAddRequestIdToRfySignalApportioning then
		result2 = useSelector(function(p)
			local omniRecommendation = p.OmniRecommendations[key]
			if omniRecommendation then
				return omniRecommendation.recommendationsId
			end
			return nil
		end)
	end

	local result3 = useSelector(function(p)
		return p.Personalization[TopicContentsReducer.key]
	end)

	local effect
	if FFlagLuaAppUseEffectInSignalPreprocessing then
		effect = React.useEffect
	else
		effect = React.useLayoutEffect
	end
	effect(
		function()
			local sduiFeedStore = getSduiFeedStore(key)
			local apportioningData = {}

			local numItems
			if v then
				local mainCollectionLayoutStore = getMainCollectionLayoutStore(false)
				numItems = mainCollectionLayoutStore.getNumItemsForAllCategories(false)
			end

			for k, v2 in result do
				local topicId = v2.topicId
				if topicId and v2.treatmentType == OmniFeedTypes.HomeGameGrid then
					local v3 = GameTileLayoutType.Narrow
					if v2.topicLayoutData then
						local entry = v2.topicLayoutData[OmniFeedConstants.TopicLayoutDataKeys.ComponentType]
						if entry then
							if entry == OmniFeedConstants.ComponentTypeDataKeys.EventTile then
								v3 = GameTileLayoutType.Event
							elseif entry == OmniFeedConstants.ComponentTypeDataKeys.GridTile then
								v3 = GameTileLayoutType.Wide
							end
						end
					end

					local gameTileCollectionItemSize = getGameTileCollectionItemSize(v3)

					local v4
					if v then
						v4 = numItems[gameTileCollectionItemSize]
					else
						v4 = dict[gameTileCollectionItemSize](false).numColumns
					end

					local numberOfRows = v2.numberOfRows or 99999
					if numberOfRows == -1 then
						numberOfRows = 99999
					end

					local product = v4 * numberOfRows

					ApportioningPreprocessingHelpers.addToApportioningData(
						apportioningData,
						topicId,
						product,
						k
					)
				end
			end

			ApportioningPreprocessingHelpers.populateStartingItemIndices(apportioningData)

			for k, v2 in apportioningData do
				local v3
				if k then
					v3 = result3 and result3[k] or nil
				end

				local entries = v3 and v3.entries or {}
				v2.items = entries
			end

			sduiFeedStore.updateData(
				{ apportioningData = apportioningData },
				if FFlagLuaAppAddRequestIdToRfySignalApportioning then result2 else nil
			)

			return function() end
		end,
		{
			result,
			result3,
			if not FFlagLuaAppCompositionAlways then dict else nil,
			key,
			if FFlagLuaAppAddRequestIdToRfySignalApportioning then result2 else nil,
			v,
		}
	)
end

return useApportioningPreprocessingFromOmniRecommendations