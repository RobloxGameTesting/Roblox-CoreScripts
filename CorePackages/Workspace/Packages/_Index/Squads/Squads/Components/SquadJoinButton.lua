local IXPService = game:GetService("IXPService")
local UserInputService = game:GetService("UserInputService")

local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local SharedFlags = require(parent.SharedFlags)

local SquadButtonSourceEnum = require(Squads.Enums.SquadButtonSourceEnum)
local SquadButtonClickIntentionEnum = require(Squads.Enums.SquadButtonClickIntentionEnum)

local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput
local useIsTvRemoteDevice = require(parent.RoactUtils).Hooks.useIsTvRemoteDevice

local dependencies = require(Squads.dependencies)
local Foundation = dependencies.Foundation
local React = dependencies.React
local Enums = require(parent.SquadsCore.Enums)

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local SquadState = require(parent.SquadsCore.Enums).SquadState
local leaveSquad = require(parent.SquadsCore.Thunks).leaveSquad
local useDispatch = dependencies.Hooks.useDispatch
local useLocalization = dependencies.Hooks.useLocalization
local useSelector = dependencies.Hooks.useSelector

local EventNames = require(parent.SquadsCore.EventNames)
local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType
local useSquadState = require(parent.SquadsCore.Hooks).useSquadState

local useTokens = Foundation.Hooks.useTokens

local FFlagPartyDevAPIToRespectThirdPartySettingsEnabled = SharedFlags.FFlagPartyDevAPIToRespectThirdPartySettingsEnabled

local fFlagDebugAppChatEnableDomLocators = SharedFlags.FFlagDebugAppChatEnableDomLocators
	or SharedFlags.FFlagLuaAppAddTestIdsForArrow
local defineFastFlag = game:DefineFastFlag("AppChatSquadButtonColorUpdate", false)
local defineFastFlag2 = game:DefineFastFlag("AppChatSquadButtonColorVariantB", false)

local defineFastFlag3 = game:DefineFastFlag("AppChatSquadButtonColorUpdateIxpEnabled", false)

local defineFastString = game:DefineFastString("AppChatSquadButtonColorUpdateIxpLayer", "Social.AppChat")

local function SquadJoinButton(props)
	local localization = useLocalization({
		joinButtonText = "Feature.Squads.Action.Join",
		startButtonText = "Feature.Squads.Action.Start",
		viewButtonText = "Feature.Squads.Action.View",
	})

	local dispatch = useDispatch()
	local preferredInput = usePreferredInput()
	local isTvRemoteDevice = useIsTvRemoteDevice()
	local tokens = useTokens()
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local parentChannelHasGroupUp = squadExternalContract.useParentChannelHasGroupUp(props.conversationId)

	local v = not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or squadExternalContract.useIsChatEnabled()

	local squadState = useSquadState()

	local callback = React.useCallback(function(p)
		if p.Squad and p.Squad.Squad then
			return p.Squad.Squad.currentSquad
		end
		return nil
	end, {})

	local result = useSelector(callback)

	local result2 = React.useMemo(function()
		return result and result.parentChannelId == props.conversationId
	end, { result, props.conversationId })

	local userIntention = React.useMemo(function()
		if result2 then
			return SquadButtonClickIntentionEnum.View
		elseif parentChannelHasGroupUp then
			return SquadButtonClickIntentionEnum.Join
		end
		return SquadButtonClickIntentionEnum.Create
	end, { result2, parentChannelHasGroupUp })

	local text = React.useMemo(function()
		if result2 then
			return localization.viewButtonText
		elseif parentChannelHasGroupUp then
			return localization.joinButtonText
		end
		return localization.startButtonText
	end, {
		parentChannelHasGroupUp,
		result2,
		localization.joinButtonText,
		localization.startButtonText,
		localization.viewButtonText,
	})

	local callback2 = React.useCallback(function()
		squadExternalContract.fireSquadAnalytics(EventNames.EnterSquadButtonPressed, {
			conversationId = props.conversationId,
			squadButtonSource = props.squadButtonSource,
			squadId = result and result.squadId,
			squadLocation = props.squadLocation,
			userIntention = userIntention,
		})
	end, {
		userIntention,
		result,
		props.conversationId,
		props.squadButtonSource,
		props.squadLocation,
		squadExternalContract.fireSquadAnalytics,
	})

	local onActivated = React.useCallback(function()
		callback2()
		if not result2 and result then
			dispatch(
				leaveSquad(
					SquadPromptType.JoinAnotherSquad,
					squadExternalContract.setSquadPrompt,
					function()
						props.onActivated(props.conversationId)
					end,
					squadExternalContract.squadLocation,
					not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or v
				)
			)
		else
			props.onActivated(props.conversationId)
		end
	end, {
		result,
		result2,
		props.onActivated,
		callback2,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.squadLocation,
		if FFlagPartyDevAPIToRespectThirdPartySettingsEnabled then v else nil,
	})

	local isView = userIntention == SquadButtonClickIntentionEnum.View

	local flag = not defineFastFlag2

	React.useEffect(function()
		if defineFastFlag3 then
			IXPService:LogFlagLinkedUserLayerExposure(defineFastString)
		end
	end, {})

	return React.createElement(Foundation.View, {
		tag = if defineFastFlag
			then {
				["row align-x-center align-y-center gap-xsmall radius-medium"] = true,
				["bg-action-standard stroke-action-standard"] = not isView,
				["bg-action-soft-emphasis stroke-action-soft-emphasis"] = isView and flag,
				["bg-action-emphasis stroke-action-emphasis"] = isView and defineFastFlag2,
			}
			else "row align-x-center align-y-center gap-xsmall stroke-action-standard radius-medium bg-action-standard",

		AutomaticSize = if props.isFullWidth then Enum.AutomaticSize.None else Enum.AutomaticSize.XY,
		Size = UDim2.new(if props.isFullWidth then 1 else 0, 0, 0, tokens.Size.Size_800),
		isDisabled = squadState == SquadState.Initializing,
		onActivated = onActivated,
		LayoutOrder = props.layoutOrder,
		padding = {
			left = UDim.new(0, tokens.Padding.Small),
			right = UDim.new(0, tokens.Padding.Small),
		},
		selection = { Selectable = props.Selectable },
		testId = if fFlagDebugAppChatEnableDomLocators then `{props.testId}{userIntention}` else nil,
	}, {
		TextLabel = React.createElement(Foundation.Text, {
			tag = if defineFastFlag
				then {
					["auto-xy text-label-small text-no-wrap text-truncate-end"] = true,
					["content-action-standard"] = not isView,
					["content-action-soft-emphasis"] = isView and flag,
					["content-action-emphasis"] = isView and defineFastFlag2,
				}
				else "auto-xy text-label-small content-action-standard text-truncate-end text-no-wrap",
			LayoutOrder = 2,

			Text = text,
			testId = if fFlagDebugAppChatEnableDomLocators then `{props.testId}{userIntention}--text` else nil,
			padding = { right = UDim.new(0, tokens.Padding.XXSmall) },
			sizeConstraint = if props.isFullWidth
				then nil
				else {
					MaxSize = Vector2.new(tokens.Size.Size_2800, tokens.Size.Size_800),
				},
		}),

		SignifierImage = if props.shouldShowSignifier and preferredInput == Responsive.Input.Directional and not isTvRemoteDevice
			then React.createElement(Foundation.Icon, {
				LayoutOrder = 3,
				name = UserInputService:GetImageForKeyCode(Enum.KeyCode.ButtonX),
				size = Foundation.Enums.IconSize.Small,
				style = if defineFastFlag and isView
					then (if defineFastFlag2 then tokens.Color.ActionEmphasis.Foreground else tokens.Color.ActionSoftEmphasis.Foreground)
					else tokens.Color.ActionStandard.Foreground,
			})
			else nil,
	})
end

return SquadJoinButton