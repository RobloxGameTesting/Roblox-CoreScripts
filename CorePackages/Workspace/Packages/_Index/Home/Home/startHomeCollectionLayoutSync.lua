local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local Signals = require(parent.Signals)
local CollectionViews = require(parent.CollectionViews)
local Display = require(parent.Display)

local measureHomeCollectionLayout = require(Home.measureHomeCollectionLayout)
local writeHomePageSduiCollectionLayout = require(Home.writeHomePageSduiCollectionLayout)

local function startHomeCollectionLayoutSync()
	local mainCollectionLayoutStore = CollectionViews.getMainCollectionLayoutStore(false)
	local displayStore = Display.GetDisplayStore(false)

	local computed = Signals.createComputed(function(p)
		mainCollectionLayoutStore.getContainerWidth(p)
		mainCollectionLayoutStore.getIsContainerMeasured(p)
		displayStore.getViewportSize(p)
		displayStore.getTopBarHeight(p)
		local homeCollectionLayout = measureHomeCollectionLayout()
		return if homeCollectionLayout then homeCollectionLayout.rows_above_fold else nil
	end)

	local debounce = false
	return Signals.createEffect(function(p)
		local result = computed(p)

		mainCollectionLayoutStore.getNumItemsForAllCategories(p)

		if result == nil or debounce then
			return
		end
		debounce = true
		task.delay(1, function()
			debounce = false
			local homeCollectionLayout = measureHomeCollectionLayout()
			if homeCollectionLayout then
				writeHomePageSduiCollectionLayout(homeCollectionLayout)
			end
		end)
	end)
end

return startHomeCollectionLayoutSync