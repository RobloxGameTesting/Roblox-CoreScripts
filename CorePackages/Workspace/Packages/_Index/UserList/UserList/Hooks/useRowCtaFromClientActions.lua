local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local Types = require(UserList.Common.Types)
local Constants = require(UserList.Common.Constants)
local ClientCtaRegistry = require(UserList.Cta.ClientCtaRegistry)
local useFriendingHandlers = require(UserList.Hooks.useFriendingHandlers)

local function fn() end

local function useRowCtaFromClientActions(data)
	local friendingHandlers = useFriendingHandlers({
		showToast = data.showToast,
		friendshipOriginSourceType = data.friendshipOriginSourceType,
	})

	local userId = data.userId
	local state, setState = React.useState({})
	local ref = React.useRef({})
	local ref2 = React.useRef(true)
	React.useEffect(function()
		ref2.current = true
		return function()
			ref2.current = false
		end
	end, {})

	local entry = state[userId]
	local primaryClientAction = data.primaryClientAction
	local secondaryClientAction = data.secondaryClientAction
	local onClientActionSuccess = data.onClientActionSuccess

	return React.useMemo(
		function()
			local function setInFlightAction(userId: string, inFlightAction) -- 2 equivalent calls inferred from this helper
				setState(function(p)
					local clone = table.clone(p)
					clone[userId] = inFlightAction
					return clone
				end)
			end

			local function runAction(clientAction)
				local handlerKey = ClientCtaRegistry[clientAction].handlerKey
				local friendingHandler = if handlerKey then friendingHandlers[handlerKey] else nil
				if ref.current[userId] or not friendingHandler then
					return
				end
				local userId2 = userId
				ref.current[userId2] = true
				setInFlightAction(userId2, clientAction) -- inferred equivalent call
				friendingHandler(userId2, function()
					if onClientActionSuccess then
						onClientActionSuccess(clientAction)
					end
				end):finally(function()
					ref.current[userId2] = nil
					if ref2.current then
						setInFlightAction(userId2) -- inferred equivalent call
					end
				end)
			end

			local function buildCta(clientAction)
				local clientCta = if clientAction then ClientCtaRegistry[clientAction] else nil
				if clientAction == nil or clientCta == nil then
					return nil
				end
				local flag = entry ~= nil and entry ~= clientAction
				return {
					type = clientCta.buttonType,
					icon = clientCta.icon,
					onActivated = if clientCta.isDisabled
						then fn
						else function()
							runAction(clientAction)
						end,
					isDisabled = if clientCta.isDisabled or flag then true else nil,
					isLoading = if entry == clientAction then true else nil,
					minWidth = Constants.DEFAULT_PRIMARY_CTA_MIN_WIDTH,
					maxWidth = Constants.DEFAULT_PRIMARY_CTA_MAX_WIDTH,
				}
			end

			return {
				primaryCta = buildCta(primaryClientAction),
				secondaryCta = buildCta(secondaryClientAction),
			}
		end,
		{
			userId,
			entry,
			primaryClientAction,
			secondaryClientAction,
			onClientActionSuccess,
			friendingHandlers,
		}
	)
end

return useRowCtaFromClientActions