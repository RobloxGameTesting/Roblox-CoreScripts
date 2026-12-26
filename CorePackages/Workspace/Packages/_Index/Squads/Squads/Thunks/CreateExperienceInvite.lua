local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local Http = require(parent.Http)
local localStorageKey = require(parent.LocalStorage).Enums.LocalStorageKey
local Promise = require(parent.Promise)

local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")

local Enums = require(parent.SquadsCore.Enums)
local Types = require(parent.SquadsCore.Types)
local dependencies = require(Squads.dependencies)

local Cryo = dependencies.Cryo
local NetworkingSquads = dependencies.NetworkingSquads
local RoduxSquads = dependencies.RoduxSquads
local SquadExperienceInviteSource = Enums.SquadExperienceInviteSource
local EventNames = require(parent.SquadsCore.EventNames)
local SquadPromptType = Enums.SquadPromptType
local encodeSquadMembers = require(parent.SquadsCore.encodeSquadMembers)

local GetSquadExperienceInviteStore = require(parent.SquadsCore.Stores).GetSquadExperienceInviteStore

local FFlagEncodeSquadMembersUpdated = require(parent.SquadsCore.Flags).FFlagEncodeSquadMembersUpdated
local fFlagEnableSquadRegroupExperimentation = dependencies.SharedFlags.FFlagEnableSquadRegroupExperimentation

local fFlagUseSignalsForSquadExperienceInviteStatus = dependencies.SharedFlags.FFlagUseSignalsForSquadExperienceInviteStatus
local luckyRecommendationExperimentation = dependencies.SocialExperiments.LuckyRecommendationExperimentation

local fFlagEnablePrivatePartyStartJoin = dependencies.SharedFlags.FFlagEnablePrivatePartyStartJoin
local SquadExperienceInviteType = Enums.SquadExperienceInviteType
local GetExperienceInviteRetryAfterStore = require(parent.SquadsCore.Stores).GetExperienceInviteRetryAfterStore

local function getRetryAfterSeconds(result): number? -- 1 equivalent call inferred from this helper
	local retryAfterSeconds = if type(result) == "table" then result.retryAfterSeconds else nil
	local number = tonumber(retryAfterSeconds)
	if not number or number <= 0 then
		return nil
	end

	return number
end

local thread

return function(p: string, p2, p3: string?, inviteType)
	return function(object)
		local state = object:getState()

		local currentSquad = state.Squad and state.Squad.Squad and state.Squad.Squad.currentSquad

		local squadId = currentSquad and currentSquad.squadId
		local parentChannelId = currentSquad and currentSquad.parentChannelId
		local members = if currentSquad and currentSquad.members then currentSquad.members else {}

		if not FFlagEncodeSquadMembersUpdated then
			encodeSquadMembers = function(value)
				value = Cryo.List.map(members, function(member)
					return member.userId
				end)

				local success, result = pcall(function()
					return HttpService:JSONEncode(value)
				end)

				if success then
					return result
				end

				return "[]"
			end
		end

		local squadMembers = encodeSquadMembers(members)

		if not squadId then
			return Promise.resolve()
		end

		local success, result = pcall(function()
			return AppStorageService:GetItem(localStorageKey.BrowserTrackerId)
		end)

		local voteIdentifier = if success then result else ""

		local function updateCurrentExperienceInviteStatus(isExperienceInvitePending)
			if fFlagUseSignalsForSquadExperienceInviteStatus then
				GetSquadExperienceInviteStore(false).currentExperienceInviteStatusUpdated(isExperienceInvitePending)
			else
				object:dispatch(RoduxSquads.Actions.CurrentExperienceInviteStatusUpdated({
					isExperienceInvitePending = isExperienceInvitePending,
				}))
			end
		end

		local function CreateExperienceInvite(callback)
			if thread then
				task.cancel(thread)
				thread = nil
			end

			updateCurrentExperienceInviteStatus(true)

			local state = {
				membershipEntityId = squadId,
				placeId = p,
				voteIdentifier = voteIdentifier,
			}

			local source
			if
				fFlagEnableSquadRegroupExperimentation
				or luckyRecommendationExperimentation.getLuckyRecommendationEnabled()
			then
				source = p3 or SquadExperienceInviteSource.Default
			end

			if source then
				state.source = source
			end

			if fFlagEnablePrivatePartyStartJoin then
				state.inviteType = inviteType or SquadExperienceInviteType.PlayWithPartyInPublicServer
			end

			return object:dispatch(NetworkingSquads.CreateExperienceInvite.API(state))
				:andThen(function(p4)
					local experienceInviteId = p4.responseBody.experienceInviteId
					p2.fireSquadAnalytics(EventNames.SquadExperienceInviteApiCall, {
						parentChannelId = parentChannelId,
						experienceInviteId = experienceInviteId,
						isSuccess = true,
						invitationPlaceId = tonumber(p),
						squadMembers = squadMembers,
						squadMembersCount = #members,
					})

					thread = task.delay(2, function()
						updateCurrentExperienceInviteStatus(false)
						thread = nil
					end)
					return experienceInviteId
				end)
				:catch(function(err)
					updateCurrentExperienceInviteStatus(false)

					local body = err.Body
					local success, result = pcall(function()
						return HttpService:JSONDecode(body)
					end)

					local errorType = if success then result.errorType else nil

					p2.fireSquadAnalytics(EventNames.SquadExperienceInviteApiCall, {
						parentChannelId = parentChannelId,
						isSuccess = false,
						errorMessage = errorType,
						errorType = if err.StatusCode then tostring(err.StatusCode) else nil,
						invitationPlaceId = tonumber(p),
						squadMembers = squadMembers,
						squadMembersCount = #members,
					})

					if err.StatusCode == Http.StatusCodes.CONFLICT then
						local retryAfterSeconds
						if success then
							retryAfterSeconds = getRetryAfterSeconds(result) -- inferred equivalent call
						end

						if retryAfterSeconds then
							GetExperienceInviteRetryAfterStore(false).block(squadId, retryAfterSeconds)
						else
							p2.setSquadPrompt(object, {
								onConfirm = function()
									callback(callback)
								end,
								promptType = SquadPromptType.InvitedToExperience,
							})
						end
					else
						p2.setSquadPrompt(object, { promptType = SquadPromptType.Error })
					end
				end)
		end

		return CreateExperienceInvite(CreateExperienceInvite)
	end
end