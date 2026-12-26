local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local SduiFriendRecommendationsStoresByConfigKey = require(script.Parent.SduiFriendRecommendationsStoresByConfigKey)

local FFlagPymkCarouselExtendProps = require(parent.SharedFlags).FFlagPymkCarouselExtendProps

return {
	RecommendationType = require(script.Parent.SduiRecommendationType),
	createStore =
		if FFlagPymkCarouselExtendProps then nil else require(script.Parent.createSduiFriendRecommendationsStore),
	getStore = if FFlagPymkCarouselExtendProps
		then SduiFriendRecommendationsStoresByConfigKey.get
		else require(script.Parent.getSduiFriendRecommendationsStore),
	disposeStore = if FFlagPymkCarouselExtendProps then SduiFriendRecommendationsStoresByConfigKey.dispose else nil,

	mapFromProto = require(script.Parent.mapSduiFriendRecommendationsFromProto),
}