local parent = script.Parent
local socialCardsParent = parent:FindFirstAncestor("SocialCards").Parent

local AnalyticsReporters = require(socialCardsParent.Analytics).AnalyticsReporters
local ExperienceService = require(socialCardsParent.ExperienceService)
local RobloxAppSessionization = require(socialCardsParent.RobloxAppSessionization)
local DiscoveryAnalytics = require(socialCardsParent.DiscoveryAnalytics)

local FFlagEnableExperienceInviteCardJoinAnalytics = require(socialCardsParent.SharedFlags).FFlagEnableExperienceInviteCardJoinAnalytics

local FFlagExperienceInviteCardFollowInviter = require(parent:FindFirstAncestor("SocialCards").Flags.FFlagExperienceInviteCardFollowInviter)

local InviteTypes = require(parent.InviteTypes)
local leaveCurrentExperience = require(parent.leaveCurrentExperience)
local logJoinClick = require(parent.logJoinClick).logJoinClick

local experienceService = ExperienceService.ExperienceService
local GameParams = ExperienceService.GameParams
local EventIngest = AnalyticsReporters.EventIngest
local SessionType = RobloxAppSessionization.SessionType
local SetGamePlaySession = RobloxAppSessionization.SetGamePlaySession
local gamePlayIntent = DiscoveryAnalytics.Events.gamePlayIntent

local ChatInviteCard = DiscoveryAnalytics.Constants.Context.ChatInviteCard

local function joinInvite(data, data2)
	local placeId = data.placeId
	local fn

	if FFlagEnableExperienceInviteCardJoinAnalytics then
		pcall(function()
			SetGamePlaySession(
				game:GetService("SessionService"),
				SessionType.StructuralIdentifier.GamePlayFromChat,
				true
			)
			logJoinClick({ conversationId = data2.conversationId, placeId = placeId })
		end)
		fn = function(joinAttemptId: string?)
			pcall(gamePlayIntent, EventIngest.new(game:GetService("EventIngestService")), ChatInviteCard, {
				placeId = placeId,
				rootPlaceId = tonumber(data2.rootPlaceId),
				universeId = data2.universeId,
				conversationId = data2.conversationId,
				joinAttemptId = joinAttemptId,
			})
		end
	end

	local gameParams = GameParams.fromParams({
		placeId = tonumber(placeId),
		userId =
			if FFlagExperienceInviteCardFollowInviter and data.followUserId then tonumber(data.followUserId) else nil,

		gameInstanceId = data.gameInstanceId,
		launchData = data.launchData,
		referredByPlayerId = if FFlagExperienceInviteCardFollowInviter and data.referredByPlayerId
			then tonumber(data.referredByPlayerId)
			else nil,

		referralPage = ChatInviteCard,
	})
	leaveCurrentExperience()
	experienceService:LaunchExperience(gameParams, ChatInviteCard, fn)
end

return joinInvite