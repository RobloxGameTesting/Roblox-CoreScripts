local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local SwitchServer = script:FindFirstAncestor("SwitchServer")
local parent = SwitchServer.Parent
local RunService = game:GetService("RunService")

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local Constants = require(SwitchServer.Constants)

local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local Orientation = Foundation.Enums.Orientation
local useLocalization = Localization.Hooks.useLocalization

local useFocusRoot = FocusNavigationUtils.useFocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local eventMap = { [Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack }

local LaunchGame = require(parent.GameLaunch).LaunchGame
local default = require(parent.ExperienceService).GameProtocol.default

local RecentServerHistory = require(SwitchServer.RecentServerHistory)
local callTeleportSwitchServer = require(SwitchServer.Utils.callTeleportSwitchServer)

local SwitchServerTelemetry = require(SwitchServer.Telemetry.SwitchServerTelemetry)
local FFlagUseTeleportForLuaSwitchServerImpl = require(SwitchServer.Flags.FFlagUseTeleportForLuaSwitchServerImpl)
local FFlagUseMultipleServerIdsForSwitchServer = require(SwitchServer.Flags.FFlagUseMultipleServerIdsForSwitchServer)

local function simpleLeaveGame() -- 1 equivalent call inferred from this helper
	GuiService.SelectedCoreObject = nil
	for _ = 1, 2 do
		RunService.RenderStepped:Wait()
	end
	game:Shutdown()
end

local function SwitchServerConfirmationDialog(props)
	local localization = useLocalization({
		title = Constants.CONFIRMATION.TITLE,
		body = Constants.CONFIRMATION.BODY,
		confirm = Constants.CONFIRMATION.CONFIRM,
		cancel = Constants.CONFIRMATION.CANCEL,
	})

	local onActivated = React.useCallback(function()
		SwitchServerTelemetry.sendSwitchServerConfirmationActions({ event_type = "confirm" })
		props.setSwitchServerConfirmationOpen(false)
		if FFlagUseTeleportForLuaSwitchServerImpl and game:GetEngineFeature("SwitchServerAvailable") then
			if FFlagUseMultipleServerIdsForSwitchServer then
				callTeleportSwitchServer(RecentServerHistory.default:getRecentServerIds())
			else
				callTeleportSwitchServer()
			end
			return
		end
		LaunchGame(
			tostring(game.PlaceId),
			Constants.REFERRAL_PAGE,
			{ gameIdToExclude = tostring(game.JobId) },
			default,
			Constants.SOURCE
		)
		simpleLeaveGame() -- inferred equivalent call
	end, { props.setSwitchServerConfirmationOpen, game.PlaceId, game.JobId })

	local ref = React.useRef(false)
	local callback = React.useCallback(function()
		if ref.current then
			return
		end
		ref.current = true
		SwitchServerTelemetry.sendSwitchServerConfirmationActions({ event_type = "cancel" })
		props.setSwitchServerConfirmationOpen(false)
	end, { props.setSwitchServerConfirmationOpen })

	React.useEffect(function()
		ContextActionService:BindCoreAction(
			"SwitchServerConfirmationCloseOnBack",
			function(_, userInputState)
				if userInputState == Enum.UserInputState.Begin then
					callback()
				end

				return Enum.ContextActionResult.Sink
			end,
			false,
			Enum.KeyCode.Escape,
			Enum.KeyCode.ButtonB
		)

		return function()
			ContextActionService:UnbindCoreAction("SwitchServerConfirmationCloseOnBack")
		end
	end, { callback })

	React.useEffect(function()
		GuiService:SetMenuIsOpen(true, "SwitchServerConfirmation")
		return function()
			GuiService:SetMenuIsOpen(false, "SwitchServerConfirmation")
		end
	end, {})

	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					callback()
					object:cancel()
				end),
			},
		}
	end, { callback })

	local ref2 = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})

	return React.createElement(Dialog.Root, {
		ref = ref2,
		size = DialogSize.Small,
		hasBackdrop = true,
		disablePortal = false,
		onClose = callback,
	}, {
		DialogTitle = React.createElement(Dialog.Title, {
			text = localization.title,
			LayoutOrder = 1,
		}),
		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				DialogText = React.createElement(Dialog.Text, { Text = localization.body }),
			}
		),
		DialogActions = React.createElement(Dialog.Actions, {
			orientation = Orientation.Vertical,
			LayoutOrder = 3,
			actions = {
				{
					text = localization.confirm,
					variant = ButtonVariant.Emphasis,
					onActivated = onActivated,
				},
				{
					text = localization.cancel,
					variant = ButtonVariant.Standard,
					onActivated = callback,
				},
			},
		}),
	})
end

local function SwitchServerConfirmation(props)
	local focusNavigationService = React.useMemo(function()
		return ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
	end, {})

	React.useEffect(function()
		return function()
			focusNavigationService:teardown()
		end
	end, { focusNavigationService })

	return React.createElement(
		ReactFocusNavigation.FocusNavigationContext.Provider,
		{ value = focusNavigationService },
		React.createElement(SwitchServerConfirmationDialog, props)
	)
end

return React.memo(SwitchServerConfirmation)