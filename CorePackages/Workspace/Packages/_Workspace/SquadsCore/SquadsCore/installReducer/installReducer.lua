local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local SquadPromptReducer = require(script.Parent.SquadPromptReducer)

local RoduxNetworking = require(SquadsCore.Http.RoduxNetworking)
local RoduxSquads = require(SquadsCore.RoduxSquads)
local SquadLocation = require(SquadsCore.Enums.SquadLocation)
local UserBlockingRodux = require(SquadsCore.Http.UserBlockingRodux)

local CrossExperience = require(parent.CrossExperience)
local CrossExperienceVoice = require(parent.CrossExperienceVoice)
local Rodux = require(parent.Rodux)
local SharedFlags = require(parent.SharedFlags)

local createPersistenceMiddleware = CrossExperience.Middlewares.createPersistenceMiddleware

local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice

local state = {
	NetworkStatus = RoduxNetworking.installReducer(),
	Squad = RoduxSquads.installReducer(),
	SquadPrompt = SquadPromptReducer,
	UserBlocking = UserBlockingRodux.installReducer(),
}

if GetFFlagEnableCrossExpVoice() then
	local persistenceMiddleware = createPersistenceMiddleware({
		storeKey = CrossExperience.Constants.STORAGE_CEV_STORE_KEY,
	})
	local crossExperienceVoice
	local result = persistenceMiddleware.restore()
	if result and result.Squad and result.Squad.CrossExperienceVoice then
		crossExperienceVoice = result.Squad.CrossExperienceVoice
	end
	state.CrossExperienceVoice = CrossExperienceVoice.installReducer(crossExperienceVoice)
end

return function(p)
	state.SquadPrompt = if p == SquadLocation.InExperience then SquadPromptReducer else nil
	return Rodux.combineReducers(state)
end