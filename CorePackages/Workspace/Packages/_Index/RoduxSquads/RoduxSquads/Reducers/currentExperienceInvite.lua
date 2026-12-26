local RoduxSquads = script:FindFirstAncestor("RoduxSquads")
local Logger = require(RoduxSquads.Logger)
local parent = RoduxSquads.Parent
local Cryo = require(parent.Cryo)
local Rodux = require(parent.Rodux)
local CurrentExperienceInviteUpdated = require(RoduxSquads.Actions).CurrentExperienceInviteUpdated
local CurrentExperienceInviteDismissed = require(RoduxSquads.Actions).CurrentExperienceInviteDismissed
local CurrentExperienceInviteReceived = require(RoduxSquads.Actions).CurrentExperienceInviteReceived
local ExperienceInviteModel = require(RoduxSquads.Models).ExperienceInviteModel

local RoduxSquadsTypes = require(script.Parent.Parent.RoduxSquadsTypes)

return function(p)
	local networkingSquads = p.NetworkingSquads

	local function fn(p, model)
		if
			p
			and p.notification.experienceInviteId == model.experienceInviteId
			and (p.model == nil or p.model.versionId < model.versionId)
		then
			return Cryo.Dictionary.join(p, { model = model })
		end

		return p
	end

	return Rodux.createReducer(nil, {
		[networkingSquads.CreateExperienceInvite.Succeeded.name] = function(p, p2)
			local responseBody = p2.responseBody
			Logger:debug(
				"Create experience invite success. ExperienceInviteId: {}",
				responseBody.experienceInviteId
			)

			return p
		end,

		[networkingSquads.GetExperienceInvite.Succeeded.name] = function(p, p2)
			local responseBody = p2.responseBody

			assert(responseBody, "Experience invite must exist.")
			return fn(p, ExperienceInviteModel.format(responseBody))
		end,

		[networkingSquads.VoteForExperienceInvite.Succeeded.name] = function(p, p2)
			local responseBody = p2.responseBody
			Logger:debug("Vote experience invite success. ExperienceInviteId: {}", responseBody.experienceInviteId)
			return fn(p, ExperienceInviteModel.format(responseBody))
		end,

		[CurrentExperienceInviteUpdated.name] = function(p, p2)
			local experienceInvite = p2.payload.experienceInvite
			assert(experienceInvite, "Experience invite must exist.")
			return fn(p, ExperienceInviteModel.format(experienceInvite))
		end,

		[CurrentExperienceInviteReceived.name] = function(p, p2)
			local experienceInviteId = p2.payload.experienceInviteId
			if p == nil or p.notification.experienceInviteId ~= experienceInviteId then
				return {
					notification = {
						experienceInviteId = experienceInviteId,
						membershipEntityId = p2.payload.membershipEntityId,
						notificationId = p2.payload.notificationId,
						isInviter = p2.payload.isInviter,
					},
				}
			end

			return p
		end,

		[CurrentExperienceInviteDismissed.name] = function(p, p2)
			if p and p.notification.notificationId == p2.payload.notificationId then
				return nil
			end

			return p
		end,
	})
end