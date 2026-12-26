local Reducers = require(script.Reducers)
local Actions = require(script.Actions)
local Models = require(script.Models)
local Enums = require(script.Enums)
local Hooks = require(script.Hooks)
local Logger = require(script.Logger)
local RoduxSquadsTypes = require(script.RoduxSquadsTypes)

local parent = script.Parent
local Rodux = require(parent.Rodux)
local Cryo = require(parent.Cryo)
local RoduxNetworking = require(parent.RoduxNetworking)
local NetworkingSquads = require(parent.NetworkingSquads)

local FFlagUseSignalsForSquadExperienceInviteStatus = require(parent.SharedFlags).FFlagUseSignalsForSquadExperienceInviteStatus
local FFlagUseSignalsForSquadExperienceInvite = require(parent.SharedFlags).FFlagUseSignalsForSquadExperienceInvite

return {
	["jest.config"] = script["jest.config"],
	config = function(p)
		p = Cryo.Dictionary.join(p, {
			NetworkingSquads = NetworkingSquads.config({ roduxNetworking = RoduxNetworking.mock() }),
		})

		local currentSquad, currentSquadPersist, currentSquadPersistManager = Reducers.currentSquad(p)
		return {
			installReducer = function()
				return Rodux.combineReducers({
					currentSquad = currentSquad,
					currentSquadPersist = currentSquadPersist,
					currentExperienceInvite =
						if FFlagUseSignalsForSquadExperienceInvite then nil else Reducers.currentExperienceInvite(p),
					currentExperienceInviteStatus = if FFlagUseSignalsForSquadExperienceInviteStatus
						then nil
						else Reducers.currentExperienceInviteStatus(),
				})
			end,
			PersistManagers = { currentSquadPersistManager = currentSquadPersistManager },
			Actions = Actions,
			Models = Models,
			Enums = Enums,
		}
	end,
	Hooks = Hooks,
	Logger = Logger,
	RoduxSquadsTypes = RoduxSquadsTypes,
}