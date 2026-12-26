local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local ExperienceService = require(parent.ExperienceService).ExperienceService

local AppSquadTopBannerEventReceiver = require(script.Parent.AppSquadTopBannerEventReceiver)

local dependencies = require(Squads.dependencies)
local React = dependencies.React
local RoduxSquads = dependencies.RoduxSquads
local SquadEventReceiver = require(parent.SquadsCore.SquadEventReceiver)
local GetSquadExperienceInviteStore = require(parent.SquadsCore.Stores).GetSquadExperienceInviteStore
local useSignalState = require(parent.SignalsReact).useSignalState

local useDispatch = dependencies.Hooks.useDispatch
local useSelector = dependencies.Hooks.useSelector
local useCanAccessParty = require(Squads.Hooks.useCanAccessParty)

local CurrentSquadUpdated = RoduxSquads.Actions.CurrentSquadUpdated

local fFlagUseSignalsForSquadExperienceInvite = dependencies.SharedFlags.FFlagUseSignalsForSquadExperienceInvite

return function(_)
	local dispatch = useDispatch()

	local callback = React.useCallback(function(p)
		return if p.Squad and p.Squad.Squad then p.Squad.Squad.currentExperienceInvite else nil
	end, {})

	local v = if fFlagUseSignalsForSquadExperienceInvite
		then useSignalState(GetSquadExperienceInviteStore(false).getCurrentExperienceInvite)
		else useSelector(callback)

	local callback2 = React.useCallback(function(p)
		if p.Squad and p.Squad.Squad and p.Squad.Squad.currentSquadPersist then
			return p.Squad.Squad.currentSquadPersist.isPaused
		end
		return false
	end, {})
	local result = useSelector(callback2)

	React.useEffect(function()
		ExperienceService:RegisterForExperienceJoin(function()
			RoduxSquads.PersistManagers.currentSquadPersistManager.pause(dispatch)
		end)
		ExperienceService:RegisterForExperienceLeave(function()
			RoduxSquads.PersistManagers.currentSquadPersistManager.persistAndUpdateState(dispatch)
		end)
	end, { dispatch })

	React.useEffect(function()
		if v and result then
			if fFlagUseSignalsForSquadExperienceInvite then
				GetSquadExperienceInviteStore(false).currentExperienceInviteDismissed(
					v.notification.notificationId
				)
			else
				dispatch(
					RoduxSquads.Actions.CurrentExperienceInviteDismissed(
						v.notification.notificationId
					)
				)
			end
		end
	end, { v, result })

	local canAccessParty = useCanAccessParty()

	React.useEffect(function()
		if not canAccessParty then
			dispatch(CurrentSquadUpdated(nil))
		end
	end, { canAccessParty })

	return React.createElement(React.Fragment, nil, {
		appSquadTopBannerEventReceiver = React.createElement(AppSquadTopBannerEventReceiver),
		squadEventReceiver = if canAccessParty and not result then React.createElement(SquadEventReceiver) else nil,
	})
end