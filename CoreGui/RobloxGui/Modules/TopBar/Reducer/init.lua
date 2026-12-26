local CorePackages = game:GetService("CorePackages")
local Rodux = require(CorePackages.Packages.Rodux)
local CrossExperienceVoice = require(CorePackages.Workspace.Packages.CrossExperienceVoice)
local CrossExperience = require(CorePackages.Workspace.Packages.CrossExperience)
local createPersistenceMiddleware = CrossExperience.Middlewares.createPersistenceMiddleware

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeHealthBar = CoreGuiCommon.Flags.FFlagTopBarSignalizeHealthBar
local GetFFlagEnableCrossExpVoice = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagEnableCrossExpVoice

local parent = script.Parent

local FFlagTopBarDeprecateCoreGuiRodux = require(parent.Flags.FFlagTopBarDeprecateCoreGuiRodux)
local FFlagTopBarDeprecateChatRodux = require(parent.Flags.FFlagTopBarDeprecateChatRodux)

local DisplayOptions = require(script.DisplayOptions)
local CoreGuiEnabled = require(script.CoreGuiEnabled)
local Health = require(script.Health)
local MoreMenu = require(script.MoreMenu)
local Chat = require(script.Chat)
local Respawn = require(script.Respawn)
local GameInfo = require(script.GameInfo)

local state = {
	displayOptions = DisplayOptions,
	coreGuiEnabled = if FFlagTopBarDeprecateCoreGuiRodux then nil else CoreGuiEnabled,
	health = if FFlagTopBarSignalizeHealthBar then nil else Health,
	moreMenu = MoreMenu,
	chat = if FFlagTopBarDeprecateChatRodux then nil else Chat,
	respawn = Respawn,
	gameInfo = GameInfo,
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
	state.Squad = Rodux.combineReducers({
		CrossExperienceVoice = CrossExperienceVoice.installReducer(crossExperienceVoice),
	})
end

local combinedReducers = Rodux.combineReducers(state)

return combinedReducers