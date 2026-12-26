local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local AppStorageService = game:GetService("AppStorageService")

local RoduxSquads = require(SquadsCore.RoduxSquads)
local Constants = require(SquadsCore.Common.Constants)

local SquadExternalContractContext = require(SquadsCore.Components.SquadExternalContractProvider.SquadExternalContractContext)
local fetchActiveSquad = require(SquadsCore.Thunks.fetchActiveSquad)
local useCurrentSquadId = require(SquadsCore.Hooks.useCurrentSquadId)
local validateSquadId = require(SquadsCore.Common.validateSquadId)

local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect

return function()
	local dispatch = useDispatch()
	local currentSquadId = useCurrentSquadId() or ""
	local state, setState = React.useState(false)

	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local isChatEnabled = squadExternalContract.useIsChatEnabled()

	React.useEffect(function()
		if state then
			AppStorageService:SetItem(Constants.ACTIVE_SQUAD_APP_STORAGE_KEY, currentSquadId)
			AppStorageService:Flush()
		end
	end, { currentSquadId, state })

	useEffect(function()
		if not isChatEnabled then
			return
		end

		local item = AppStorageService:GetItem(Constants.ACTIVE_SQUAD_APP_STORAGE_KEY)
		local result = validateSquadId(item)
		if result and currentSquadId == "" then
			dispatch(fetchActiveSquad())
		elseif item ~= "" and not result or currentSquadId ~= "" and currentSquadId ~= item then
			dispatch(RoduxSquads.Actions.CurrentSquadUpdated(nil))
			AppStorageService:SetItem(Constants.ACTIVE_SQUAD_APP_STORAGE_KEY, "")
			AppStorageService:Flush()
		end

		setState(true)
	end, { isChatEnabled })

	return nil
end