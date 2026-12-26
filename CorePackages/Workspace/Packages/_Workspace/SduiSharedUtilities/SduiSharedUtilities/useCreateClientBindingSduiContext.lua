local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiLogger = SduiCoreSystem.SduiLogger
local SduiErrors = SduiCoreSystem.SduiErrors
local useCollectionLayoutConfig = require(parent.CollectionViews).useCollectionLayoutConfig
local getSduiServiceDependenciesStore = SduiCoreSystem.getSduiServiceDependenciesStore

local CollectionViews = require(parent.CollectionViews)
local CollectionViewTypes = CollectionViews.CollectionViewTypes
local CollectionItemSize = CollectionViewTypes.CollectionItemSize

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppCompositionAlways = SharedFlags.FFlagLuaAppCompositionAlways

local v = {
	numColumns = 3,
	fractionalItemAmount = 0,
	columnGap = 24,
	sideMargin = 24,
	verticalPadding = 16,
}

local function useCreateClientBindingSduiContext(
	appPage: string,
	p,
	p2: number?,
	dataUpdatedTimestamp: number?,
	configKey: string?,
	flag: boolean?,
	p3: string?,
	scrollAway,
	videoPlaybackContext
)
	local routeName = p3 or appPage

	local getPageLayoutConfig
	if not FFlagLuaAppCompositionAlways then
		local collectionLayoutConfig = useCollectionLayoutConfig(p, p2)
		getPageLayoutConfig = React.useCallback(
			function(key)
				return Signals.createComputed(function(p)
					if flag ~= false then
						return v
					end
					if collectionLayoutConfig then
						local fn = collectionLayoutConfig[key] or collectionLayoutConfig[CollectionItemSize.Small]
						return fn(p)
					end
					SduiLogger.reportError(
						SduiErrors.SduiErrorType.NoPageLayoutConfig,
						{
							message = `No page layout config available for {appPage}, returning default config`,
						},
						appPage
					)

					return v
				end)
			end,
			{
				collectionLayoutConfig,
				appPage,
				flag,
			}
		)
	end

	local result = React.useMemo(
		function()
			return {
				dependencies = getSduiServiceDependenciesStore().getDependencies(appPage),
				appPage = appPage,
				routeName = routeName,
				getPageLayoutConfig = getPageLayoutConfig,
				appCompositionEnabled = flag == nil or flag,

				dataUpdatedTimestamp = dataUpdatedTimestamp,
				configKey = configKey,
				scrollAway = scrollAway,
				videoPlaybackContext = videoPlaybackContext,
			}
		end,
		{
			appPage,
			routeName,
			getPageLayoutConfig,
			dataUpdatedTimestamp,
			configKey,
			flag,
			scrollAway,
			videoPlaybackContext,
		}
	)

	return result
end

return useCreateClientBindingSduiContext