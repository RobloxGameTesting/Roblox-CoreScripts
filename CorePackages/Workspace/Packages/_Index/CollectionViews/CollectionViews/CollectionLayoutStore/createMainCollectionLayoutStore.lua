local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local Display = require(parent.Display)
local Signals = require(parent.Signals)

local CollectionViewTypes = require(CollectionViews.CollectionViewTypes)
local createCollectionLayoutStore = require(script.Parent.createCollectionLayoutStore)

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableHomePageSduiPrefetch = SharedFlags.FFlagEnableHomePageSduiPrefetch

local function createMainCollectionLayoutStore()
	local displayStore = Display.GetDisplayStore(false)

	local signal, setDefaultContentRegionWidth = Signals.createSignal(nil)

	local computed = Signals.createComputed(function(p)
		local result = signal(p)
		if result then
			return result
		end
		return displayStore.getViewportSize(p).X
	end)

	local computed2 = if FFlagEnableHomePageSduiPrefetch
		then Signals.createComputed(function(p): boolean
			local result = signal(p)
			return result ~= nil and result > 0
		end)
		else nil

	local collectionLayoutStore = createCollectionLayoutStore(computed)
	return {
		getContainerWidth = collectionLayoutStore.getContainerWidth,
		getDesignSpaceContainerWidth = collectionLayoutStore.getDesignSpaceContainerWidth,
		getItemsPerRow = collectionLayoutStore.getItemsPerRow,
		getNumItemsForAllCategories = collectionLayoutStore.getNumItemsForAllCategories,
		getIsContainerMeasured = computed2,
		setDefaultContentRegionWidth = setDefaultContentRegionWidth,
	}
end

return createMainCollectionLayoutStore