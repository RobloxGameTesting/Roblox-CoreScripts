local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local RobloxAppEnums = require(parent.RobloxAppEnums)

local Carousel = require(script.Parent.Carousel)
local Navigation = require(parent.Navigation)

local useSocialCarouselAnalytics = require(SocialCarousel.Analytics.useSocialCarouselAnalytics)
local useTilesSeenCollection = require(SocialCarousel.Analytics.useTilesSeenCollection)
local AppPage = RobloxAppEnums.AppPage
local useNavigation = Navigation.useNavigation
local FFlagShowRequestsInCarouselForAllUsers = require(parent.SharedFlags).FFlagShowRequestsInCarouselForAllUsers

local function CarouselContainer(props)
	local socialCarouselAnalytics = useSocialCarouselAnalytics()
	local tilesSeenCollection = useTilesSeenCollection()
	local navigation = useNavigation()
	local ref = React.useRef({ startIndex = 1, endIndex = 1 })

	local onActivateHeader = React.useCallback(function()
		socialCarouselAnalytics.friendsHeaderPressed()
		navigation.navigate(AppPage.CoHubMyConnections)
	end, { navigation })

	local callback = React.useCallback(function(p: string, p2: number, p3)
		local current = ref.current
		if p2 >= current.startIndex and p2 <= current.endIndex then
			tilesSeenCollection.addTileToCollection(p, p2, p3)
		end
	end, { tilesSeenCollection })

	return React.createElement(Carousel, {
		onActivateHeader = onActivateHeader,
		onTileContentChanged = if FFlagShowRequestsInCarouselForAllUsers then nil else callback,
		appCompositionEnabled = props.appCompositionEnabled,
		carouselFrameRef = if FFlagShowRequestsInCarouselForAllUsers then props.carouselFrameRef else nil,
	})
end

return CarouselContainer