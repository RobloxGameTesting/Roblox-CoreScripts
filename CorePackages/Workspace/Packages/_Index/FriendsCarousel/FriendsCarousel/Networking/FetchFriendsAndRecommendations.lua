local Package = script.Parent.Parent
local parent = Package.Parent
local dependencies = require(Package.dependencies)

local NetworkingFriends = dependencies.NetworkingFriends
local NetworkingAliases = dependencies.NetworkingAliases
local Promise = dependencies.Promise
local Dash = dependencies.Dash

local Analytics = require(Package.Analytics)
local EventNames = Analytics.EventNames
local Analytics2 = require(Package.Analytics).Analytics
local FetchNames = require(Package.Analytics.FetchNames)

local UIBlox = require(parent.UIBlox)
local RetrievalStatus = UIBlox.App.Loading.Enum.RetrievalStatus

local UserSorts = require(Package.Common.UserSorts)

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local Timers = SocialLuaAnalytics.Analytics.Timing.Timers

local logger = dependencies.logger
local result = logger:new("FriendsCarousel/" .. script.Name)

local refreshCount = 0

return function(p)
	return function(object)
		local localUserId = tostring(object:getState().LocalUserId)

		local fireAnalyticsEvent = Analytics2({
			infoForAllEvents = { uid = localUserId },
		}).fireAnalyticsEvent

		local timers = Timers()
		local result2 = timers.start()

		return object:dispatch(NetworkingFriends.GetFriendsFromUserId.API(localUserId, {
			userSort = UserSorts.StatusFrequents,
		}))
			:andThen(function(p2)
				local data = p2.responseBody.data
				local friendCount = data and #data or 0
				refreshCount = if p and p.refresh then refreshCount + 1 else refreshCount

				local mapped = if data
					then Dash.map(data, function(p)
						return p.id
					end)
					else {}

				local loadingTime = timers.stop(result2)

				fireAnalyticsEvent(EventNames.FriendsEndpointLoadingTime, {
					status = RetrievalStatus.Done.rawValue(),
					loadingTime = loadingTime,
					fetch = FetchNames.OldAllFriends,
				})

				object:dispatch(NetworkingAliases.GetTagsFromUserIds.API(mapped))
					:andThen(function()
						return Promise.resolve()
					end)
					:catch(function(err)
						result:info(`GetTagsFromUserIds failed: {err}`)
					end)

				if fireAnalyticsEvent then
					fireAnalyticsEvent(EventNames.CarouselLoadedWithUsers, {
						friendCount = friendCount,
						recommendationCount = 0,
						recommendationLimit = true,

						refreshCount = refreshCount,
						fetchedRecommendations = false,
					})
				end

				return Promise.resolve(data)
			end)
	end
end