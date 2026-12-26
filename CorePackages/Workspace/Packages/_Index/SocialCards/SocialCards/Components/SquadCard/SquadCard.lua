local SocialCards = script:FindFirstAncestor("SocialCards")
local parent = SocialCards.Parent

local Cryo = require(parent.Cryo)

local Foundation = require(parent.Foundation)
local Http = require(parent.Http)
local LuauPolyfill = require(parent.LuauPolyfill)
local React = require(parent.React)
local SquadExternalContractProvider = require(parent.SquadsCore.SquadExternalContractProvider)
local useCurrentSquadSelector = require(parent.RoduxSquads).Hooks.useCurrentSquadSelector
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useNavigationFocus = require(parent.Navigation).useNavigationFocus

local NetworkingSquads = require(parent.SquadsCore.Http).NetworkingSquads
local SquadExternalContractContext = SquadExternalContractProvider.SquadExternalContractContext
local SquadViewFlags = SquadExternalContractProvider.SquadViewFlags

local clearInterval = LuauPolyfill.clearInterval
local setInterval = LuauPolyfill.setInterval

local SquadStartedCard = require(SocialCards.Components.SquadCard.SquadStartedCard)
local SquadEndedCard = require(SocialCards.Components.SquadCard.SquadEndedCard)

local function SquadCard(props)
	local dispatch = useDispatch()
	local localUserId = useLocalUserId()

	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local currentSquadSelector = useCurrentSquadSelector()
	local v = if currentSquadSelector then currentSquadSelector.squadId == props.group_up_id else false

	local callback = React.useCallback(function(p)
		if v then
			local userIds = {}
			for _, member in ipairs(currentSquadSelector.members) do
				table.insert(userIds, member.userId)
			end
			return userIds
		end
		return Cryo.List.filter(p, function(p: number)
			return tostring(p) ~= localUserId
		end)
	end, { v, currentSquadSelector, localUserId })

	local state, setState = React.useState(props.is_alive)
	local participantUserIds, setParticipantUserIds = React.useState(callback(props.participant_user_ids))

	local navigationFocus = useNavigationFocus()
	local v2 = v and navigationFocus
	React.useEffect(function()
		if v2 then
			squadExternalContract.updateSquadViewFlags(SquadViewFlags.SquadSystemMessage, true)
		end
		return function()
			if v2 then
				squadExternalContract.updateSquadViewFlags(SquadViewFlags.SquadSystemMessage, false)
			end
		end
	end, { squadExternalContract.updateSquadViewFlags, v2 })

	React.useEffect(function()
		setParticipantUserIds(callback(props.participant_user_ids))
	end, { setParticipantUserIds, props.participant_user_ids, callback })

	local callback2 = React.useCallback(function(squadId: string)
		dispatch(NetworkingSquads.GetSquadFromSquadId.API({ squadId = squadId }))
			:andThen(function(p)
				if p and p.responseBody and p.responseBody.groupUp and p.responseBody.groupUp.members then
					local userIds = {}
					for _, member in ipairs(p.responseBody.groupUp.members) do
						table.insert(userIds, member.userId)
					end
					setParticipantUserIds(userIds)
				end
			end)
			:catch(function(err)
				if err.StatusCode == Http.StatusCodes.NOT_FOUND then
					setState(false)
				else
					warn("Unsupported error type")
				end
			end)
	end, { dispatch })

	React.useEffect(function()
		local result

		if state and not v then
			result = setInterval(function()
				callback2(props.group_up_id)
			end, 10000)
		end

		return function()
			if result then
				clearInterval(result)
			end
		end
	end, { callback2, state, v, props.group_up_id })

	local children = React.useMemo(function()
		if state then
			return (React.createElement(SquadStartedCard, {
				conversationId = props.conversation_id,
				participantUserIds = participantUserIds,
				squadLocation = props.moduleLocation,
			}))
		end
		return (React.createElement(SquadEndedCard, {
			conversationId = props.conversation_id,
			squadLocation = props.moduleLocation,
		}))
	end, { state, participantUserIds, props.conversation_id, props.group_up_id })

	return React.createElement(Foundation.View, {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(0, 280, 0, 0),
	}, children)
end

return SquadCard