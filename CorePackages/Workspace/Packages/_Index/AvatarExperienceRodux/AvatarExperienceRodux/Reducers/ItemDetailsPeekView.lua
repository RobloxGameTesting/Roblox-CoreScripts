local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")
local parent = AvatarExperienceRodux.Parent

local Cryo = require(parent.Cryo)
local PeekViewState = require(parent.PeekView).PeekViewState
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local Rodux = require(parent.Rodux)

local SetItemDetailsPeekViewState = require(AvatarExperienceRodux.Actions.SetItemDetailsPeekViewState)
local SetItemTryOnPeekViewState = require(AvatarExperienceRodux.Actions.SetItemTryOnPeekViewState)
local SetTryOnManagerPeekViewState = require(AvatarExperienceRodux.Actions.SetTryOnManagerPeekViewState)
local SetLookDetailsPeekViewSelectedTab = require(AvatarExperienceRodux.Actions.SetLookDetailsPeekViewSelectedTab)

local CharacterHistoryStateChangeButtonActivated = AvatarExperienceCommon.State.Actions.CharacterHistoryStateChangeButtonActivated

local v = {
	viewState = PeekViewState.Closed,
	tryOnViewState = PeekViewState.Closed,
	tryOnManagerViewState = PeekViewState.Closed,
	lookDetailsSelectedTab = 2,
}
return Rodux.createReducer(v, {
	[SetItemDetailsPeekViewState.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { viewState = p2.viewState })
	end,
	[SetItemTryOnPeekViewState.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { tryOnViewState = p2.viewState })
	end,
	[SetTryOnManagerPeekViewState.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { tryOnManagerViewState = p2.viewState })
	end,
	[SetLookDetailsPeekViewSelectedTab.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { lookDetailsSelectedTab = p2.selectedTab })
	end,
	[CharacterHistoryStateChangeButtonActivated.name] = function(p, p2)
		if p2.tryOn and p2.tryOn.OutfitTryOn then
			local lookId = p2.tryOn.OutfitTryOn.LookId
			local flag = lookId ~= nil and lookId ~= Cryo.None
			local isClosed = flag and p.tryOnManagerViewState == PeekViewState.Closed
			local flag2 = not flag and p.tryOnManagerViewState ~= PeekViewState.Closed
			return Cryo.Dictionary.join(p, {
				tryOnManagerViewState = if isClosed then PeekViewState.SuperBrief
					elseif flag2 then PeekViewState.Closed
					else p.tryOnManagerViewState,
			})
		end
		return p
	end,
})