local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")
local parent = AvatarExperienceSave.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local SaveStatusEnum = require(AvatarExperienceSave.Enums.SaveStatusEnum)

local defineFastFlag = game:DefineFastFlag("FFlagAXFixAvatarSaveContext", false)

if defineFastFlag then
	return (React.createContext({
		getHistorySignal = Signals.createSignal({}),
		getCurrentHistoryIndexSignal = Signals.createSignal(0),
		updateHistoryIndexAndGetCharacterData = function(_: number)
			return nil
		end,
		getLastSuccessfullySavedStateSignal = Signals.createSignal({}),
		getSaveEligibilityStatusSignal = Signals.createSignal(SaveStatusEnum.AlreadySaved),
		autoSaveNextNewSaveData = function(_: number?)
			return nil
		end,
		trySaveAvatar = function()
			return nil
		end,
	}))
end
local context = React.createContext(nil)

return context