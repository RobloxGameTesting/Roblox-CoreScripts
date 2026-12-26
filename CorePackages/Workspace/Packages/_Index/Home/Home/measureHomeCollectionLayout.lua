local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local CollectionViews = require(parent.CollectionViews)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local buildSduiCollectionInfo = SduiSharedUtilities.buildSduiCollectionInfo
local SharedFlags = require(parent.SharedFlags)
local FFlagSduiPreferredTextSizeLineBudgets = SharedFlags.FFlagSduiPreferredTextSizeLineBudgets

local udim = UDim.new(1, 72)

local function measureHomeCollectionLayout()
	if not CollectionViews.getMainCollectionLayoutStore(false).getIsContainerMeasured(false) then
		return nil
	end

	return buildSduiCollectionInfo(
		"Small",
		udim,
		if FFlagSduiPreferredTextSizeLineBudgets then 3 else nil
	)
end

return measureHomeCollectionLayout