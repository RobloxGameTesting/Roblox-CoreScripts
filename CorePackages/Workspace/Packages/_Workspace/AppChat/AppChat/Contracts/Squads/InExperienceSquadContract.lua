local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local SocialExperiments = require(parent.SocialExperiments)
local SquadExternalContractProvider = require(parent.SquadsCore.SquadExternalContractProvider)
local Enums = require(parent.SquadsCore.Enums)

local SetSquadPrompt = require(parent.SquadsCore.Actions).SetSquadPrompt
local CloseSquadPrompt = require(parent.SquadsCore.Actions).CloseSquadPrompt

local SquadRootViewType = Enums.SquadRootViewType
local makeSquadContract = SquadExternalContractProvider.makeSquadContract

local InExperienceAppChatModal = require(AppChat.App.InExperienceAppChatModal)

local SquadCoordinationExperienceJoinExperimentation = SocialExperiments.SquadCoordinationExperienceJoinExperimentation

local SquadContract = require(script.Parent.SquadContract)

local function setSquadPrompt(object, squadPrompt)
	object:dispatch(SetSquadPrompt(squadPrompt))
end

local function useSquadRootView()
	local state, setState = React.useState(
		if SquadCoordinationExperienceJoinExperimentation.getIsSquadLobbySessionEnabled and InExperienceAppChatModal.default:getVisible() then SquadRootViewType.InExperienceAppChatModal else SquadRootViewType.None
	)
	React.useEffect(function()
		local eventConnection = InExperienceAppChatModal.default.visibilitySignal.Event:Connect(function(flag)
			if flag then
				setState(SquadRootViewType.InExperienceAppChatModal)
			else
				setState(SquadRootViewType.None)
			end
		end)

		return function()
			if eventConnection then
				eventConnection:Disconnect()
			end
		end
	end, {})

	return state
end

local squadContract = makeSquadContract(Cryo.Dictionary.union(SquadContract, {
	setSquadPrompt = setSquadPrompt,
	closeSquadPrompt = CloseSquadPrompt,
	useSquadRootView = useSquadRootView,
}))

return squadContract