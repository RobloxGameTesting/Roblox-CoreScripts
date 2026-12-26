local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local dependencies = require(PYMKCarousel.dependencies)
local context = dependencies.SocialLibraries.Context

local PYMKCarouselAnalyticsContext = require(script.PYMKCarouselAnalyticsContext)
local setupFireEvent = require(script.setupFireEvent)
local useAnalytics = require(script.useAnalytics)
local useUserSeenEvent = require(script.useUserSeenEvent)
local useUserSeenCollectionEvent = require(script.useUserSeenCollectionEvent)

local getFFlagPYMKAddFriendsEntry = dependencies.getFFlagPYMKAddFriendsEntry

return {
	setupFireEvent = setupFireEvent,
	Context = PYMKCarouselAnalyticsContext,
	connect = context.getConnect(PYMKCarouselAnalyticsContext),
	with = context.getWith(PYMKCarouselAnalyticsContext),
	EventNames = require(script.EventNames),
	BtnValues = if getFFlagPYMKAddFriendsEntry() then require(script.BtnValues) else nil,
	useAnalytics = useAnalytics,
	useUserSeenEvent = useUserSeenEvent,
	useUserSeenCollectionEvent = useUserSeenCollectionEvent,
}