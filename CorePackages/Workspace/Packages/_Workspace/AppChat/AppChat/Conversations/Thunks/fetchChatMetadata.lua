local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local GetAppLoadedStore = require(AppChat.Stores.GetAppLoadedStore)
local RoactChatAnalytics = require(AppChat.LegacyAnalytics.RoactChatAnalytics)
local result = require(AppChat.Logger):new(script.Name)

local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local Analytics = require(parent.Analytics).Analytics
local analytics = Analytics.new(RbxAnalyticsService)

local AppChatNetworking = require(parent.AppChatNetworking)

return function()
	result:info("Fetching chat metadata...")

	return function(object)
		local localUserId = object:getState().LocalUserId

		return object:dispatch(AppChatNetworking.rodux.GetMetadata.API())
			:andThen(function(p)
				local isChatEnabled = p.responseBody.isChatEnabled

				if isChatEnabled then
					result:info("Chat is enabled and privacy settings allow chat")

					if localUserId then
						local roactChatAnalytics = RoactChatAnalytics.new(analytics, localUserId)
						roactChatAnalytics:userLoadedChat()
					end
				else
					result:info("Chat is disabled or privacy settings do not allow chat")
				end

				GetAppLoadedStore(false).setAppLoaded(isChatEnabled)
				return isChatEnabled
			end)
			:catch(function(err)
				result:warning("FetchChatData failed with error: {}", tostring(err))
			end)
	end
end