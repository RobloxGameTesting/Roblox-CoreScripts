local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local RoactNavigation = require(parent.RoactNavigation)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local AvatarWorkshopPolicyProvider = require(AvatarWorkshop.Components.AvatarWorkshopPolicyProvider)
local WorkshopWindowContext = require(AvatarWorkshop.Contexts.WorkshopWindowContext)
local WorkshopNavigator = require(AvatarWorkshop.Navigation.Navigators.WorkshopNavigator)
local RespawnDialogContainer = require(AvatarWorkshop.Components.Modals.RespawnDialogContainer)
local getAvatarStateStore = require(AvatarWorkshop.Stores.Getters.getAvatarStateStore)
local getUiStateStore = require(AvatarWorkshop.Stores.Getters.getUiStateStore)
local respawnAvatar = require(AvatarWorkshop.Utils.respawnAvatar)

local appContainer = RoactNavigation.createAppContainer(WorkshopNavigator)

local function AvatarWorkshopWindow(props)
	local tokens = useTokens()
	local signalState = useSignalState(getAvatarStateStore)
	local signalState2 = useSignalState(getUiStateStore)
	local signalState3 = useSignalState(signalState2.getIsRespawnDialogOpen)

	React.useEffect(function()
		signalState.loadCurrentAvatar()
	end, { signalState })

	local setIsRespawnDialogOpen = signalState2.setIsRespawnDialogOpen
	React.useEffect(function()
		return function()
			setIsRespawnDialogOpen(false)
		end
	end, { setIsRespawnDialogOpen })

	local getRespawnBehaviour = props.getRespawnBehaviour
	local respawnBehaviorChangedEvent = props.respawnBehaviorChangedEvent
	local respawnEnabled, setRespawnEnabled = React.useState(function()
		if getRespawnBehaviour == nil then
			return false
		end
		local respawnBehaviour = getRespawnBehaviour()
		return respawnBehaviour
	end)

	React.useEffect(function()
		local eventConnection =
			if respawnBehaviorChangedEvent then respawnBehaviorChangedEvent.Event:Connect(setRespawnEnabled) else nil

		if getRespawnBehaviour then
			local respawnBehaviour = getRespawnBehaviour()
			setRespawnEnabled(respawnBehaviour)
		end
		return function()
			if eventConnection then
				eventConnection:Disconnect()
			end
		end
	end, { respawnBehaviorChangedEvent, getRespawnBehaviour })

	local value = React.useMemo(function()
		return {
			verticalLayout = props.verticalLayout,
			onClose = props.onClose,
			respawnEnabled = respawnEnabled,
			respawn = function()
				if getRespawnBehaviour then
					respawnAvatar(getRespawnBehaviour)
				end
			end,
		}
	end, { props.verticalLayout, props.onClose, respawnEnabled, getRespawnBehaviour })

	return React.createElement("Frame", {
		Active = true,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = tokens.Color.Surface.Surface_100.Color3,
		BackgroundTransparency = tokens.Color.Surface.Surface_100.Transparency,
	}, {
		Corner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, tokens.Radius.Medium),
		}),

		Navigation = React.createElement(
			AvatarWorkshopPolicyProvider,
			nil,
			React.createElement(WorkshopWindowContext.Provider, { value = value }, {
				Navigator = React.createElement(appContainer),

				RespawnDialog = if signalState3 then React.createElement(RespawnDialogContainer) else nil,
			})
		),
	})
end

return AvatarWorkshopWindow