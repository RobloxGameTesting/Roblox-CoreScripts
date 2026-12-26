local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local Cryo = require(parent.Cryo)
local RoduxSquads = require(parent.RoduxSquads)
local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

local experienceInviteModel = require(SquadsCore.RoduxSquads).Models.ExperienceInviteModel

local function getAndUpdateState(p, model)
	if
		p
		and p.notification.experienceInviteId == model.experienceInviteId
		and (p.model == nil or p.model.versionId < model.versionId)
	then
		return Cryo.Dictionary.join(p, { model = model })
	end

	return p
end

local function createSquadExperienceInviteStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(false)

	local sessionScopedSignal2, fn2 = createSessionScopedSignal(nil)

	local computed = Signals.createComputed(function(p)
		return sessionScopedSignal2(p) ~= nil
	end)

	local function currentExperienceInviteStatusUpdated(flag: boolean)
		fn(flag)
	end

	local function fn3(p)
		assert(p, "Experience invite must exist.")
		local formatted = experienceInviteModel.format(p)
		fn2(function(p)
			return getAndUpdateState(p, formatted)
		end)
	end

	local function currentExperienceInviteReceived(
		experienceInviteId: string,
		membershipEntityId: string,
		notificationId: string,
		isInviter: boolean
	)
		fn2(function(p)
			if p == nil or p.notification.experienceInviteId ~= experienceInviteId then
				return {
					notification = {
						experienceInviteId = experienceInviteId,
						membershipEntityId = membershipEntityId,
						notificationId = notificationId,
						isInviter = isInviter,
					},
				}
			end
			return p
		end)
	end

	local function currentExperienceInviteDismissed(notificationId: string)
		fn2(function(p)
			if p and p.notification.notificationId == notificationId then
				return nil
			end
			return p
		end)
	end

	local function reset()
		fn(false)
		fn2(nil)
	end

	return {
		getIsExperienceInvitePending = sessionScopedSignal,
		getCurrentExperienceInvite = sessionScopedSignal2,
		getHasCurrentExperienceInvite = computed,
		currentExperienceInviteStatusUpdated = currentExperienceInviteStatusUpdated,
		currentExperienceInviteReceived = currentExperienceInviteReceived,
		currentExperienceInviteUpdated = fn3,
		currentExperienceInviteDismissed = currentExperienceInviteDismissed,
		getExperienceInviteSucceeded = fn3,
		voteForExperienceInviteSucceeded = fn3,
		reset = reset,
	}
end

return createSquadExperienceInviteStore